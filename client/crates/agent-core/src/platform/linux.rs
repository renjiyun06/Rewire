//! Linux stdio subprocesses live in their own process group. Never use a shell.
//! Keep the group leader waitable until cleanup to avoid signalling a recycled PID.
use anyhow::{Context, Result, ensure};
use std::{
    io::{self, PipeReader, PipeWriter},
    os::unix::process::CommandExt,
    path::Path,
    process::{self, Command, Stdio},
    thread,
    time::{Duration, Instant},
};

pub struct Child {
    process: Option<process::Child>,
    pub input: Option<PipeWriter>,
    pub output: Option<PipeReader>,
}

fn observe(pid: u32, block: bool) -> io::Result<Option<u32>> {
    let flags = libc::WEXITED | libc::WNOWAIT | if block { 0 } else { libc::WNOHANG };
    loop {
        // SAFETY: siginfo is zeroed for WNOHANG and lives through waitid.
        let mut info: libc::siginfo_t = unsafe { std::mem::zeroed() };
        if unsafe { libc::waitid(libc::P_PID, pid, &mut info, flags) } == 0 {
            if unsafe { info.si_pid() } == 0 {
                return Ok(None);
            }
            let status = unsafe { info.si_status() } as u32;
            return Ok(Some(if info.si_code == libc::CLD_EXITED {
                status
            } else {
                128 + status
            }));
        }
        let error = io::Error::last_os_error();
        if error.kind() != io::ErrorKind::Interrupted {
            return Err(error);
        }
    }
}

impl Child {
    pub fn launch(exe: &Path, args: &[&str], cwd: &Path) -> Result<Self> {
        ensure!(exe.is_absolute() && cwd.is_absolute(), "需要绝对路径");
        let (child_in, input) = io::pipe()?;
        let (output, child_out) = io::pipe()?;
        let child = Command::new(exe)
            .args(args)
            .current_dir(cwd)
            .stdin(child_in)
            .stdout(child_out)
            .stderr(Stdio::null())
            .process_group(0)
            .spawn()
            .context("无法启动 Codex 进程")?;
        Ok(Self {
            process: Some(child),
            input: Some(input),
            output: Some(output),
        })
    }
    // A grandchild retaining a pipe must not prevent disconnect detection.
    pub fn on_exit(&self, notify: impl FnOnce() + Send + 'static) -> io::Result<()> {
        let pid = self.process.as_ref().expect("active child").id();
        thread::Builder::new()
            .name("codex-exit".into())
            .spawn(move || {
                let _ = observe(pid, true);
                notify();
            })?;
        Ok(())
    }
    pub fn wait(&self, ms: u32) -> io::Result<Option<u32>> {
        let child = self
            .process
            .as_ref()
            .ok_or_else(|| io::Error::other("child already reaped"))?;
        let until = Instant::now() + Duration::from_millis(ms.into());
        loop {
            let result = observe(child.id(), false)?;
            if result.is_some() || Instant::now() >= until {
                return Ok(result);
            }
            thread::sleep(Duration::from_millis(10));
        }
    }
    fn reap(&mut self) -> io::Result<()> {
        let Some(mut child) = self.process.take() else {
            return Ok(());
        };
        // This is the private group established by process_group(0). The leader
        // has not yet been reaped, even if its on_exit waiter already returned.
        let pid = child.id() as libc::pid_t;
        if unsafe { libc::kill(-pid, libc::SIGKILL) } != 0 {
            let err = io::Error::last_os_error();
            let _ = child.kill();
            child.wait()?;
            if err.raw_os_error() != Some(libc::ESRCH) {
                return Err(err);
            }
        } else {
            child.wait()?;
        }
        Ok(())
    }
    pub fn shutdown(&mut self, grace_ms: u32) -> Result<()> {
        self.input.take();
        if self.process.is_some() {
            let exited = self.wait(grace_ms);
            self.reap()?;
            exited?;
        }
        Ok(())
    }
}
impl Drop for Child {
    fn drop(&mut self) {
        let _ = self.reap();
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn exec_failure_does_not_start_a_shell() {
        assert!(
            Child::launch(Path::new("/nonexistent/rewire-codex"), &[], Path::new("/")).is_err()
        );
        assert!(Child::launch(Path::new("codex"), &[], Path::new("/")).is_err());
    }
    #[test]
    fn watches_and_reaps_a_private_group() -> Result<()> {
        let mut child = Child::launch(Path::new("/bin/sh"), &["-c", "exit 17"], Path::new("/"))?;
        let (tx, rx) = std::sync::mpsc::channel();
        child.on_exit(move || {
            let _ = tx.send(());
        })?;
        rx.recv_timeout(Duration::from_secs(5))?;
        assert_eq!(child.wait(10)?, Some(17));
        child.shutdown(0)?;
        child.shutdown(0)?;
        let mut child = Child::launch(Path::new("/bin/sh"), &["-c", "sleep 60"], Path::new("/"))?;
        assert_eq!(child.wait(0)?, None);
        child.shutdown(10)?;
        Ok(())
    }
}
