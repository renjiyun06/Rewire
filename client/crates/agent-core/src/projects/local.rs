//! Only a local project can dispatch to an application. Remote downloads
//! use an explicit local destination and never resolve a remote path here.
use super::{Directory, project_path, regular::open_regular, roots, valid_root};
use crate::{process::wide, wire::projects::Project};
use anyhow::{Context, Result, anyhow, ensure};
use std::{
    env, fs, io,
    path::{Path, PathBuf},
    time::Duration,
};
use uuid::Uuid;
use windows_sys::Win32::Storage::FileSystem::{CopyFileW, MoveFileW};

const DENIED: &str = "请检查项目目录权限。链接和特殊文件不能打开。";
const EXPIRED: Duration = Duration::from_secs(7 * 24 * 3600);

/// A Unix leaf need not be a valid Windows filename. Never prefill a path,
/// a device, a shell shortcut or a misleading direction override.
pub fn suggested_name(name: &str) -> &str {
    if super::component(name)
        && !name
            .chars()
            .any(|c| matches!(c, '\u{202a}'..='\u{202e}' | '\u{2066}'..='\u{2069}'))
        && !matches!(
            name.rsplit('.')
                .next()
                .unwrap_or("")
                .to_ascii_lowercase()
                .as_str(),
            "lnk" | "url" | "scf" | "pif" | "website" | "library-ms" | "search-ms"
        )
    {
        name
    } else {
        "Rewire-download.bin"
    }
}

/// Stage in the selected folder. Only the still-authorized UI may publish.
pub struct DownloadFile {
    _dir: Directory,
    dest: PathBuf,
    temp: Option<PathBuf>,
    out: Option<fs::File>,
}

impl DownloadFile {
    pub fn create(dest: PathBuf) -> Result<Self> {
        ensure!(valid_root(&dest), "请选择本机上的有效文件名。");
        let parent = dest.parent().context(DENIED)?;
        let dir = Directory::open(parent).map_err(|_| anyhow!("请选择可写的本机目录。"))?;
        ensure!(!dest.try_exists()?, "文件已存在，请换一个文件名。");
        let temp = parent.join(format!(".rewire-{}.part", Uuid::new_v4()));
        let out = fs::File::create_new(&temp).context("无法创建下载文件，请检查目录权限。")?;
        Ok(Self {
            _dir: dir,
            dest,
            temp: Some(temp),
            out: Some(out),
        })
    }

    pub fn append(&mut self, bytes: &[u8]) -> Result<()> {
        use io::Write;
        self.out
            .as_mut()
            .context(DENIED)?
            .write_all(bytes)
            .context("写入失败，请检查磁盘空间。")
    }

    pub fn finish(&mut self) -> Result<()> {
        use std::{os::windows::io::AsRawHandle, ptr::null_mut};
        use windows_sys::Win32::{
            Storage::FileSystem::GetVolumeInformationByHandleW,
            System::SystemServices::FILE_NAMED_STREAMS,
        };
        let out = self.out.as_ref().context(DENIED)?;
        out.sync_all().context("文件未能写入磁盘。")?;
        // Don't create a literal colon-suffixed sibling on non-stream volumes.
        let mut flags = 0;
        // SAFETY: the handle is live, all unrequested buffers have length zero.
        let ok = unsafe {
            GetVolumeInformationByHandleW(
                out.as_raw_handle(),
                null_mut(),
                0,
                null_mut(),
                null_mut(),
                &mut flags,
                null_mut(),
                0,
            )
        };
        if ok != 0 && flags & FILE_NAMED_STREAMS != 0 {
            let mut zone = self
                .temp
                .as_ref()
                .context(DENIED)?
                .as_os_str()
                .to_os_string();
            zone.push(":Zone.Identifier");
            fs::write(zone, b"[ZoneTransfer]\r\nZoneId=3\r\n").context("无法标记下载来源。")?;
        }
        drop(self.out.take());
        Ok(())
    }

    pub fn publish(mut self) -> Result<PathBuf> {
        ensure!(self.out.is_none(), "文件尚未下载完成。");
        let path = self.temp.as_ref().context(DENIED)?;
        // SAFETY: buffers are live and NUL terminated. MoveFileW does not replace.
        if unsafe { MoveFileW(wide(path).as_ptr(), wide(&self.dest).as_ptr()) } == 0 {
            anyhow::bail!("无法保存，请检查文件名是否重复和目标目录权限。");
        }
        self.temp = None;
        Ok(self.dest.clone())
    }
}

impl Drop for DownloadFile {
    fn drop(&mut self) {
        drop(self.out.take());
        if let Some(path) = &self.temp {
            let _ = fs::remove_file(path);
        }
    }
}

impl Project {
    /// A user-selected destination is a new independent file. Automatic opens
    /// use a private, read-only snapshot so Save never writes into the project.
    pub fn copy_local_file(
        &self,
        workspace: &Path,
        parts: &[String],
        save_as: Option<&Path>,
    ) -> Result<PathBuf> {
        let allowed = roots(env::var_os("REWIRE_PROJECT_ROOTS").as_deref());
        let cache = workspace
            .parent()
            .context("无法定位本机工作目录。")?
            .join("project-copies");
        copy(&self.path, parts, &allowed, &cache, save_as)
    }
}

fn copy(
    root: &str,
    parts: &[String],
    allowed: &[PathBuf],
    cache: &Path,
    save_as: Option<&Path>,
) -> Result<PathBuf> {
    let name = parts.last().context(DENIED)?;
    let source = project_path(root, parts, allowed).map_err(|_| anyhow!(DENIED))?;
    let parent = Directory::open(source.parent().context(DENIED)?).map_err(|_| anyhow!(DENIED))?;
    // The handle denies writes and deletes. Keep it and the ancestor handles
    // alive through the native copy, including on mapped drives.
    let _source = open_regular(&parent, name).map_err(|reason| match reason {
        "project-missing" => anyhow!("文件已移走，请刷新目录。"),
        _ => anyhow!("文件被占用、无权读取或是链接。请关闭占用它的程序后重试。"),
    })?;
    let target = if let Some(dest) = save_as {
        ensure!(valid_root(dest), "请选择本机上的有效文件名。");
        dest.to_owned()
    } else {
        ensure!(valid_root(cache), "无法定位本机副本目录。");
        let _profile =
            Directory::open(cache.parent().context(DENIED)?).map_err(|_| anyhow!(DENIED))?;
        match fs::create_dir(cache) {
            Ok(()) => (),
            Err(e) if e.kind() == io::ErrorKind::AlreadyExists => (),
            Err(_) => anyhow::bail!("无法创建本机副本目录。"),
        }
        let _cache = Directory::open(cache).map_err(|_| anyhow!(DENIED))?;
        cleanup(cache, EXPIRED);
        let dir = cache.join(Uuid::new_v4().simple().to_string());
        fs::create_dir(&dir).context("无法创建本机副本目录。")?;
        dir.join(name)
    };
    let _target_dir =
        Directory::open(target.parent().context(DENIED)?).map_err(|_| anyhow!(DENIED))?;
    // No overwrite, no in-memory buffer for videos or archives. Use the OS
    // file copy so named streams (including Zone.Identifier) travel with it.
    // SAFETY: both NUL-terminated buffers remain live throughout the call.
    if unsafe { CopyFileW(wide(&source).as_ptr(), wide(&target).as_ptr(), 1) } == 0 {
        if io::Error::last_os_error().kind() == io::ErrorKind::AlreadyExists {
            anyhow::bail!("文件已存在，请换一个文件名。");
        }
        anyhow::bail!("无法复制文件，请检查磁盘空间和目标目录权限。");
    }
    if save_as.is_none() {
        let mut permissions = fs::metadata(&target)?.permissions();
        permissions.set_readonly(true);
        fs::set_permissions(&target, permissions).context("无法将本机副本设为只读。")?;
    }
    Ok(target)
}

// Only reap our old, untouched, read-only snapshots. Never follow junctions,
// remove a directory recursively, or remove files saved alongside a copy.
fn cleanup(cache: &Path, expiry: Duration) {
    let Ok(entries) = fs::read_dir(cache) else {
        return;
    };
    for entry in entries.flatten() {
        let path = entry.path();
        let Some(id) = entry
            .file_name()
            .to_str()
            .and_then(|s| Uuid::parse_str(s).ok())
        else {
            continue;
        };
        if entry.file_name() != id.simple().to_string().as_str() {
            continue;
        }
        let Ok(age) = entry
            .metadata()
            .and_then(|m| m.created())
            .map(|t| t.elapsed().unwrap_or_default())
        else {
            continue;
        };
        if age < expiry {
            continue;
        }
        let Ok(dir) = Directory::open(&path) else {
            continue;
        };
        let Ok(mut children) = fs::read_dir(&path) else {
            continue;
        };
        if let Some(Ok(item)) = children.next() {
            if children.next().is_some() {
                continue;
            }
            let Some(name) = item.file_name().to_str().map(String::from) else {
                continue;
            };
            let Ok(file) = open_regular(&dir, &name) else {
                continue;
            };
            let Ok(mut p) = file.metadata().map(|m| m.permissions()) else {
                continue;
            };
            if !p.readonly() {
                continue;
            }
            p.set_readonly(false);
            if fs::set_permissions(item.path(), p).is_err() {
                continue;
            }
            drop(file);
            let _ = fs::remove_file(item.path());
        }
        drop(dir);
        let _ = fs::remove_dir(path);
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn download_never_interprets_a_path_or_exposes_a_partial_file() {
        for name in [
            r"C:\bad",
            r"..\x",
            "NUL",
            "file:ads",
            "a.URL",
            "a.LnK",
            "a\u{202e}.xls",
        ] {
            assert_eq!(suggested_name(name), "Rewire-download.bin");
        }
        assert_eq!(suggested_name("预算 1.xlsx"), "预算 1.xlsx");
        let tmp = env::temp_dir().join(Uuid::new_v4().to_string());
        fs::create_dir_all(&tmp).unwrap();
        let dest = tmp.join("预算 1.xlsx");
        let stage = || {
            let mut file = DownloadFile::create(dest.clone()).unwrap();
            file.append(&[0, 255, 32]).unwrap();
            assert!(!dest.exists());
            file.finish().unwrap();
            file
        };
        drop(stage());
        assert_eq!(fs::read_dir(&tmp).unwrap().count(), 0);
        let file = stage();
        fs::write(&dest, "keep").unwrap();
        assert!(file.publish().is_err());
        assert!(DownloadFile::create(dest.clone()).is_err());
        assert_eq!(fs::read(&dest).unwrap(), b"keep");
        fs::remove_file(&dest).unwrap();
        assert_eq!(stage().publish().unwrap(), dest);
        assert_eq!(fs::read(&dest).unwrap(), [0, 255, 32]);
        fs::remove_dir_all(tmp).unwrap();
    }

    #[test]
    fn local_copy_is_exact_unique_read_only_and_never_overwrites() {
        let tmp = env::temp_dir().join(Uuid::new_v4().to_string());
        let project = tmp.join("资料");
        let cache = tmp.join("cache");
        fs::create_dir_all(project.join("计划")).unwrap();
        let filename = "预算 1.XLSX";
        let origin = project.join("计划").join(filename);
        let data = vec![0x87; 400_000];
        fs::write(&origin, &data).unwrap();
        let parts = &["计划".into(), filename.into()];
        let allowed = &[project.clone()];
        let root = project.to_str().unwrap();
        let create = |dest: Option<&Path>| copy(root, parts, allowed, &cache, dest);
        let first = create(None).unwrap();
        let second = create(None).unwrap();
        assert_ne!(first, second);
        assert_eq!(first.file_name().unwrap(), filename);
        assert!(fs::metadata(&first).unwrap().permissions().readonly());
        assert!(!fs::metadata(&origin).unwrap().permissions().readonly());
        assert_eq!(fs::read(&first).unwrap(), data);
        let dest = tmp.join("另存.xlsx");
        assert_eq!(create(Some(&dest)).unwrap(), dest);
        assert_eq!(fs::read(&dest).unwrap(), data);
        fs::write(&dest, b"keep").unwrap();
        assert!(create(Some(&dest)).is_err());
        assert_eq!(fs::read(&dest).unwrap(), b"keep");
        assert!(copy(root, parts, &[], &cache, None).is_err());
        for bad in ["..", "../data", "C:", "CON", "data:ads", "file.", "file "] {
            assert!(copy(root, &[bad.into(), filename.into()], allowed, &cache, None).is_err());
        }
        fs::hard_link(&origin, tmp.join("link")).unwrap();
        assert!(create(None).is_err());
        cleanup(&cache, EXPIRED);
        assert!(first.exists());
        let other = second.with_file_name("用户文件");
        fs::write(&other, b"keep").unwrap();
        cleanup(&cache, Duration::ZERO);
        assert!(!first.exists() && second.exists() && other.exists());
        assert_eq!(fs::read(origin).unwrap(), data);
        fs::remove_file(other).unwrap();
        cleanup(&cache, Duration::ZERO);
        fs::remove_dir_all(tmp).unwrap();
    }
}
