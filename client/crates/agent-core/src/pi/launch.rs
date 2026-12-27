//! Pi is optional. Discover a native executable or npm's real JS entry point.
//! Never execute an npm .cmd shim through a shell.
use crate::process::Child;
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

fn bins() -> Vec<PathBuf> {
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

    pub(super) fn child(&self, cwd: &Path, probe: bool, resume: Option<&str>) -> Result<Child> {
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
        if probe {
            args.extend([
                "--no-session",
                "--no-tools",
                "--no-mcp",
                "--no-context-files",
                "--no-approve",
            ]);
        } else {
            args.extend(["--approve","-e","builtin:mcp","--tools","read,bash,edit,write,mcp__rewire__rewire_eval","--session-dir",dir.to_str().context("Pi 会话目录无效")?,
                "--append-system-prompt","Follow the workspace AGENTS.md for each Rewire invocation. Use mcp__rewire__rewire_eval to inspect the exact call and return the requested object once. Check for prior effects on resumed calls. Do not answer only in chat."]);
            if let Some(id) = resume {
                ensure!(
                    uuid::Uuid::parse_str(id).is_ok_and(|v| v.to_string() == id),
                    "Pi 会话编号无效"
                );
                args.extend(["--session", id]);
            }
        }
        Child::launch(&self.exe, &args, cwd).context("无法启动 Pi，请检查 Node.js 和 Pi 路径")
    }
}

/// Project-scoped MCP only. Never edit a user's global settings, secrets or guide.
pub(super) fn mcp(cwd: &Path, url: &str) -> Result<()> {
    let dir = cwd.join(".pi");
    if !dir.exists() {
        fs::create_dir_all(&dir)?
    }
    ensure!(
        dir.symlink_metadata()?.file_type().is_dir(),
        "Pi 项目目录无效"
    );
    let path = dir.join("mcp.json");
    let data = serde_json::json!({"mcpServers":{"rewire":{"url":url,"exposure":"direct"}}});
    if !path.exists() {
        let mut f = fs::OpenOptions::new()
            .write(true)
            .create_new(true)
            .open(&path)?;
        f.write_all(&serde_json::to_vec_pretty(&data)?)?;
        f.sync_all()?;
    }
    ensure!(
        path.symlink_metadata()?.file_type().is_file() && fs::metadata(&path)?.len() < 1024 * 1024,
        "Pi 项目 MCP 配置无效"
    );
    let current: serde_json::Value =
        serde_json::from_slice(&fs::read(path)?).context("无法解析工作区 .pi/mcp.json")?;
    ensure!(
        current["mcpServers"]["rewire"] == data["mcpServers"]["rewire"],
        "工作区已有不同的 .pi/mcp.json，请核对 rewire 地址和 direct 设置"
    );
    Ok(())
}
