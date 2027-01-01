//! Local node settings only. The relay never receives server definitions.
//! Rewire itself is constructed from the live endpoint, outside the editable map.
use anyhow::{Result, ensure};
use serde::{
    Deserialize, Deserializer, Serialize,
    de::{self, MapAccess, Visitor},
};
use serde_json::{Value, json};
use std::{
    collections::{BTreeMap, HashSet},
    fmt,
    path::Path,
};
use ureq::http::{HeaderName, HeaderValue, Uri};

const MAX_BYTES: usize = 256 * 1024;
type Strings = BTreeMap<String, String>;

#[derive(Clone, Default, PartialEq, Serialize)]
#[serde(transparent)]
pub struct Servers(BTreeMap<String, Server>);

// A debug print of Config must never include arguments, headers or environment.
impl fmt::Debug for Servers {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.debug_list().entries(self.0.keys()).finish()
    }
}

#[derive(Clone, Default, PartialEq, Serialize, Deserialize)]
#[serde(default, deny_unknown_fields)]
pub struct Server {
    #[serde(rename = "type", skip_serializing_if = "Option::is_none")]
    pub transport: Option<String>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub url: Option<String>,
    #[serde(skip_serializing_if = "Strings::is_empty")]
    pub headers: Strings,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub command: Option<String>,
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub args: Vec<String>,
    #[serde(skip_serializing_if = "Strings::is_empty")]
    pub env: Strings,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub cwd: Option<String>,
}

impl<'de> Deserialize<'de> for Servers {
    fn deserialize<D: Deserializer<'de>>(d: D) -> Result<Self, D::Error> {
        struct Entries;
        impl<'de> Visitor<'de> for Entries {
            type Value = Servers;
            fn expecting(&self, f: &mut fmt::Formatter) -> fmt::Result {
                f.write_str("MCP 服务列表")
            }
            fn visit_map<A: MapAccess<'de>>(self, mut a: A) -> Result<Servers, A::Error> {
                let mut map = BTreeMap::new();
                while let Some((name, server)) = a.next_entry::<String, Server>()? {
                    if map.insert(name, server).is_some() {
                        return Err(de::Error::custom("MCP 服务名重复"));
                    }
                }
                Ok(Servers(map))
            }
        }
        d.deserialize_map(Entries)
    }
}

pub(crate) fn tool_prefix(name: &str) -> String {
    name.replace('-', "_")
}

fn text(s: &str) -> bool {
    !s.trim().is_empty() && s.trim() == s && !s.chars().any(char::is_control)
}

impl Server {
    fn validate(&self) -> Result<()> {
        let ty = self.transport.as_deref();
        match (&self.url, &self.command) {
            (Some(s), None) => {
                ensure!(
                    matches!(ty, None | Some("http" | "streamable-http"))
                        && self.args.is_empty()
                        && self.env.is_empty()
                        && self.cwd.is_none(),
                    "HTTP 服务只接受 url 和 headers"
                );
                let url = s.parse::<Uri>().ok();
                let valid_address = url.as_ref().is_some_and(|u| {
                    let Some(host) = u.host() else { return false };
                    let Some(authority) = u.authority() else {
                        return false;
                    };
                    !host.is_empty()
                        && matches!(u.scheme_str(), Some("http" | "https"))
                        && !authority.as_str().contains('@')
                        && (authority.as_str() == host
                            || u.port_u16().is_some_and(|port| port != 0))
                });
                ensure!(
                    text(s) && !s.contains(['#', '\\']) && valid_address,
                    "请输入完整的 HTTP 或 HTTPS 地址，不能包含用户信息或片段"
                );
                let mut seen = HashSet::new();
                for (key, val) in &self.headers {
                    ensure!(
                        HeaderName::from_bytes(key.as_bytes()).is_ok()
                            && seen.insert(key.to_ascii_lowercase())
                            && HeaderValue::from_str(val).is_ok()
                            && !val.starts_with('!'),
                        "请求头名称、内容无效或重复"
                    );
                }
            }
            (None, Some(s)) => {
                ensure!(
                    matches!(ty, None | Some("stdio")) && self.headers.is_empty(),
                    "本地命令只接受 command、args、env 和 cwd"
                );
                ensure!(
                    text(s)
                        && self.args.iter().all(|a| !a.contains('\0'))
                        && self.cwd.as_deref().is_none_or(text),
                    "请检查命令、参数和工作目录"
                );
                for (key, val) in &self.env {
                    ensure!(
                        !key.is_empty()
                            && key.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_')
                            && !val.contains('\0')
                            && !val.starts_with('!'),
                        "环境变量名称或内容无效"
                    );
                }
            }
            _ => anyhow::bail!("每个服务需填写 url 或 command，二选一"),
        }
        Ok(())
    }

    // Pi performs these substitutions in its own process. Only resolve them
    // in memory for Codex and OpenCode, never in settings.json or in the Pi project file.
    pub(crate) fn expand(value: &str) -> Option<String> {
        let mut out = String::new();
        let mut tail = value;
        while let Some((left, rest)) = tail.split_once("${") {
            let (var, right) = rest.split_once('}')?;
            if var.is_empty() || !var.bytes().all(|b| b.is_ascii_alphanumeric() || b == b'_') {
                return None;
            }
            out.push_str(left);
            out.push_str(&std::env::var(var).ok()?);
            tail = right;
        }
        out.push_str(tail);
        Some(out)
    }
    pub fn environment_ready(&self) -> bool {
        self.headers
            .values()
            .all(|v| Self::expand(v).is_some_and(|s| HeaderValue::from_str(&s).is_ok()))
            && self.env.values().all(|v| Self::expand(v).is_some())
    }

    fn codex(&self) -> Option<Value> {
        let mut item = serde_json::to_value(self).ok()?;
        let map = item.as_object_mut()?;
        map.remove("type");
        for (key, dest) in [("headers", "http_headers"), ("env", "env")] {
            if let Some(mut fields) = map.remove(key) {
                for v in fields.as_object_mut()?.values_mut() {
                    let value = Self::expand(v.as_str()?)?;
                    if key == "headers" {
                        HeaderValue::from_str(&value).ok()?;
                    }
                    *v = Value::String(value);
                }
                map.insert(dest.into(), fields);
            }
        }
        item["required"] = json!(false);
        Some(item)
    }
}

impl Servers {
    pub fn is_empty(&self) -> bool {
        self.0.is_empty()
    }
    pub fn iter(&self) -> impl Iterator<Item = (&String, &Server)> {
        self.0.iter()
    }
    pub fn unavailable(&self) -> Vec<String> {
        self.iter()
            .filter(|(_, svc)| !svc.environment_ready())
            .map(|(k, _)| k.clone())
            .collect()
    }
    pub fn remove(&mut self, name: &str) {
        self.0.remove(name);
    }
    pub fn edited(&self, old: Option<&str>, new: Servers) -> Result<Self> {
        let mut next = self.clone();
        if let Some(key) = old {
            next.remove(key);
        }
        ensure!(
            !new.is_empty() && (old.is_none() || new.0.len() == 1),
            "编辑时请只填写一个服务"
        );
        for (k, v) in new.0 {
            ensure!(next.0.insert(k, v).is_none(), "该服务名已使用");
        }
        next.validate()?;
        Ok(next)
    }
    pub fn one(name: String, server: Server) -> Self {
        Self(BTreeMap::from([(name, server)]))
    }
    pub fn parse(input: &str) -> Result<Self> {
        #[derive(Deserialize)]
        #[serde(deny_unknown_fields)]
        struct File {
            #[serde(rename = "mcpServers")]
            servers: Servers,
        }
        ensure!(input.len() <= MAX_BYTES, "MCP 配置超过 256 KiB");
        let f: File = serde_json::from_str(input.trim_start_matches('\u{feff}')).map_err(|e| {
            anyhow::anyhow!(
                "请检查 mcpServers 配置的字段和 JSON 格式（第 {} 行，第 {} 列）",
                e.line(),
                e.column()
            )
        })?;
        f.servers.validate()?;
        Ok(f.servers)
    }
    pub fn validate(&self) -> Result<()> {
        ensure!(
            self.0.len() <= 64 && serde_json::to_vec(&self)?.len() <= MAX_BYTES,
            "最多 64 个 MCP 服务，配置总计不超过 256 KiB"
        );
        let mut seen = HashSet::new();
        for (name, server) in &self.0 {
            let prefix = tool_prefix(name).to_ascii_lowercase();
            ensure!(prefix != "rewire", "rewire 是保留名称，请换一个服务名");
            ensure!(
                (1..=64).contains(&name.len())
                    && name
                        .bytes()
                        .all(|c| c.is_ascii_alphanumeric() || matches!(c, b'-' | b'_'))
                    && !prefix.contains("__")
                    && !prefix.ends_with('_'),
                "服务名限 1–64 个英文字母、数字、短横线或下划线，分隔符不可连续或结尾"
            );
            ensure!(
                seen.insert(prefix),
                "服务名重复（忽略大小写，短横线和下划线视为相同）"
            );
            server
                .validate()
                .map_err(|e| anyhow::anyhow!("MCP 服务 {name} 配置有误，{e}"))?;
        }
        Ok(())
    }
    pub(crate) fn codex(&self, url: &str) -> Value {
        let mut map = json!({});
        for (name, svc) in self.iter() {
            if let Some(server) = svc.codex() {
                map[name] = server;
            }
        }
        map["rewire"] = json!({"url":url,"required":true,"enabled_tools":["rewire_eval"],
            "tools":{"rewire_eval":{"approval_mode":"approve"}},"startup_timeout_sec":20,"tool_timeout_sec":60});
        map
    }
    pub(crate) fn pi_tools(&self) -> String {
        let mut tools = "read,bash,edit,write,mcp__rewire__rewire_eval".to_string();
        for name in self.0.keys() {
            tools.push_str(&format!(",mcp__{}__*", tool_prefix(name)));
        }
        tools
    }
    pub fn read(path: &Path) -> Result<Self> {
        let meta = match path.symlink_metadata() {
            Ok(m) => m,
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => return Ok(Self::default()),
            Err(e) => return Err(e.into()),
        };
        ensure!(
            meta.is_file() && meta.len() <= MAX_BYTES as u64,
            "MCP 配置须为不超过 256 KiB 的普通文件"
        );
        Self::parse(&std::fs::read_to_string(path)?)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    const SAMPLE: &str = r#"{"mcpServers":{
        "local-files":{"command":"node","args":["a b.js"],"env":{"SECRET":"test-private"}},
        "docs":{"type":"http","url":"https://example.org/mcp","headers":{"X-Test":"sample"}}
    }}"#;
    #[test]
    fn both_adapters_keep_required_rewire_and_only_the_selected_node_services() -> Result<()> {
        let url = "http://127.0.0.1:3456/mcp";
        let servers = Servers::parse(SAMPLE)?;
        let cfg = servers.codex(url);
        assert_eq!(cfg["rewire"]["url"], url);
        assert_eq!(cfg["rewire"]["required"], true);
        assert_eq!(cfg["rewire"]["enabled_tools"], json!(["rewire_eval"]));
        assert_eq!(
            cfg["docs"],
            json!({"url":"https://example.org/mcp","required":false,"http_headers":{"X-Test":"sample"}})
        );
        assert_eq!(cfg["local-files"]["env"]["SECRET"], "test-private");
        assert_eq!(cfg["local-files"]["args"], json!(["a b.js"]));
        assert!(!format!("{servers:?}").contains("test-private"));
        assert_eq!(
            servers.pi_tools(),
            "read,bash,edit,write,mcp__rewire__rewire_eval,mcp__docs__*,mcp__local_files__*"
        );
        let empty = Servers::default().codex(url);
        assert_eq!(empty, json!({"rewire":cfg["rewire"]}));
        assert_eq!(
            Servers::parse(&json!({"mcpServers":servers}).to_string())?,
            servers
        );
        Ok(())
    }
    #[test]
    fn reject_conflicts_and_malformed_settings_before_any_update() -> Result<()> {
        for bad in [
            r#"{"ReWiRe":{"command":"x"}}"#,
            r#"{"bad*":{"command":"x"}}"#,
            r#"{"__proto__":{"command":"x"}}"#,
            r#"{"x":{"command":"a"},"x":{"command":"b"}}"#,
            r#"{"local-files":{"command":"a"},"local_files":{"command":"b"}}"#,
            r#"{"x":{"url":"https://a","command":"x"}}"#,
            r#"{"x":{"url":"http://bad:password@a/mcp"}}"#,
            r#"{"x":{"url":"file:///tmp/a"}}"#,
            r#"{"x":{"url":"http://localhost:70000"}}"#,
            r#"{"x":{"url":"http://a","headers":{"A":"a\nb"}}}"#,
            r#"{"x":{"url":"http://a","headers":{"A":"!echo private"}}}"#,
            r#"{"x":{"command":"x","env":{"KEY":"!echo private"}}}"#,
            r#"{"x":{"command":"x","args":"private"}}"#,
            r#"{"x":{"command":"x","required":true}}"#,
            r#"{"x":{"type":"sse","url":"https://a"}}"#,
        ] {
            let err = Servers::parse(&format!(r#"{{"mcpServers":{bad}}}"#)).unwrap_err();
            assert!(!err.to_string().contains("private"));
        }
        let old = Servers::parse(SAMPLE)?;
        assert!(old.edited(None, old.clone()).is_err());
        assert_eq!(old, Servers::parse(SAMPLE)?);
        Ok(())
    }
}
