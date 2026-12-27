//! All application subprocesses run in private Windows Jobs. The resident
//! App Server owns one tree shared by its turns; cancellation uses the protocol.
use anyhow::{Context, Result, ensure};
use std::{
    ffi::OsStr,
    fs::OpenOptions,
    io::{self, PipeReader, PipeWriter},
    mem::{size_of, size_of_val},
    os::windows::{
        ffi::OsStrExt,
        io::{AsRawHandle, FromRawHandle, OwnedHandle},
    },
    path::Path,
    ptr::{null, null_mut},
    time::{Duration, Instant},
};
use windows_sys::Win32::{
    Foundation::*,
    System::{JobObjects::*, Threading::*},
};

pub fn wide(s: impl AsRef<OsStr>) -> Vec<u16> {
    s.as_ref().encode_wide().chain([0]).collect()
}

pub fn check(ok: i32) -> io::Result<()> {
    if ok == 0 {
        Err(io::Error::last_os_error())
    } else {
        Ok(())
    }
}

// Only call with handles returned by a Win32 constructor transferring ownership.
pub unsafe fn owned(h: HANDLE) -> io::Result<OwnedHandle> {
    if h.is_null() || h == INVALID_HANDLE_VALUE {
        return Err(io::Error::last_os_error());
    }
    Ok(unsafe { OwnedHandle::from_raw_handle(h) })
}

struct Attributes(Vec<usize>);
impl Attributes {
    fn new() -> io::Result<Self> {
        let mut bytes = 0;
        unsafe {
            InitializeProcThreadAttributeList(null_mut(), 2, 0, &mut bytes);
        }
        if bytes == 0 {
            return Err(io::Error::last_os_error());
        }
        let mut buf = vec![0usize; bytes.div_ceil(size_of::<usize>())];
        check(unsafe {
            InitializeProcThreadAttributeList(buf.as_mut_ptr().cast(), 2, 0, &mut bytes)
        })?;
        Ok(Self(buf))
    }
    // The handles and the borrowed slices must remain live until CreateProcessW returns.
    unsafe fn set(&mut self, key: u32, values: &[HANDLE]) -> io::Result<()> {
        check(unsafe {
            UpdateProcThreadAttribute(
                self.0.as_mut_ptr().cast(),
                0,
                key as usize,
                values.as_ptr().cast(),
                size_of_val(values),
                null_mut(),
                null(),
            )
        })
    }
}
impl Drop for Attributes {
    fn drop(&mut self) {
        unsafe {
            DeleteProcThreadAttributeList(self.0.as_mut_ptr().cast());
        }
    }
}

pub struct Child {
    job: OwnedHandle,
    process: OwnedHandle,
    pub input: Option<PipeWriter>,
    pub output: Option<PipeReader>,
}
impl Child {
    /// Direct CreateProcess, no shell. Pi installed by npm may live under a path with spaces.
    pub fn launch(exe: &Path, args: &[&str], cwd: &Path) -> Result<Self> {
        ensure!(exe.is_absolute() && cwd.is_absolute(), "需要绝对路径");
        let path = wide(exe);
        let dir = wide(cwd);
        ensure!(
            !path[..path.len() - 1].iter().any(|&c| c == 34 || c == 0)
                && !dir[..dir.len() - 1].contains(&0),
            "路径无效"
        );
        let mut line = vec![34u16];
        line.extend_from_slice(&path[..path.len() - 1]);
        line.push(34);
        for arg in args {
            ensure!(!arg.contains(['"', '\0', '\r', '\n']), "无效的启动选项");
            line.extend([32, 34]);
            line.extend(arg.encode_utf16());
            // Backslashes immediately before the closing quote are doubled.
            line.extend(arg.chars().rev().take_while(|&ch| ch == '\\').map(|_| 92));
            line.push(34);
        }
        line.push(0);
        let (child_in, input) = io::pipe()?;
        let (output, child_out) = io::pipe()?;
        let errors = OpenOptions::new().write(true).open("NUL")?;
        let pipes = [
            child_in.as_raw_handle(),
            child_out.as_raw_handle(),
            errors.as_raw_handle(),
        ];
        // Win32 receives only the explicitly listed stdio handles. The job handle
        // has no name, is never inherited and stays exclusively in the agent.
        unsafe {
            let job = owned(CreateJobObjectW(null(), null()))?;
            let mut limit = JOBOBJECT_EXTENDED_LIMIT_INFORMATION::default();
            limit.BasicLimitInformation.LimitFlags = JOB_OBJECT_LIMIT_KILL_ON_JOB_CLOSE;
            check(SetInformationJobObject(
                job.as_raw_handle(),
                JobObjectExtendedLimitInformation,
                (&raw const limit).cast(),
                size_of_val(&limit) as u32,
            ))?;
            for h in pipes {
                check(SetHandleInformation(
                    h,
                    HANDLE_FLAG_INHERIT,
                    HANDLE_FLAG_INHERIT,
                ))?;
            }
            let jobs = [job.as_raw_handle()];
            let mut attrs = Attributes::new()?;
            attrs.set(PROC_THREAD_ATTRIBUTE_HANDLE_LIST, &pipes)?;
            attrs.set(PROC_THREAD_ATTRIBUTE_JOB_LIST, &jobs)?;
            let mut startup = STARTUPINFOEXW::default();
            startup.StartupInfo.cb = size_of_val(&startup) as u32;
            startup.StartupInfo.dwFlags = STARTF_USESTDHANDLES;
            startup.StartupInfo.hStdInput = pipes[0];
            startup.StartupInfo.hStdOutput = pipes[1];
            startup.StartupInfo.hStdError = pipes[2];
            startup.lpAttributeList = attrs.0.as_mut_ptr().cast();
            let mut pi = PROCESS_INFORMATION::default();
            // Assignment is atomic with creation. Never fall back to an unowned child.
            check(CreateProcessW(
                path.as_ptr(),
                line.as_mut_ptr(),
                null(),
                null(),
                1,
                EXTENDED_STARTUPINFO_PRESENT | CREATE_NO_WINDOW,
                null(),
                dir.as_ptr(),
                &startup.StartupInfo,
                &mut pi,
            ))
            .context("无法在代理的 Job 中启动执行器")?;
            let process = owned(pi.hProcess)?;
            drop(owned(pi.hThread)?);
            Ok(Self {
                job,
                process,
                input: Some(input),
                output: Some(output),
            })
        }
    }
    // A descendant may inherit a stdio handle. Wait on the process itself,
    // without retaining the kill-on-close Job or relying on pipe EOF.
    pub fn on_exit(&self, notify: impl FnOnce() + Send + 'static) -> io::Result<()> {
        let handle = self.process.try_clone()?;
        std::thread::Builder::new()
            .name("codex-exit".into())
            .spawn(move || {
                unsafe {
                    WaitForSingleObject(handle.as_raw_handle(), INFINITE);
                }
                notify();
            })?;
        Ok(())
    }
    pub fn wait(&self, ms: u32) -> io::Result<Option<u32>> {
        unsafe {
            let h = self.process.as_raw_handle();
            match WaitForSingleObject(h, ms) {
                WAIT_TIMEOUT => Ok(None),
                WAIT_OBJECT_0 => {
                    let mut code = 0;
                    check(GetExitCodeProcess(h, &mut code))?;
                    Ok(Some(code))
                }
                _ => Err(io::Error::last_os_error()),
            }
        }
    }
    fn active(&self) -> io::Result<u32> {
        let mut stats = JOBOBJECT_BASIC_ACCOUNTING_INFORMATION::default();
        check(unsafe {
            QueryInformationJobObject(
                self.job.as_raw_handle(),
                JobObjectBasicAccountingInformation,
                (&raw mut stats).cast(),
                size_of_val(&stats) as u32,
                null_mut(),
            )
        })?;
        Ok(stats.ActiveProcesses)
    }
    /// Let a cooperative server see EOF, then reap anything still in its job.
    pub fn shutdown(&mut self, grace_ms: u32) -> Result<()> {
        self.input.take();
        self.wait(grace_ms)?;
        if self.active()? != 0 {
            check(unsafe { TerminateJobObject(self.job.as_raw_handle(), 1) })?;
            let deadline = Instant::now() + Duration::from_secs(2);
            while self.active()? != 0 {
                ensure!(Instant::now() < deadline, "执行器退出超时");
                std::thread::sleep(Duration::from_millis(10));
            }
        }
        Ok(())
    }
    pub fn id(&self) -> u32 {
        unsafe { GetProcessId(self.process.as_raw_handle()) }
    }
}
// On any error that skips shutdown the Job handle is dropped first. On hard
// termination the OS closes that very same handle, including on abort/panic.
