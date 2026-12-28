use super::{Config, ENDPOINT};
use crate::process::wide;
use anyhow::{Context, Result, ensure};
use sha2::{Digest, Sha256};
use std::{
    env,
    ffi::OsString,
    fs, io,
    os::windows::ffi::OsStringExt,
    path::{Path, PathBuf},
    ptr::null_mut,
};
use windows_sys::Win32::{
    Foundation::{ERROR_INSUFFICIENT_BUFFER, ERROR_SUCCESS},
    Storage::Packaging::Appx::{GetPackagePathByFullName, GetPackagesByPackageFamily},
    System::Registry::*,
};

pub fn machine_id() -> Result<String> {
    // Only the endpoint-scoped digest crosses the network.
    let mut raw = [0u16; 64];
    let mut bytes = std::mem::size_of_val(&raw) as u32;
    let code = unsafe {
        RegGetValueW(
            HKEY_LOCAL_MACHINE,
            wide(r"SOFTWARE\Microsoft\Cryptography").as_ptr(),
            wide("MachineGuid").as_ptr(),
            RRF_RT_REG_SZ | RRF_SUBKEY_WOW6464KEY,
            std::ptr::null_mut(),
            raw.as_mut_ptr().cast(),
            &mut bytes,
        )
    };
    if code != 0 {
        return Err(io::Error::from_raw_os_error(code as i32).into());
    }
    let guid = uuid::Uuid::parse_str(&String::from_utf16(
        &raw[..(bytes as usize / 2).saturating_sub(1)],
    )?)?;
    Ok(format!(
        "{:x}",
        Sha256::digest(format!("Rewire|{ENDPOINT}|{guid}"))
    ))
}
pub fn base() -> Result<PathBuf> {
    Ok(PathBuf::from(env::var_os("LOCALAPPDATA").context("LOCALAPPDATA 缺失")?).join("Rewire"))
}
fn ensure_workspace(dir: &Path) -> Result<PathBuf> {
    ensure!(dir.is_absolute(), "无法定位本机应用目录");
    let path = dir.join("workspace");
    fs::create_dir_all(&path).context("无法准备本机工作目录")?;
    Ok(path)
}

fn read_settings(path: &Path) -> Result<Option<serde_json::Value>> {
    Ok(match fs::read_to_string(path) {
        Ok(s) => Some(
            serde_json::from_str::<serde_json::Value>(s.trim_start_matches('\u{feff}'))
                .context("无法读取本机设置")?,
        ),
        Err(e) if e.kind() == io::ErrorKind::NotFound => None,
        Err(e) => return Err(e.into()),
    })
}

impl Config {
    pub fn load(machine: &str) -> Result<Self> {
        Self::load_from(&base()?, machine)
    }

    fn load_from(dir: &Path, machine: &str) -> Result<Self> {
        let workspace = ensure_workspace(dir)?;
        let previous = read_settings(&dir.join("settings.json"))?;
        // The profile is initialized once. Upgrades respect even an intentional deletion.
        if previous.is_none() {
            crate::guide::install_first(&workspace)?;
        }
        // Older desktop clients kept their settings one level deeper. Only
        // import the name when no current settings exist, never the old paths.
        let legacy = if previous.is_none() {
            read_settings(&dir.join("Desktop").join("settings.json"))?
                .map(|v| serde_json::json!({"name":v["name"]}))
        } else {
            None
        };
        let cfg = if let Some(value) = previous.as_ref().or(legacy.as_ref()) {
            let mut cfg: Self = serde_json::from_value(value.clone())
                .map_err(|_| anyhow::anyhow!("无法读取本机设置，请检查 settings.json"))?;
            cfg.workspace = workspace;
            cfg
        } else {
            let host: String = env::var("COMPUTERNAME")
                .unwrap_or_default()
                .chars()
                .filter(|c| c.is_ascii_alphanumeric() || *c == '-' || *c == '_')
                .take(54)
                .collect();
            let name = format!(
                "{}-{}",
                if host.is_empty() { "PC" } else { &host },
                &machine[..8]
            );
            Self {
                name,
                workspace,
                mcp: Default::default(),
            }
        };
        cfg.validate()?;
        // Drop obsolete path overrides once without opening or changing their targets.
        if previous.as_ref() != Some(&serde_json::to_value(&cfg)?) {
            cfg.save_in(dir)?;
        }
        Ok(cfg)
    }
    // The worker publishes settings only after both local edits have been checked.
    // If the guide changes or becomes unwritable while saving, restore the previous settings.
    pub fn apply(&mut self, next: Self, change: Option<&crate::guide::Change>) -> Result<()> {
        let dir = self.workspace.parent().context("工作目录无效")?;
        ensure!(next.workspace == self.workspace, "工作目录已变化");
        next.validate()?;
        if let Some(file) = change {
            file.check(&self.workspace)?;
        }
        let changed = self != &next;
        if changed {
            next.save_in(dir)?;
        }
        if let Some(file) = change
            && let Err(err) = file.confirm(&self.workspace)
        {
            if changed && self.save_in(dir).is_err() {
                *self = next;
                return Err(err.context("本机设置已保存，AGENTS.md 写入失败。"));
            }
            return Err(err);
        }
        *self = next;
        Ok(())
    }
    fn save_in(&self, dir: &Path) -> Result<()> {
        self.validate()?;
        use std::io::Write;
        let tmp = dir.join(format!("settings-{}.tmp", uuid::Uuid::new_v4()));
        let mut f = fs::File::create_new(&tmp)?;
        let result = (|| -> Result<()> {
            f.write_all(&serde_json::to_vec_pretty(self)?)?;
            f.sync_all()?;
            drop(f);
            fs::rename(&tmp, dir.join("settings.json"))?;
            Ok(())
        })();
        if result.is_err() {
            let _ = fs::remove_file(tmp);
        }
        result
    }
}

// Ask Windows for this user's registered desktop package. The directory name
// contains the version and may change whenever the Store updates the app.
fn desktop_codex() -> Option<PathBuf> {
    let family = wide("OpenAI.Codex_2p2nqsd0c76g0");
    let (mut count, mut length) = (0u32, 0u32);
    // The first call sizes the array of pointers and its UTF-16 backing store.
    if unsafe {
        GetPackagesByPackageFamily(
            family.as_ptr(),
            &mut count,
            null_mut(),
            &mut length,
            null_mut(),
        )
    } != ERROR_INSUFFICIENT_BUFFER
        || count == 0
        || length == 0
    {
        return None;
    }
    let mut names = vec![null_mut(); count as usize];
    let mut buffer = vec![0u16; length as usize];
    if unsafe {
        GetPackagesByPackageFamily(
            family.as_ptr(),
            &mut count,
            names.as_mut_ptr(),
            &mut length,
            buffer.as_mut_ptr(),
        )
    } != ERROR_SUCCESS
    {
        return None;
    }
    // Each name points into buffer, which stays alive throughout both calls.
    let mut paths = Vec::new();
    for name in names.into_iter().take(count as usize) {
        if name.is_null() {
            continue;
        }
        let mut len = 0;
        if unsafe { GetPackagePathByFullName(name, &mut len, null_mut()) }
            != ERROR_INSUFFICIENT_BUFFER
            || len < 2
        {
            continue;
        }
        let mut path = vec![0u16; len as usize];
        if unsafe { GetPackagePathByFullName(name, &mut len, path.as_mut_ptr()) } != ERROR_SUCCESS {
            continue;
        }
        let end = path.iter().position(|&c| c == 0)?;
        let root = PathBuf::from(OsString::from_wide(&path[..end]));
        let cli = root.join(r"app\resources\codex.exe");
        if cli.is_absolute() && cli.is_file() {
            let version = root
                .file_name()?
                .to_string_lossy()
                .split('_')
                .nth(1)
                .unwrap_or_default()
                .split('.')
                .filter_map(|v| v.parse::<u32>().ok())
                .collect::<Vec<_>>();
            paths.push((version, cli));
        }
    }
    paths
        .into_iter()
        .max_by_key(|(version, _)| version.clone())
        .map(|(_, path)| path)
}

pub fn find_codex() -> Option<PathBuf> {
    if let Some(cli) = desktop_codex() {
        return Some(cli);
    }
    // Only conventional user installs. Do not take an arbitrary exe from a
    // project, editor, current directory or the launcher's inherited PATH.
    let mut candidates = Vec::new();
    if let Some(home) = env::var_os("USERPROFILE") {
        candidates.push(Path::new(&home).join(r".local\bin\codex.exe"));
    }
    if let Some(appdata) = env::var_os("APPDATA") {
        let npm = Path::new(&appdata).join(r"npm\node_modules\@openai\codex");
        for dir in [
            npm.clone(),
            npm.join(r"node_modules\@openai\codex-win32-x64"),
        ] {
            candidates.push(dir.join(r"vendor\x86_64-pc-windows-msvc\codex\codex.exe"));
        }
    }
    candidates
        .into_iter()
        .find(|p| p.is_absolute() && p.is_file())
}

#[doc(hidden)]
pub fn test_executable() -> Result<(PathBuf, PathBuf)> {
    let exe = find_codex().context("请安装 Codex")?;
    Ok((exe, ensure_workspace(&base()?)?))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn mcp_only_save_survives_reload_and_removal_and_preserves_guide() -> Result<()> {
        let dir = env::temp_dir().join(format!("Rewire-mcp-{}", uuid::Uuid::new_v4()));
        let machine = "ab".repeat(32);
        let mut cfg = Config::load_from(&dir, &machine)?;
        let old = cfg.clone();
        let mut next = cfg.clone();
        next.mcp = crate::mcp::Servers::parse(
            r#"{"mcpServers":{"docs":{"url":"https://example.org/mcp"}}}"#,
        )?;
        cfg.apply(next.clone(), None)?;
        assert_eq!(Config::load_from(&dir, &machine)?, next);
        cfg.apply(old.clone(), None)?;
        assert_eq!(Config::load_from(&dir, &machine)?, old);
        assert_eq!(
            fs::read(old.workspace.join("AGENTS.md"))?,
            crate::guide::DEFAULT
        );
        assert_eq!(fs::read_dir(&dir)?.count(), 2);
        fs::remove_dir_all(dir)?;
        Ok(())
    }
    #[test]
    fn automatic_workspace_ignores_old_paths_and_preserves_name() -> Result<()> {
        let temp = env::temp_dir().join(format!("Rewire-settings-{}", uuid::Uuid::new_v4()));
        let dir = temp.join("用户目录").join("Rewire");
        let old = temp.join("legacy");
        let machine = "ab".repeat(32);
        let fresh = Config::load_from(&dir, &machine)?;
        assert_eq!(fresh.workspace, dir.join("workspace"));
        assert!(fresh.workspace.is_dir());
        let file = dir.join("settings.json");
        fs::write(
            &file,
            serde_json::to_vec(
                &serde_json::json!({"name":"A","codex":old.join("codex.exe"),"workspace":old}),
            )?,
        )?;
        let mut cfg = Config::load_from(&dir, &machine)?;
        assert_eq!(cfg.name, "A");
        assert_eq!(cfg.workspace, fresh.workspace);
        assert!(!old.exists());
        assert_eq!(
            serde_json::from_slice::<serde_json::Value>(&fs::read(&file)?)?,
            serde_json::json!({"name":"A"})
        );
        cfg.name = "测试".into();
        cfg.save_in(&dir)?;
        assert_eq!(Config::load_from(&dir, &machine)?, cfg);
        let rules = cfg.workspace.join("AGENTS.md");
        assert_eq!(fs::read(&rules)?, crate::guide::DEFAULT);
        fs::remove_file(&rules)?;
        fs::remove_file(&file)?;
        for p in [cfg.workspace, dir, temp.join("用户目录"), temp] {
            fs::remove_dir(p)?;
        }
        Ok(())
    }

    #[test]
    fn upgrade_imports_only_name_and_preserves_user_instructions() -> Result<()> {
        let dir = env::temp_dir().join(format!("Rewire-upgrade-{}", uuid::Uuid::new_v4()));
        let old_dir = dir.join("Desktop");
        let old_file = old_dir.join("settings.json");
        let old_note = old_dir.join("workspace").join("note.txt");
        let rules = dir.join("workspace").join("AGENTS.md");
        let machine = "cd".repeat(32);
        fs::create_dir_all(old_dir.join("workspace"))?;
        fs::create_dir_all(dir.join("workspace"))?;
        let old = br#"{"name":"A","workspace":"ignored","codex":"ignored"}"#;
        fs::write(&old_file, old)?;
        fs::write(&old_note, "keep")?;
        fs::write(&rules, "用户自己的约定")?;
        let mut cfg = Config::load_from(&dir, &machine)?;
        assert_eq!(cfg.name, "A");
        assert_eq!(cfg.workspace, dir.join("workspace"));
        assert_eq!(
            read_settings(&dir.join("settings.json"))?,
            Some(serde_json::json!({"name":"A"}))
        );
        assert_eq!(fs::read_to_string(&rules)?, "用户自己的约定");
        cfg.name = "B".into();
        cfg.save_in(&dir)?;
        fs::write(&rules, "")?;
        assert_eq!(Config::load_from(&dir, &machine)?, cfg);
        assert!(fs::read(&rules)?.is_empty());
        fs::remove_file(&rules)?;
        assert_eq!(Config::load_from(&dir, &machine)?, cfg);
        assert!(!rules.exists());
        crate::guide::Change::prepare(&cfg.workspace, crate::guide::Source::Default)?
            .confirm(&cfg.workspace)?;
        assert_eq!(fs::read(&rules)?, crate::guide::DEFAULT);
        assert_eq!(fs::read(&old_file)?, old);
        assert_eq!(fs::read_to_string(&old_note)?, "keep");
        for file in [rules, old_file, old_note, dir.join("settings.json")] {
            fs::remove_file(file)?;
        }
        for folder in [cfg.workspace, old_dir.join("workspace"), old_dir, dir] {
            fs::remove_dir(folder)?;
        }
        Ok(())
    }
}
