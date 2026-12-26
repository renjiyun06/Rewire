//! The owner is a separate copy of the test binary. Kill only that copy.
//! Fixtures ignore stdin, so EOF alone cannot make the cleanup test pass.
use crate::process::Child;
use anyhow::{Result, ensure};
use std::{
    env,
    io::{BufRead, BufReader, Write},
    os::windows::io::{AsRawHandle, FromRawHandle, OwnedHandle},
    process::{Command, Stdio},
    thread,
    time::Duration,
};
use windows_sys::Win32::{Foundation::*, System::Threading::*};

const LEAF: &str = "lifecycle_tests::leaf";
fn fixture(name: &str) -> Result<Child> {
    Child::launch(
        &env::current_exe()?,
        &["--ignored", "--exact", name, "--nocapture"],
        &env::current_dir()?,
    )
}
fn publish(ids: &[u32]) {
    println!("RWIDS {}", serde_json::to_string(ids).unwrap());
    std::io::stdout().flush().unwrap();
}
fn read_ids(r: impl std::io::Read) -> Result<Vec<u32>> {
    for l in BufReader::new(r).lines() {
        if let Some((_, raw)) = l?.split_once("RWIDS ") {
            return Ok(serde_json::from_str(raw)?);
        }
    }
    anyhow::bail!("fixture exited without process IDs")
}
fn observe(id: u32) -> Result<OwnedHandle> {
    let h = unsafe { OpenProcess(PROCESS_SYNCHRONIZE, 0, id) };
    ensure!(!h.is_null(), "process {id} not alive");
    Ok(unsafe { OwnedHandle::from_raw_handle(h) })
}
fn state(h: &OwnedHandle, ms: u32) -> u32 {
    unsafe { WaitForSingleObject(h.as_raw_handle(), ms) }
}

#[test]
#[ignore = "subprocess fixture"]
fn leaf() {
    thread::sleep(Duration::from_secs(45));
}
#[test]
#[ignore = "subprocess fixture"]
fn branch() -> Result<()> {
    use std::os::windows::process::CommandExt;
    let mut grandchild = Command::new(env::current_exe()?)
        .args(["--ignored", "--exact", LEAF])
        .creation_flags(CREATE_NO_WINDOW)
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()?;
    publish(&[grandchild.id()]);
    grandchild.wait()?;
    Ok(())
}
fn tree() -> Result<(Child, u32)> {
    let mut branch = fixture("lifecycle_tests::branch")?;
    let grandchild = read_ids(branch.output.take().unwrap())?[0];
    Ok((branch, grandchild))
}
#[test]
#[ignore = "subprocess fixture"]
fn owner() -> Result<()> {
    let (branch, grandchild) = tree()?;
    let extra = fixture(LEAF)?;
    let (exe, cwd) = crate::config::test_executable()?;
    let codex = Child::launch(&exe, &["app-server", "--listen", "stdio://"], &cwd)?;
    ensure!(
        codex.wait(850)?.is_none(),
        "real Codex terminated before test"
    );
    publish(&[branch.id(), grandchild, extra.id(), codex.id()]);
    thread::sleep(Duration::from_secs(35));
    Ok(())
}

#[test]
fn timeout_reaps_descendants_not_siblings() -> Result<()> {
    let (mut branch, grandchild) = tree()?;
    let mut independent = fixture(LEAF)?;
    let leaf = observe(grandchild)?;
    branch.shutdown(100)?;
    assert_eq!(state(&leaf, 2000), WAIT_OBJECT_0);
    assert_eq!(independent.wait(0)?, None);
    independent.shutdown(0)?;
    Ok(())
}
#[test]
#[ignore = "requires installed Codex"]
fn kill_owner_with_live_codex() -> Result<()> {
    let mut unrelated = fixture(LEAF)?;
    let mut owner = Command::new(env::current_exe()?)
        .args([
            "--ignored",
            "--exact",
            "lifecycle_tests::owner",
            "--nocapture",
        ])
        .stdin(Stdio::null())
        .stdout(Stdio::piped())
        .spawn()?;
    let ids = read_ids(owner.stdout.take().unwrap())?;
    let handles = ids
        .iter()
        .map(|&id| observe(id))
        .collect::<Result<Vec<_>>>()?;
    ensure!(
        handles.len() == 4 && handles.iter().all(|h| state(h, 0) == WAIT_TIMEOUT),
        "not all alive"
    );
    owner.kill()?;
    owner.wait()?;
    assert!(handles.iter().all(|h| state(h, 3000) == WAIT_OBJECT_0));
    assert_eq!(unrelated.wait(100)?, None);
    eprintln!(
        "terminated owner: branch, grandchild, sibling and real Codex exited {ids:?}. Outside control still alive."
    );
    unrelated.shutdown(0)?;
    Ok(())
}
