use super::{Space, System, Ticks};
use std::{mem::size_of, path::Path, ptr::null_mut};
use windows_sys::Win32::{
    Foundation::FILETIME,
    Storage::FileSystem::GetDiskFreeSpaceExW,
    System::{
        SystemInformation::{GetWindowsDirectoryW, GlobalMemoryStatusEx, MEMORYSTATUSEX},
        Threading::GetSystemTimes,
    },
};

pub(super) const SYSTEM: System = System::Windows;
pub(super) fn cpu() -> Option<Ticks> {
    let (mut idle, mut kernel, mut user) = (
        FILETIME::default(),
        FILETIME::default(),
        FILETIME::default(),
    );
    // SAFETY: All three outputs are writable FILETIMEs. Kernel includes idle.
    if unsafe { GetSystemTimes(&mut idle, &mut kernel, &mut user) } == 0 {
        return None;
    }
    let val = |f: FILETIME| ((f.dwHighDateTime as u64) << 32) | f.dwLowDateTime as u64;
    Some(Ticks {
        total: val(kernel).checked_add(val(user))?,
        idle: val(idle),
    })
}
pub(super) fn memory() -> (Option<Space>, Option<Space>) {
    let mut m = MEMORYSTATUSEX {
        dwLength: size_of::<MEMORYSTATUSEX>() as u32,
        ..Default::default()
    };
    // SAFETY: length matches the initialized structure.
    let ok = unsafe { GlobalMemoryStatusEx(&mut m) } != 0;
    (
        if ok {
            Space::from_free(m.ullTotalPhys, m.ullAvailPhys)
        } else {
            None
        },
        None,
    )
}
pub(super) fn volumes(_: &Path) -> Vec<(String, Space)> {
    let mut buf = [0u16; 512];
    // SAFETY: only pass the directory on success with room for its trailing NUL.
    let n = unsafe { GetWindowsDirectoryW(buf.as_mut_ptr(), buf.len() as u32) } as usize;
    if n == 0 || n >= buf.len() {
        return vec![];
    }
    let (mut available, mut total) = (0, 0);
    if unsafe { GetDiskFreeSpaceExW(buf.as_ptr(), &mut available, &mut total, null_mut()) } == 0 {
        return vec![];
    }
    Space::from_free(total, available)
        .map(|s| ("system".into(), s))
        .into_iter()
        .collect()
}
