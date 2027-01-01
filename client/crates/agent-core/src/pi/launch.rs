//! Pi is optional. Discover a native executable or npm's real JS entry point.
//! Never execute an npm .cmd shim through a shell.
use crate::{mcp::Servers, process::Child};
use anyhow::{Context, Result, ensure};
use std::{
    env, fs,
    io::Write,
    path::{Path, PathBuf},
};

#[derive(Clone)]
pub(super) struct Launch {
    exe: PathBuf,
    script: Option<PathBuf>,
}

fn npm_entry(root: &Path) -> PathBuf {
    root.join("node_modules/@earendil-works/pi-coding-agent/dist/bundle/cli.js")
}

pub(crate) fn bins() -> Vec<PathBuf> {
    let mut bins: Vec<_> = env::split_paths(&env::var_os("PATH").unwrap_or_default())
        .filter(|d| d.is_absolute())
        .collect();
    #[cfg(windows)]
    {
        if let Some(d) = env::var_os("APPDATA") {
            bins.push(PathBuf::from(d).join("npm"))
        }
        if let Some(d) = env::var_os("ProgramFiles") {
            bins.push(PathBuf::from(d).join("nodejs"))
        }
    }
    #[cfg(target_os = "linux")]
    if let Some(home) = env::var_os("HOME") {
        let home = PathBuf::from(home);
        bins.push(home.join(".local/bin"));
        let nvm = env::var_os("NVM_DIR")
            .map(PathBuf::from)
            .unwrap_or_else(|| home.join(".nvm"));
        let mut versions: Vec<_> = fs::read_dir(nvm.join("versions/node"))
            .into_iter()
            .flatten()
            .filter_map(Result::ok)
            .filter_map(|d| {
                let name = d.file_name();
                let v = name
                    .to_str()?
                    .strip_prefix('v')?
                    .split('.')
                    .map(str::parse::<u32>)
                    .collect::<Result<Vec<_>, _>>()
                    .ok()?;
                Some((v, d.path().join("bin")))
            })
            .collect();
        versions.sort_unstable();
        bins.extend(versions.into_iter().rev().map(|(_, path)| path));
    }
    bins.retain(|d| d.is_absolute());
    bins
}

impl Launch {
    pub(super) fn find() -> Option<Self> {
        let search = bins();
        let mut file = if let Some(override_path) = env::var_os("REWIRE_PI") {
            PathBuf::from(override_path)
        } else {
            search.iter().find_map(|d| {
                #[cfg(windows)]
                let opts = [d.join("pi.exe"), npm_entry(d)];
                #[cfg(not(windows))]
                let opts = [d.join("pi")];
                opts.into_iter().find(|p| p.is_file())
            })?
        };
        if !file.is_absolute() || !file.is_file() {
            return None;
        }
        let bin = file.parent()?.to_owned();
        if file
            .extension()
            .is_some_and(|e| e.eq_ignore_ascii_case("cmd"))
        {
            file = npm_entry(&bin);
        }
        let real = file.canonicalize().ok()?;
        if !real.is_file() {
            return None;
        }
        if real
            .extension()
            .is_some_and(|x| x == "js" || x == "mjs" || x == "cjs")
        {
            let node = if cfg!(windows) { "node.exe" } else { "node" };
            let exe = env::var_os("REWIRE_NODE").map(PathBuf::from).or_else(|| {
                std::iter::once(&bin)
                    .chain(search.iter())
                    .map(|d| d.join(node))
                    .find(|p| p.is_file())
            })?;
            if !exe.is_absolute() || !exe.is_file() {
                return None;
            }
            return Some(Self {
                exe,
                script: Some(real),
            });
        }
        #[cfg(windows)]
        if !real
            .extension()
            .is_some_and(|e| e.eq_ignore_ascii_case("exe"))
        {
            return None;
        }
        Some(Self {
            exe: file,
            script: None,
        })
    }

    pub(super) fn child(
        &self,
        cwd: &Path,
        servers: Option<&Servers>,
        resume: Option<&str>,
    ) -> Result<Child> {
        let mut args = Vec::new();
        if let Some(entry) = &self.script {
            args.push(entry.to_str().context("Pi 路径无效")?)
        }
        args.extend([
            "--mode",
            "rpc",
            "--offline",
            "--no-extensions",
            "--no-skills",
            "--no-prompt-templates",
            "--no-themes",
        ]);
        let dir = cwd.parent().context("Pi 工作区无效")?.join("pi-sessions");
        let tools;
        if let Some(servers) = servers {
            tools = servers.pi_tools();
            args.extend([
                "--approve", "-e", "builtin:mcp", "--tools", &tools, "--session-dir",
                dir.to_str().context("Pi 会话目录无效")?,
                "--append-system-prompt",
                "Follow the workspace AGENTS.md for each Rewire invocation. Use mcp__rewire__rewire_eval to inspect the exact call and return the requested object once. Check for prior effects on resumed calls. Do not answer only in chat.",
            ]);
            if let Some(id) = resume {
                ensure!(
                    uuid::Uuid::parse_str(id).is_ok_and(|v| v.to_string() == id),
                    "Pi 会话编号无效"
                );
                args.extend(["--session", id]);
            }
        } else {
            args.extend([
                "--no-session",
                "--no-tools",
                "--no-mcp",
                "--no-context-files",
                "--no-approve",
            ]);
        }
        Child::launch(&self.exe, &args, cwd).context("无法启动 Pi，请检查 Node.js 和 Pi 路径")
    }
}

/// Only replace or remove entries written by this agent and still unchanged.
/// Keep unrelated project entries and never touch Pi's user-wide configuration.
pub(super) fn mcp(cwd: &Path, url: &str, servers: &Servers) -> Result<Vec<String>> {
    use serde_json::{Value, json};
    use sha2::{Digest, Sha256};

    const MANAGED: &str = "_rewireManaged";
    let dir = cwd.join(".pi");
    if !dir.try_exists()? {
        fs::create_dir_all(&dir)?;
    }
    ensure!(
        dir.symlink_metadata()?.file_type().is_dir(),
        "Pi 项目目录无效"
    );
    let path = dir.join("mcp.json");
    let read = || -> Result<Option<Vec<u8>>> {
        let meta = match path.symlink_metadata() {
            Ok(m) => m,
            Err(e) if e.kind() == std::io::ErrorKind::NotFound => return Ok(None),
            Err(e) => return Err(e.into()),
        };
        ensure!(
            meta.is_file() && meta.len() < 1024 * 1024,
            "Pi 项目 MCP 配置无效"
        );
        Ok(Some(fs::read(&path)?))
    };
    let original = read()?;
    let initial = match original.as_deref() {
        Some(bytes) => {
            serde_json::from_slice::<Value>(bytes).context("无法解析工作区 .pi/mcp.json")?
        }
        None => json!({"mcpServers":{"rewire":{"url":url,"exposure":"direct"}}}),
    };
    let mut next = initial.clone();
    let mut skipped = Vec::new();
    let mut managed = next
        .as_object_mut()
        .context("Pi 项目 MCP 配置无效")?
        .remove(MANAGED)
        .unwrap_or_else(|| json!({}));
    let entries = next["mcpServers"]
        .as_object_mut()
        .context("Pi 项目缺少 mcpServers")?;
    entries
        .entry("rewire")
        .or_insert_with(|| json!({"url":url,"exposure":"direct"}));
    ensure!(
        entries.get("rewire") == Some(&json!({"url":url,"exposure":"direct"})),
        "工作区已有不同的 .pi/mcp.json，请核对 rewire 地址和 direct 设置"
    );
    let signature = |v: &Value| format!("{:x}", Sha256::digest(v.to_string().as_bytes()));
    for (name, hash) in managed.as_object().context("Pi 项目 MCP 管理记录无效")? {
        if name != "rewire"
            && entries
                .get(name)
                .is_some_and(|v| hash.as_str() == Some(&signature(v)))
        {
            entries.remove(name);
        }
    }
    managed = json!({});
    for (name, server) in servers.iter() {
        let key = crate::mcp::tool_prefix(name);
        let mut item = serde_json::to_value(server)?;
        item["exposure"] = json!("direct");
        if entries.get(name) == Some(&item) {
            continue;
        }
        if entries.keys().any(|k| crate::mcp::tool_prefix(k) == key) {
            // A manually configured peer cannot acquire an approved prefix.
            skipped.push(name.clone());
            continue;
        }
        managed[name] = json!(signature(&item));
        entries.insert(name.clone(), item);
    }
    if !servers.is_empty() && managed != json!({}) {
        next[MANAGED] = managed;
    }
    if original.is_some() && next["mcpServers"] == initial["mcpServers"] {
        return Ok(skipped);
    }
    let bytes = serde_json::to_vec_pretty(&next)?;
    ensure!(bytes.len() < 1024 * 1024, "合并后的 Pi 配置过大");
    let tmp = dir.join(format!("mcp-{}.tmp", uuid::Uuid::new_v4()));
    let mut opts = fs::OpenOptions::new();
    #[cfg(unix)]
    {
        use std::os::unix::fs::OpenOptionsExt;
        opts.mode(0o600);
    }
    let mut f = opts.write(true).create_new(true).open(&tmp)?;
    let result = (|| -> Result<()> {
        f.write_all(&bytes)?;
        f.sync_all()?;
        drop(f);
        ensure!(read()? == original, "Pi 项目 MCP 配置已变更，未覆盖");
        fs::rename(&tmp, &path)?;
        Ok(())
    })();
    if result.is_err() {
        let _ = fs::remove_file(tmp);
    }
    result.map(|()| skipped)
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::{Value, json};
    #[test]
    fn update_and_remove_only_unchanged_managed_entries() -> Result<()> {
        let dir = env::temp_dir().join(uuid::Uuid::new_v4().to_string());
        let url = "http://127.0.0.1:3456/mcp";
        mcp(&dir, url, &Servers::default())?;
        let file = dir.join(".pi/mcp.json");
        let read = || -> Result<Value> { Ok(serde_json::from_slice(&fs::read(&file)?)?) };
        let mut initial = read()?;
        initial["mcpServers"]["mine"] = json!({"command":"keep"});
        initial["other"] = json!(42);
        fs::write(&file, serde_json::to_vec(&initial)?)?;
        let first = Servers::parse(r#"{"mcpServers":{"docs":{"command":"old"}}}"#)?;
        mcp(&dir, url, &first)?;
        let after = fs::read(&file)?;
        mcp(&dir, url, &first)?;
        assert_eq!(after, fs::read(&file)?);
        let second = Servers::parse(r#"{"mcpServers":{"docs":{"command":"new"}}}"#)?;
        mcp(&dir, url, &second)?;
        assert_eq!(
            read()?["mcpServers"]["docs"],
            json!({"command":"new","exposure":"direct"})
        );
        mcp(&dir, url, &Servers::default())?;
        assert_eq!(initial, read()?);
        mcp(&dir, url, &second)?;
        let mut changed = read()?;
        changed["mcpServers"]["docs"]["command"] = json!("external");
        fs::write(&file, serde_json::to_vec(&changed)?)?;
        assert_eq!(mcp(&dir, url, &first)?, ["docs"]);
        assert_eq!(read()?, changed);
        mcp(&dir, url, &Servers::default())?;
        assert_eq!(read()?["mcpServers"]["docs"]["command"], "external");
        fs::remove_dir_all(dir)?;
        Ok(())
    }
}
