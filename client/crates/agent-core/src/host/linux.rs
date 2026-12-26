use super::{Space, System, Ticks};
use std::{
    ffi::CString,
    fs,
    mem::MaybeUninit,
    os::unix::{ffi::OsStrExt, fs::MetadataExt},
    path::Path,
};

pub(super) const SYSTEM: System = System::Linux;

fn parse_cpu(line: &str) -> Option<Ticks> {
    let mut fields = line.split_ascii_whitespace();
    if fields.next()? != "cpu" {
        return None;
    }
    // guest and guest_nice are already counted in user and nice.
    let mut ticks = [0u64; 8];
    for t in &mut ticks {
        *t = fields.next()?.parse().ok()?;
    }
    Some(Ticks {
        total: ticks.into_iter().try_fold(0u64, u64::checked_add)?,
        idle: ticks[3].checked_add(ticks[4])?,
    })
}
pub(super) fn cpu() -> Option<Ticks> {
    use std::io::{BufRead, BufReader};
    let mut line = String::new();
    BufReader::new(fs::File::open("/proc/stat").ok()?)
        .read_line(&mut line)
        .ok()?;
    parse_cpu(&line)
}
fn parse_mem(s: &str) -> (Option<Space>, Option<Space>) {
    let read = |prefix: &str| {
        s.lines()
            .find_map(|line| line.strip_prefix(prefix))?
            .split_ascii_whitespace()
            .next()?
            .parse::<u64>()
            .ok()?
            .checked_mul(1024)
    };
    let pair = |all: &str, free: &str| Space::from_free(read(all)?, read(free)?);
    (
        pair("MemTotal:", "MemAvailable:"),
        pair("SwapTotal:", "SwapFree:"),
    )
}
pub(super) fn memory() -> (Option<Space>, Option<Space>) {
    parse_mem(&fs::read_to_string("/proc/meminfo").unwrap_or_default())
}
fn volume(path: &Path) -> Option<Space> {
    let path = CString::new(path.as_os_str().as_bytes()).ok()?;
    let mut raw = MaybeUninit::uninit();
    // SAFETY: statvfs writes the struct on success. path owns a NUL-terminated buffer.
    let info = unsafe {
        if libc::statvfs(path.as_ptr(), raw.as_mut_ptr()) != 0 {
            return None;
        }
        raw.assume_init()
    };
    let size = info.f_frsize;
    Space::from_free(
        info.f_blocks.checked_mul(size)?,
        info.f_bfree.checked_mul(size)?,
    )
}
pub(super) fn volumes(work: &Path) -> Vec<(String, Space)> {
    let mut result = vec![];
    let mut seen = std::collections::HashSet::new();
    let mut add = |role: &str, path: &Path| {
        if result.len() >= 10 {
            return;
        }
        let Ok(meta) = fs::metadata(path) else { return };
        if !seen.contains(&meta.dev())
            && let Some(usage) = volume(path)
            && usage.1 > 0
        {
            seen.insert(meta.dev());
            result.push((role.to_owned(), usage));
        }
    };
    add("system", Path::new("/"));
    add("work", work);
    // Kernel escapes spaces in mount points. Skip pseudo, loop and network volumes.
    for line in fs::read_to_string("/proc/self/mountinfo")
        .unwrap_or_default()
        .lines()
    {
        let Some((pre, post)) = line.split_once(" - ") else {
            continue;
        };
        let Some(src) = post.split_ascii_whitespace().nth(1) else {
            continue;
        };
        if !src.starts_with("/dev/") || src.starts_with("/dev/loop") {
            continue;
        }
        let Some(mount) = pre.split_ascii_whitespace().nth(4) else {
            continue;
        };
        if mount.starts_with("/boot") || mount.starts_with("/snap/") {
            continue;
        }
        add(
            "data",
            Path::new(&mount.replace("\\040", " ").replace("\\134", "\\")),
        );
    }
    result
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn excludes_guest_and_reclaimable_caches() {
        let cpu = parse_cpu("cpu 20 0 5 65 5 2 1 2 9 7").unwrap();
        assert_eq!((cpu.total, cpu.idle), (100, 70));
        let (ram, swap) = parse_mem(
            "MemTotal: 16 kB\nMemAvailable: 6 kB\nMemFree: 1 kB\nSwapTotal: 8 kB\nSwapFree: 7 kB\n",
        );
        assert_eq!(ram, Some(Space(10240, 16384)));
        assert_eq!(swap, Some(Space(1024, 8192)));
        assert_eq!(
            parse_mem("SwapTotal: 0 kB\nSwapFree: 0 kB"),
            (None, Some(Space(0, 0)))
        );
    }
}
