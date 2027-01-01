//! Reopen under the permitted root for each block. Do not keep file handles
//! in registrations or block execution while a viewer chooses where to save.
use super::{
    DENIED, Directory, Result, io_reason,
    regular::{open_regular, single_file},
};
use crate::wire::projects::{DOWNLOAD_BLOCK, MAX_DOWNLOAD};
use serde_json::{Value, json};
use sha2::{Digest, Sha256};
use std::{
    fs::File,
    io::{Read, Seek, SeekFrom},
};

fn revision(file: &File) -> Result<(u64, String)> {
    let meta = file.metadata().map_err(io_reason)?;
    if !single_file(file) {
        return Err(DENIED);
    }
    let mut id = Sha256::new();
    id.update(meta.len().to_le_bytes());
    #[cfg(target_os = "linux")]
    {
        use std::os::unix::fs::MetadataExt;
        id.update(meta.dev().to_le_bytes());
        id.update(meta.ino().to_le_bytes());
        id.update(meta.ctime().to_le_bytes());
        id.update(meta.ctime_nsec().to_le_bytes());
        id.update(meta.mtime().to_le_bytes());
        id.update(meta.mtime_nsec().to_le_bytes());
    }
    #[cfg(windows)]
    {
        use std::os::windows::io::AsRawHandle;
        use windows_sys::Win32::Storage::FileSystem::GetFileInformationByHandle;
        // SAFETY: the file is live and Windows initializes info on success.
        let info = unsafe {
            let mut info = std::mem::zeroed();
            if GetFileInformationByHandle(file.as_raw_handle(), &mut info) == 0 {
                return Err(DENIED);
            }
            info
        };
        id.update(info.dwVolumeSerialNumber.to_le_bytes());
        id.update(info.nFileIndexHigh.to_le_bytes());
        id.update(info.nFileIndexLow.to_le_bytes());
        id.update(info.ftLastWriteTime.dwHighDateTime.to_le_bytes());
        id.update(info.ftLastWriteTime.dwLowDateTime.to_le_bytes());
    }
    Ok((meta.len(), format!("{:x}", id.finalize())))
}

pub(super) fn block(dir: &Directory, name: &str, index: usize) -> Result<Value> {
    let mut file = open_regular(dir, name)?;
    let (size, version) = revision(&file)?;
    if size > MAX_DOWNLOAD {
        return Err("file-size");
    }
    let start = index as u64 * DOWNLOAD_BLOCK;
    if start >= size && index != 0 {
        return Err("file-changed");
    }
    let mut bytes = vec![0; (size - start).min(DOWNLOAD_BLOCK) as usize];
    file.seek(SeekFrom::Start(start)).map_err(io_reason)?;
    file.read_exact(&mut bytes).map_err(|_| "file-changed")?;
    if revision(&file)? != (size, version.clone()) {
        return Err("file-changed");
    }
    Ok(json!({
        "offset": index, "size": size, "version": version,
        "digest": format!("{:x}", Sha256::digest(&bytes)),
        "data": rune_base64::STANDARD.encode(&bytes)
    }))
}
