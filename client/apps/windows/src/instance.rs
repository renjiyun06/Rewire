//! Local Windows startup and handoff. All released Rune clients use the same
//! Show/Exit events, including when running windowless. Never kill by name.
use crate::{
    config::VERSION,
    process::{check, owned, wide},
};
use anyhow::{Context, Result, bail, ensure};
use sha2::{Digest, Sha256};
use std::{
    ffi::OsString,
    io,
    marker::PhantomData,
    mem::size_of,
    os::windows::{
        ffi::OsStringExt,
        io::{AsRawHandle, OwnedHandle},
    },
    path::{Path, PathBuf},
    ptr::{null, null_mut},
    sync::Arc,
    thread,
    time::{Duration, Instant},
};
use windows_sys::Win32::{
    Foundation::*, Storage::FileSystem::*, System::Threading::*, UI::WindowsAndMessaging::*,
};

const ROOT: &str = r"Local\Rewire.Desktop";
const CLASSIC: &str = r"Local\Rewire.Lan.DesktopAgent";
const SHUTDOWN_MS: u32 = 22_000; // Old workers have a 14 second exit watchdog.

#[derive(Clone, Copy, Debug, PartialEq, Eq, PartialOrd, Ord)]
struct Release(u16, u16, u16);

impl Release {
    fn parse(s: &str) -> Result<Self> {
        let mut parts = s.split('.');
        let mut n =
            || -> Result<u16> { Ok(parts.next().context("无效的代理版本号")?.parse()?) };
        let v = Self(n()?, n()?, n()?);
        ensure!(parts.next().is_none(), "无效的代理版本号");
        Ok(v)
    }

    fn from_exe(file: &Path) -> Option<Self> {
        let path = wide(file);
        unsafe {
            let size = GetFileVersionInfoSizeW(path.as_ptr(), null_mut());
            if size == 0 || size > 1024 * 1024 {
                return None;
            }
            let mut data = vec![0u32; (size as usize).div_ceil(4)];
            let block = data.as_mut_ptr().cast();
            if GetFileVersionInfoW(path.as_ptr(), 0, size, block) == 0 {
                return None;
            }
            // The released desktop EXEs use the neutral Unicode version table.
            // Query the product and original filename, never the download name.
            for (field, value) in [
                ("ProductName", "Rewire Agent"),
                ("OriginalFilename", "Rewire-Agent.exe"),
            ] {
                let key = wide(format!(r"\StringFileInfo\000004b0\{}", field));
                let (mut ptr, mut len) = (null_mut(), 0);
                let expected = wide(value);
                if VerQueryValueW(block, key.as_ptr(), &mut ptr, &mut len) == 0
                    || ptr.is_null()
                    || len as usize != expected.len()
                    || std::slice::from_raw_parts(ptr.cast::<u16>(), len as usize) != expected
                {
                    return None;
                }
            }
            let (mut ptr, mut len) = (null_mut(), 0);
            if VerQueryValueW(block, wide(r"\").as_ptr(), &mut ptr, &mut len) == 0
                || ptr.is_null()
                || (len as usize) < size_of::<VS_FIXEDFILEINFO>()
            {
                return None;
            }
            let meta = ptr.cast::<VS_FIXEDFILEINFO>().read_unaligned();
            if meta.dwSignature != 0xfeef04bd {
                return None;
            }
            Some(Self(
                (meta.dwProductVersionMS >> 16) as u16,
                meta.dwProductVersionMS as u16,
                (meta.dwProductVersionLS >> 16) as u16,
            ))
        }
    }
}

// A Win32 mutex must be released by the acquiring thread.
struct Guard(OwnedHandle, PhantomData<*mut ()>);
impl Guard {
    fn acquire(name: &str, ms: u32) -> Result<Option<Self>> {
        let h = unsafe { owned(CreateMutexW(null(), 0, wide(name).as_ptr()))? };
        match unsafe { WaitForSingleObject(h.as_raw_handle(), ms) } {
            WAIT_OBJECT_0 | WAIT_ABANDONED => Ok(Some(Self(h, PhantomData))),
            WAIT_TIMEOUT => Ok(None),
            _ => Err(io::Error::last_os_error().into()),
        }
    }
}
impl Drop for Guard {
    fn drop(&mut self) {
        unsafe {
            ReleaseMutex(self.0.as_raw_handle());
        }
    }
}

struct Running {
    process: OwnedHandle,
    release: Release,
}
impl Running {
    fn wait(&self) -> Result<()> {
        match unsafe { WaitForSingleObject(self.process.as_raw_handle(), SHUTDOWN_MS) } {
            WAIT_OBJECT_0 => Ok(()),
            WAIT_TIMEOUT => bail!("原代理尚未退出，未启动第二个代理。请稍后再试。"),
            _ => Err(io::Error::last_os_error().into()),
        }
    }
}

fn image_path(process: &OwnedHandle) -> Option<PathBuf> {
    let mut len = 32768;
    let mut path = vec![0u16; len as usize];
    if unsafe {
        QueryFullProcessImageNameW(process.as_raw_handle(), 0, path.as_mut_ptr(), &mut len)
    } == 0
    {
        return None;
    }
    Some(OsString::from_wide(&path[..len as usize]).into())
}

// RuneTray is a hidden top-level window even for --tray. A window only
// identifies a candidate. Pin that process and verify its executable.
fn find_window(
    class: Option<&str>,
    title: Option<&str>,
    identify: impl Fn(&Path) -> Option<Release>,
) -> Option<(HWND, Running)> {
    let class = class.map(wide);
    let title = title.map(wide);
    let mut window = null_mut();
    loop {
        window = unsafe {
            FindWindowExW(
                null_mut(),
                window,
                class.as_ref().map_or(null(), |v| v.as_ptr()),
                title.as_ref().map_or(null(), |v| v.as_ptr()),
            )
        };
        if window.is_null() {
            return None;
        }
        let mut pid = 0;
        unsafe {
            GetWindowThreadProcessId(window, &mut pid);
        }
        if pid == 0 || pid == std::process::id() {
            continue;
        }
        let Ok(process) = (unsafe {
            owned(OpenProcess(
                PROCESS_QUERY_LIMITED_INFORMATION | PROCESS_SYNCHRONIZE,
                0,
                pid,
            ))
        }) else {
            continue;
        };
        let Some(release) = image_path(&process).as_deref().and_then(&identify) else {
            continue;
        };
        let mut current = 0;
        unsafe {
            GetWindowThreadProcessId(window, &mut current);
        }
        if pid == current
            && unsafe { WaitForSingleObject(process.as_raw_handle(), 0) } == WAIT_TIMEOUT
        {
            return Some((window, Running { process, release }));
        }
    }
}

fn tray_owner() -> Option<Running> {
    find_window(Some("RuneTray"), None, Release::from_exe).map(|(_, owner)| owner)
}

// Before v0.4 the desktop used a different mutex and a WinForms control
// window. Limit messages to the three known published binaries.
fn classic_owner() -> Option<(HWND, Running)> {
    for title in ["Rewire Agent v0.3.0", "Rewire Agent v0.2.0", "Rewire Agent"] {
        if let Some(owner) = find_window(None, Some(title), |path| {
            if std::fs::metadata(path).ok()?.len() > 16 * 1024 * 1024 {
                return None;
            }
            let hash = Sha256::digest(std::fs::read(path).ok()?);
            match format!("{hash:x}").as_str() {
                "bc37ed4d460da1863c0aa99d04ff56dc570faa1c17752041e4a114d550d50238" => {
                    Some(Release(0, 3, 0))
                }
                "a03a8d907e3d55983f9ac40b17d98ff97889134df2f5acec22d18c8bbfe0ec46" => {
                    Some(Release(0, 2, 0))
                }
                "ce757801dcd5eca155ba5898cf2196d785f9b082543b7da6ec40611930ac6ff3" => {
                    Some(Release(0, 1, 0))
                }
                _ => None,
            }
        }) {
            return Some(owner);
        }
    }
    None
}

fn classic_gate(name: &str, version: Release, exit: bool) -> Result<Option<Guard>> {
    if let Some(guard) = Guard::acquire(name, 0)? {
        return Ok(Some(guard));
    }
    let deadline = Instant::now() + Duration::from_secs(5);
    loop {
        if let Some((window, owner)) = classic_owner() {
            ensure!(version > owner.release, "已运行更新的代理");
            if owner.release == Release(0, 3, 0) {
                let msg = unsafe {
                    RegisterWindowMessageW(wide("Rewire.Lan.DesktopAgent.Activate.v1").as_ptr())
                };
                ensure!(msg != 0, "未能登记代理退出消息");
                let code = ((version.0 as isize) << 32)
                    | ((version.1 as isize) << 16)
                    | version.2 as isize;
                check(unsafe { PostMessageW(window, msg, if exit { 2 } else { 3 }, code) })?;
            } else {
                check(unsafe { PostMessageW(window, WM_CLOSE, 0, 0) })?;
            }
            if exit {
                return Ok(None);
            }
            owner.wait()?;
            return Ok(Some(
                Guard::acquire(name, 1000)?.context("原代理未释放运行权限")?,
            ));
        }
        if let Some(g) = Guard::acquire(name, 100)? {
            return Ok(Some(g));
        }
        ensure!(
            Instant::now() < deadline,
            "无法确认正在运行的早期代理，请稍后再试。"
        );
    }
}

pub struct Signals {
    show: OwnedHandle,
    exit: OwnedHandle,
}
impl Signals {
    fn open(root: &str) -> Result<(Self, bool)> {
        let exit_name = wide(format!("{root}.Exit"));
        let show_name = wide(format!("{root}.Show"));
        unsafe {
            let exit = owned(CreateEventW(null(), 1, 0, exit_name.as_ptr()))?;
            let event = CreateEventW(null(), 0, 0, show_name.as_ptr());
            let exists = GetLastError() == ERROR_ALREADY_EXISTS;
            Ok((
                Self {
                    show: owned(event)?,
                    exit,
                },
                exists,
            ))
        }
    }

    pub fn wait_for_show(&self) -> bool {
        let events = [self.exit.as_raw_handle(), self.show.as_raw_handle()];
        unsafe { WaitForMultipleObjects(2, events.as_ptr(), 0, INFINITE) == WAIT_OBJECT_0 + 1 }
    }
}

pub struct Instance {
    signals: Arc<Signals>,
    _classic: Guard,
    launch: Option<Guard>,
}

impl Instance {
    pub fn enter(exit: bool, background: bool) -> Result<Option<Self>> {
        Self::enter_at(
            ROOT,
            CLASSIC,
            Release::parse(VERSION)?,
            exit,
            background,
            tray_owner,
        )
    }

    fn enter_at(
        root: &str,
        classic: &str,
        version: Release,
        exit: bool,
        background: bool,
        owner: impl Fn() -> Option<Running>,
    ) -> Result<Option<Self>> {
        let launch = Guard::acquire(&format!("{root}.Launch"), 45_000)?
            .context("另一个代理正在更新，请稍后再试。")?;
        let deadline = Instant::now() + Duration::from_secs(8);
        let signals = loop {
            let (signals, exists) = Signals::open(root)?;
            if !exists {
                break signals;
            }
            if exit {
                check(unsafe { SetEvent(signals.exit.as_raw_handle()) })?;
                return Ok(None);
            }
            if let Some(running) = owner() {
                if version <= running.release {
                    if !background {
                        unsafe {
                            AllowSetForegroundWindow(GetProcessId(running.process.as_raw_handle()));
                        }
                        check(unsafe { SetEvent(signals.show.as_raw_handle()) })?;
                    }
                    return Ok(None);
                }
                // Keep Show alive across handoff: even a concurrently launched
                // old binary must see an owner. The legacy listener drops its
                // handles *before* its workers and tray have finished closing.
                check(unsafe { SetEvent(signals.exit.as_raw_handle()) })?;
                running.wait()?;
                // Exit is manual-reset. Reuse it only after the old process is gone.
                check(unsafe { ResetEvent(signals.exit.as_raw_handle()) })?;
                break signals;
            }
            // A legacy process can be starting or already shutting down.
            // Release our references so we never observe our own stale events.
            drop(signals);
            ensure!(
                Instant::now() < deadline,
                "无法确认正在运行的代理版本，已保留原代理。请稍后再试。"
            );
            thread::sleep(Duration::from_millis(80));
        };
        let guard = classic_gate(classic, version, exit)?;
        if exit {
            return Ok(None);
        }
        Ok(Some(Self {
            signals: Arc::new(signals),
            _classic: guard.context("未取得代理运行权限")?,
            launch: Some(launch),
        }))
    }

    pub fn signals(&self) -> Arc<Signals> {
        self.signals.clone()
    }
    // Hold the launch gate until another launcher can identify this tray.
    pub fn started(&mut self) {
        self.launch.take();
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{
        env,
        io::{BufRead, BufReader, Write},
        os::windows::process::CommandExt,
        process::{Command, Stdio},
    };

    #[test]
    fn numeric_order_and_embedded_identity() -> Result<()> {
        assert!(Release::parse("0.10.0")? > Release::parse("0.9.99")?);
        assert!(Release::parse("1.0.0")? > Release::parse("0.99.9")?);
        assert!(Release::parse("1.2.10")? > Release::parse("1.2.9")?);
        for bad in ["", "1.0", "1..0", "0.8.2.1", "0.8.2b"] {
            assert!(Release::parse(bad).is_err());
        }
        assert_eq!(
            Release::from_exe(&env::current_exe()?),
            Some(Release::parse(VERSION)?)
        );
        assert_eq!(Release::from_exe(Path::new("missing.exe")), None);
        // Exercise all available pre-handoff resources without running them.
        if let Ok(dirs) = std::fs::read_dir("releases") {
            for dir in dirs.flatten() {
                let label = dir.file_name().to_string_lossy().into_owned();
                let Ok(version) = Release::parse(&label) else {
                    continue;
                };
                let exe = dir
                    .path()
                    .join(format!("Rewire-Agent-v{label}-Windows-x64.exe"));
                if version >= Release(0, 4, 0) && exe.is_file() {
                    assert_eq!(Release::from_exe(&exe), Some(version), "{label}");
                }
            }
        }
        Ok(())
    }

    // Never touch the real instance events, tray, account or network in a test.
    #[test]
    #[ignore = "subprocess fixture"]
    fn previous_owner() -> Result<()> {
        let root = env::var("REWIRE_TEST_INSTANCE")?;
        ensure!(root.starts_with(r"Local\Rewire.Test."));
        let (signals, exists) = Signals::open(&root)?;
        ensure!(!exists);
        let hwnd = unsafe {
            CreateWindowExW(
                0,
                wide("STATIC").as_ptr(),
                wide(&root).as_ptr(),
                WS_POPUP,
                0,
                0,
                0,
                0,
                null_mut(),
                null_mut(),
                null_mut(),
                null(),
            )
        };
        ensure!(!hwnd.is_null());
        println!("OWNER_READY");
        io::stdout().flush()?;
        let handles = [signals.exit.as_raw_handle(), signals.show.as_raw_handle()];
        loop {
            let state = unsafe { WaitForMultipleObjects(2, handles.as_ptr(), 0, 15000) };
            if state == WAIT_OBJECT_0 {
                break;
            }
            ensure!(state == WAIT_OBJECT_0 + 1, "fixture timed out");
            println!("OWNER_SHOWN");
            io::stdout().flush()?;
        }
        // Reproduce v0.8.1 and earlier: event handles close before worker cleanup.
        drop(signals);
        unsafe {
            DestroyWindow(hwnd);
        }
        thread::sleep(Duration::from_millis(300));
        Ok(())
    }

    #[test]
    fn repeated_launch_upgrade_and_exit() -> Result<()> {
        let root = format!(r"Local\Rewire.Test.{}", uuid::Uuid::new_v4());
        let classic = format!("{root}.Classic");
        let mut child = Command::new(env::current_exe()?)
            .args([
                "--exact",
                "instance::tests::previous_owner",
                "--ignored",
                "--nocapture",
            ])
            .env("REWIRE_TEST_INSTANCE", &root)
            .creation_flags(CREATE_NO_WINDOW)
            .stdout(Stdio::piped())
            .spawn()?;
        let mut output = BufReader::new(child.stdout.take().unwrap()).lines();
        let until = |lines: &mut std::io::Lines<BufReader<std::process::ChildStdout>>,
                     expected: &str| {
            lines.any(|line| line.is_ok_and(|s| s.contains(expected)))
        };
        ensure!(until(&mut output, "OWNER_READY"));
        let current = Release::parse(VERSION)?;
        let launch = |version, exit, background| {
            Instance::enter_at(&root, &classic, version, exit, background, || {
                find_window(Some("STATIC"), Some(&root), Release::from_exe).map(|(_, p)| p)
            })
        };
        assert!(launch(current, false, true)?.is_none());
        for version in [current, Release(0, 1, 0)] {
            assert!(launch(version, false, false)?.is_none());
            ensure!(until(&mut output, "OWNER_SHOWN"));
            assert!(child.try_wait()?.is_none());
        }
        let started = Instant::now();
        let mut new =
            launch(Release(current.0 + 1, 0, 0), false, false)?.context("no successor")?;
        assert!(child.try_wait()?.is_some_and(|s| s.success()));
        assert!(started.elapsed() >= Duration::from_millis(270));
        let gate = format!("{root}.Launch");
        assert!(
            thread::spawn(move || Guard::acquire(&gate, 0).unwrap().is_none())
                .join()
                .unwrap()
        );
        new.started();
        assert_eq!(
            unsafe { WaitForSingleObject(new.signals.exit.as_raw_handle(), 0) },
            WAIT_TIMEOUT
        );
        assert!(launch(current, true, false)?.is_none());
        assert!(!new.signals.wait_for_show());
        drop(new);
        assert!(launch(current, true, false)?.is_none());
        assert!(launch(current, false, true)?.is_some());
        Ok(())
    }
}
