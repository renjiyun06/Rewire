//! Shared by reply publication and project previews. Pin every ancestor,
//! reject links on the opened file itself and bound the read even during a write.
use super::{DENIED, Directory, Result, component, io_reason};
use std::{
    fs::{File, OpenOptions},
    io::Read,
};

pub(super) fn open_regular(dir: &Directory, name: &str) -> Result<File> {
    if !component(name) {
        return Err(DENIED);
    }
    let path = dir.path().join(name);
    let mut opts = OpenOptions::new();
    opts.read(true);
    #[cfg(target_os = "linux")]
    {
        use std::os::unix::fs::OpenOptionsExt;
        opts.custom_flags(libc::O_NOFOLLOW | libc::O_NONBLOCK | libc::O_NOCTTY);
    }
    #[cfg(windows)]
    {
        use std::os::windows::fs::OpenOptionsExt;
        use windows_sys::Win32::Storage::FileSystem::*;
        opts.share_mode(FILE_SHARE_READ)
            .custom_flags(FILE_FLAG_OPEN_REPARSE_POINT);
    }
    let file = opts.open(path).map_err(io_reason)?;
    if !file.metadata().map_err(io_reason)?.is_file() || !single_file(&file) {
        return Err(DENIED);
    }
    Ok(file)
}

pub(crate) fn read_regular(dir: &Directory, name: &str, limit: usize) -> Result<Vec<u8>> {
    let file = open_regular(dir, name)?;
    let meta = file.metadata().map_err(io_reason)?;
    if meta.len() > limit as u64 {
        return Err("file-size");
    }
    let mut bytes = Vec::with_capacity(meta.len() as usize);
    (&file)
        .take(limit as u64 + 1)
        .read_to_end(&mut bytes)
        .map_err(io_reason)?;
    let after = file.metadata().map_err(io_reason)?;
    if bytes.len() as u64 != meta.len()
        || meta.modified().ok() != after.modified().ok()
        || !single_file(&file)
    {
        return Err(DENIED);
    }
    Ok(bytes)
}

#[cfg(target_os = "linux")]
pub(super) fn single_file(file: &File) -> bool {
    use std::os::unix::fs::MetadataExt;
    file.metadata().is_ok_and(|m| m.nlink() == 1)
}
#[cfg(windows)]
pub(super) fn single_file(file: &File) -> bool {
    use std::os::windows::io::AsRawHandle;
    use windows_sys::Win32::Storage::FileSystem::*;
    // SAFETY: file owns a live handle. The API initializes info before success.
    unsafe {
        let mut info = std::mem::zeroed();
        GetFileInformationByHandle(file.as_raw_handle(), &mut info) != 0
            && info.nNumberOfLinks == 1
            && info.dwFileAttributes & FILE_ATTRIBUTE_REPARSE_POINT == 0
    }
}
