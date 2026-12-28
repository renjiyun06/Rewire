use anyhow::{Context, Result, ensure};
use rewire_core::config::{Config, ENDPOINT};
use sha2::{Digest, Sha256};
use std::{
    env,
    fs::{self, File, OpenOptions},
    io::Write,
    net::SocketAddrV4,
    os::unix::fs::{DirBuilderExt, MetadataExt, OpenOptionsExt, PermissionsExt},
    path::{Path, PathBuf},
};

pub struct Profile {
    pub cfg: Config,
    pub machine: String,
    pub endpoint: String,
    base: PathBuf,
    exe: Option<PathBuf>,
}

fn endpoint(value: &str) -> Result<String> {
    let addr: SocketAddrV4 = value
        .parse()
        .context("REWIRE_ENDPOINT 应为 IPv4 地址和端口")?;
    ensure!(
        addr.port() != 0
            && !addr.ip().is_unspecified()
            && !addr.ip().is_multicast()
            && !addr.ip().is_broadcast(),
        "服务端地址无效"
    );
    Ok(addr.to_string())
}

fn identity(raw: &str, address: &str) -> Result<String> {
    let id = raw.trim();
    ensure!(
        id.len() == 32
            && id.bytes().all(|b| b.is_ascii_hexdigit())
            && id.bytes().any(|b| b != b'0'),
        "无效的 /etc/machine-id"
    );
    Ok(format!(
        "{:x}",
        Sha256::digest(format!(
            "Rewire|{address}|linux|{}",
            id.to_ascii_lowercase()
        ))
    ))
}

fn setting(name: &str, fallback: &str) -> Result<String> {
    match env::var(name) {
        Ok(s) => Ok(s),
        Err(env::VarError::NotPresent) => Ok(fallback.to_owned()),
        Err(e) => Err(e).context(format!("{name} 不是有效的 UTF-8")),
    }
}

fn is_executable(file: &Path) -> bool {
    file.is_absolute()
        && file
            .metadata()
            .is_ok_and(|m| m.is_file() && m.permissions().mode() & 0o111 != 0)
}

fn private_dir(dir: &Path) -> Result<()> {
    fs::DirBuilder::new()
        .recursive(true)
        .mode(0o700)
        .create(dir)?;
    let m = dir.symlink_metadata()?;
    ensure!(
        m.is_dir() && m.uid() == unsafe { libc::geteuid() } && m.mode() & 0o077 == 0,
        "目录应归当前用户所有，权限应为 0700，且不得是符号链接，{}",
        dir.display()
    );
    Ok(())
}

fn new_file(path: &Path) -> std::io::Result<File> {
    OpenOptions::new()
        .write(true)
        .create_new(true)
        .mode(0o600)
        .open(path)
}

fn install_guide(workspace: &Path) -> Result<()> {
    let path = workspace.join("AGENTS.md");
    let source = std::str::from_utf8(rewire_core::DEFAULT_GUIDE)?;
    let (shared, _) = source
        .split_once("\n## 4 ")
        .context("缺少默认调用约定章节")?;
    let note = "\n## 4 本机约定的维护\n\n### 4.1 修改约定\n\nLinux 后台代理没有桌面设置。只有用户明确要求修改本机约定时，才在回复里描述建议并请本机管理员确认。不自动写入 AGENTS.md，不输出桌面编辑指令。凭据和私人信息不得写进建议。\n\n### 4.2 选用默认版\n\n首次初始化时仅在文件缺失时写入默认约定。后续启动和升级保留用户的文件、留空或删除选择。\n\n### 4.3 本机约定\n";
    match new_file(&path) {
        Ok(mut f) => {
            f.write_all(shared.as_bytes())?;
            f.write_all(note.as_bytes())?;
            f.sync_all()?;
        }
        Err(e) if e.kind() == std::io::ErrorKind::AlreadyExists => (),
        Err(e) => return Err(e.into()),
    }
    Ok(())
}

impl Profile {
    pub fn load(check: bool) -> Result<Self> {
        let endpoint = endpoint(&setting("REWIRE_ENDPOINT", ENDPOINT)?)?;
        let machine = identity(&fs::read_to_string("/etc/machine-id")?, &endpoint)?;
        let home = PathBuf::from(env::var_os("HOME").context("未设置 HOME")?);
        ensure!(home.is_absolute(), "HOME 不是绝对路径");
        let base = home.join(".local/share/rewire-agent");
        let host: String = fs::read_to_string("/proc/sys/kernel/hostname")
            .unwrap_or_default()
            .chars()
            .filter(|c| c.is_ascii_alphanumeric() || matches!(c, '-' | '_'))
            .take(54)
            .collect();
        let default = format!(
            "{}-{}",
            if host.is_empty() { "linux" } else { &host },
            &machine[..8]
        );
        let mcp = match rewire_core::mcp::Servers::read(&home.join(".config/rewire-agent/mcp.json"))
        {
            Ok(servers) => servers,
            Err(err) if check => return Err(err.context("MCP 配置无效")),
            Err(err) => {
                eprintln!("已跳过无效的 MCP 配置，内置 Rewire 仍可用。{err}");
                Default::default()
            }
        };
        let cfg = Config {
            mcp,
            name: setting("REWIRE_NAME", &default)?,
            workspace: base.join("workspace"),
        };
        cfg.validate()?;
        let exe = env::var_os("REWIRE_CODEX").map(PathBuf::from);
        if let Some(p) = &exe {
            ensure!(p.is_absolute(), "REWIRE_CODEX 需要绝对路径")
        }
        Ok(Self {
            cfg,
            machine,
            endpoint,
            base,
            exe,
        })
    }
    pub fn codex(&self) -> Option<PathBuf> {
        if let Some(p) = &self.exe {
            return is_executable(p).then(|| p.clone());
        }
        env::split_paths(&env::var_os("PATH")?)
            .map(|p| p.join("codex"))
            .find(|p| is_executable(p))
    }
    pub fn prepare(&self) -> Result<File> {
        private_dir(&self.base)?;
        let lock = OpenOptions::new()
            .write(true)
            .create(true)
            .truncate(false)
            .mode(0o600)
            .custom_flags(libc::O_NOFOLLOW)
            .open(self.base.join("agent.lock"))?;
        lock.try_lock()
            .context("此用户已有代理运行，或无法锁定本机目录")?;
        private_dir(&self.cfg.workspace)?;
        let marker = self.base.join("initialized");
        if !marker.try_exists()? {
            install_guide(&self.cfg.workspace)?;
            new_file(&marker)?.sync_all()?;
        }
        Ok(lock)
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn identity_is_stable_per_machine_and_server() -> Result<()> {
        let raw = "abcde0123456789fabcde0123456789f";
        let id = identity(raw, ENDPOINT)?;
        assert_eq!(id.len(), 64);
        assert_eq!(id, identity(&format!("{raw}\n"), ENDPOINT)?);
        assert_ne!(id, identity(raw, "127.0.0.1:42")?);
        assert_ne!(id, identity("1bcde0123456789fabcde0123456789f", ENDPOINT)?);
        assert!(identity("", ENDPOINT).is_err());
        assert!(identity(&"0".repeat(32), ENDPOINT).is_err());
        Ok(())
    }
    #[test]
    fn endpoint_cannot_embed_paths_or_credentials() {
        for bad in [
            "http://127.0.0.1:99",
            "localhost",
            "0.0.0.0:1",
            "127.0.0.1:0",
            "127.0.0.1:1/mcp",
            "name@127.0.0.1:1",
        ] {
            assert!(endpoint(bad).is_err());
        }
        let e = endpoint("127.0.0.1:4515").unwrap();
        assert_eq!(
            rewire_core::wire::Wire::at("linux", &e).mcp_url(),
            "http://127.0.0.1:4515/mcp"
        );
    }
    #[test]
    fn exclusive_owner_and_user_guide_survive_upgrades() -> Result<()> {
        let base = env::temp_dir().join(format!("rewire-{}", uuid::Uuid::new_v4()));
        let workspace = base.join("workspace");
        let profile = Profile {
            base: base.clone(),
            cfg: Config {
                mcp: Default::default(),
                name: "fixture".into(),
                workspace: workspace.clone(),
            },
            machine: "a".repeat(64),
            endpoint: ENDPOINT.into(),
            exe: None,
        };
        let guide = workspace.join("AGENTS.md");
        let lock = profile.prepare()?;
        assert!(profile.prepare().is_err());
        drop(lock);
        let text = fs::read_to_string(&guide)?;
        assert!(
            text.contains("object-v1")
                && text.contains("Linux 后台代理")
                && !text.contains("REWIRE_AGENTS_EDIT")
        );
        fs::write(&guide, "mine")?;
        drop(profile.prepare()?);
        assert_eq!(fs::read_to_string(&guide)?, "mine");
        fs::remove_file(&guide)?;
        drop(profile.prepare()?);
        assert!(!guide.exists());
        fs::remove_file(base.join("initialized"))?;
        fs::write(&guide, "existing")?;
        drop(profile.prepare()?);
        assert_eq!(fs::read_to_string(&guide)?, "existing");
        fs::remove_dir_all(base)?;
        Ok(())
    }
}
