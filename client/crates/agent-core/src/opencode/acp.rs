//! OpenCode ACP v1 over a private stdio connection. One outstanding request at
//! a time. Never forward the raw RPC, model output or tool arguments to Rewire.
use crate::process::Child;
use anyhow::{Context, Result, bail, ensure};
use serde_json::{Value, json};
use std::{
    env,
    io::{BufRead, BufReader, Read, Write},
    path::{Path, PathBuf},
    sync::mpsc,
    thread,
    time::{Duration, Instant},
};

fn executable() -> Option<PathBuf> {
    let path = if let Some(path) = env::var_os("REWIRE_OPENCODE") {
        PathBuf::from(path)
    } else {
        let mut dirs = crate::pi::launch::bins();
        if let Some(h) = env::var_os(if cfg!(windows) { "USERPROFILE" } else { "HOME" }) {
            dirs.push(PathBuf::from(h).join(".opencode/bin"));
        }
        dirs.into_iter()
            .filter(|dir| dir.is_absolute())
            .find_map(|dir| {
                #[cfg(windows)]
                let files = [
                    dir.join("opencode.exe"),
                    dir.join("node_modules/@opencode/cli/bin/opencode.exe"),
                ];
                #[cfg(not(windows))]
                let files = [dir.join("opencode")];
                files.into_iter().find(|file| file.is_file())
            })?
    };
    if cfg!(windows)
        && !path
            .extension()
            .is_some_and(|x| x.eq_ignore_ascii_case("exe"))
    {
        return None;
    }
    (path.is_absolute() && path.is_file()).then_some(path)
}

// Keep just the typed fields needed for activity/usage. Names and path basenames
// are further restricted before going into a display step.
fn reduce(mut v: Value) -> Option<Value> {
    if v.get("id").is_some() {
        return Some(v);
    }
    if v["method"] != "session/update" {
        return None;
    }
    let u = &mut v["params"]["update"];
    match u["sessionUpdate"].as_str()? {
        "agent_message_chunk" if u["content"]["type"] == "text" => {
            *u = json!({"sessionUpdate":"visible","text":u["content"]["text"]});
        }
        "tool_call" | "tool_call_update" => {
            let path = u["locations"][0]["path"].as_str().map(str::to_owned);
            *u = json!({"sessionUpdate":"tool_call","toolCallId":u["toolCallId"],"kind":u["kind"],
                "name":u["name"],"status":u["status"],"path":path});
        }
        "plan" => {
            let plan = u["entries"].as_array()?;
            let rows: Vec<_> = plan.iter().map(|e| json!({"status":e["status"]})).collect();
            *u = json!({"sessionUpdate":"plan","plan":rows});
        }
        "usage_update" | "compaction_update" => {}
        _ => return None,
    }
    Some(v)
}

pub(super) struct Rpc {
    child: Child,
    inbox: mpsc::Receiver<Value>,
    seq: u64,
}
impl Rpc {
    pub(super) fn start(cwd: &Path, mut check: impl FnMut() -> Result<()>) -> Result<Self> {
        let file = executable().context("未找到 OpenCode")?;
        let mut child =
            Child::launch(&file, &["acp"], cwd).context("无法启动 OpenCode，请核对程序路径")?;
        let output = child.output.take().context("OpenCode 输出不可用")?;
        let (tx, inbox) = mpsc::sync_channel(32);
        thread::Builder::new()
            .name("opencode-acp".into())
            .spawn(move || {
                let mut reader = BufReader::new(output);
                let mut line = Vec::new();
                loop {
                    line.clear();
                    if Read::by_ref(&mut reader)
                        .take(32 * 1024 * 1024)
                        .read_until(b'\n', &mut line)
                        .is_err()
                        || !line.ends_with(b"\n")
                    {
                        break;
                    }
                    let Ok(value) = serde_json::from_slice::<Value>(&line) else {
                        break;
                    };
                    if let Some(packet) = reduce(value)
                        && tx.send(packet).is_err()
                    {
                        break;
                    }
                }
            })?;
        let mut rpc = Self {
            child,
            inbox,
            seq: 0,
        };
        let init = rpc.request(
            "initialize",
            json!({"protocolVersion":1,"clientCapabilities":{"session":{"compaction":{}}},
            "clientInfo":{"name":"Rewire","version":crate::config::VERSION}}),
            &mut check,
        )?;
        let caps = &init["agentCapabilities"];
        ensure!(
            init["protocolVersion"] == 1
                && caps["mcpCapabilities"]["http"] == true
                && caps["sessionCapabilities"]["resume"].is_object()
                && caps["sessionCapabilities"]["delete"].is_object(),
            "当前 OpenCode 未提供所需的 ACP 会话恢复或 HTTP MCP 能力，请升级到 2.7.0 或兼容版本"
        );
        Ok(rpc)
    }
    pub(super) fn alive(&self) -> bool {
        matches!(self.child.wait(0), Ok(None))
    }
    fn write(&mut self, packet: Value) -> Result<()> {
        let mut line = serde_json::to_vec(&packet)?;
        line.push(b'\n');
        self.child
            .input
            .as_mut()
            .context("OpenCode 已关闭")?
            .write_all(&line)
            .context("OpenCode 通信中断")
    }
    pub(super) fn send(&mut self, method: &str, params: Value) -> Result<u64> {
        self.seq += 1;
        self.write(json!({"jsonrpc":"2.0","method":method,"params":params,"id":self.seq}))?;
        Ok(self.seq)
    }
    pub(super) fn cancel(&mut self, session: &str) -> Result<()> {
        self.write(
            json!({"jsonrpc":"2.0","method":"session/cancel","params":{"sessionId":session}}),
        )
    }
    pub(super) fn read(&mut self, wait: Duration) -> Result<Option<Value>> {
        let packet = match self.inbox.recv_timeout(wait) {
            Ok(v) => v,
            Err(mpsc::RecvTimeoutError::Timeout) if self.alive() => return Ok(None),
            Err(_) => bail!("OpenCode 进程已退出或连接中断，未重放调用"),
        };
        ensure!(packet["jsonrpc"] == "2.0", "OpenCode ACP 响应格式错误");
        if packet.get("id").is_some() && packet.get("method").is_some() {
            if packet["method"] == "session/request_permission" {
                // No interactive user on the node. Do not silently approve or persist grants.
                self.write(json!({"jsonrpc":"2.0","id":packet["id"],"result":{"outcome":{"outcome":"cancelled"}}}))?;
                bail!("OpenCode 需要交互授权，已拒绝本次请求，请核对节点上的工具权限");
            }
            self.write(json!({"jsonrpc":"2.0","id":packet["id"],"error":{"code":-32601,"message":"Method not supported"}}))?;
            return Ok(None);
        }
        Ok(Some(packet))
    }
    pub(super) fn request(
        &mut self,
        method: &str,
        params: Value,
        mut check: impl FnMut() -> Result<()>,
    ) -> Result<Value> {
        check()?;
        let id = self.send(method, params)?;
        let until = Instant::now() + Duration::from_secs(15);
        loop {
            check()?;
            ensure!(Instant::now() < until, "OpenCode {method} 超时");
            let Some(mut msg) = self.read(Duration::from_millis(100))? else {
                continue;
            };
            if msg["method"] == "session/update" {
                continue;
            }
            ensure!(msg["id"] == id, "OpenCode 响应编号不匹配");
            if !msg["error"].is_null() {
                if method == "session/resume" {
                    bail!("无法恢复原 OpenCode 会话，请核对工作目录和本机记录，或手动开启新上下文");
                }
                bail!("OpenCode 未接受 {method}，请核对版本、模型和本机设置");
            }
            return Ok(msg["result"].take());
        }
    }
}
impl Drop for Rpc {
    fn drop(&mut self) {
        let _ = self.child.shutdown(800);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn only_forward_progress_metadata() {
        let update = |obj: Value| {
            reduce(json!({"method":"session/update","params":{"sessionId":"ses_1","update":obj}}))
        };
        for kind in [
            "agent_thought_chunk",
            "agent_message_chunk",
            "user_message_chunk",
        ] {
            assert!(update(json!({"sessionUpdate":kind,"text":"PRIVATE"})).is_none());
        }
        let packet = update(
            json!({"sessionUpdate":"tool_call","toolCallId":"t","kind":"execute",
            "title":"PRIVATE","rawInput":{"code":"PRIVATE"},"content":["PRIVATE"],"locations":[]}),
        )
        .unwrap();
        assert_eq!(packet["params"]["update"]["kind"], "execute");
        assert!(!packet.to_string().contains("PRIVATE"));
        let done = update(
            json!({"sessionUpdate":"tool_call_update","status":"completed","toolCallId":"t"}),
        )
        .unwrap();
        assert_eq!(done["params"]["update"]["status"], "completed");
    }
}
