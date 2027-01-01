#![cfg_attr(not(test), windows_subsystem = "windows")]
use rewire_core::{activity, config, execution, guide, message_time, process, wire};
mod account;
mod agent;
mod desktop;
mod host_label;
mod instance;
#[cfg(test)]
mod lifecycle_tests;
mod replies;
mod transcript;
mod usage;

fn boot() -> anyhow::Result<()> {
    let args: Vec<_> = std::env::args().skip(1).collect();
    anyhow::ensure!(
        args.iter()
            .all(|a| matches!(a.as_str(), "--tray" | "--exit")),
        "可用参数为 --tray 和 --exit"
    );
    let tray = args.iter().any(|a| a == "--tray");
    let exit = args.iter().any(|a| a == "--exit");
    let Some(owner) = instance::Instance::enter(exit, tray)? else {
        return Ok(());
    };
    let machine = config::machine_id()?;
    let cfg = config::Config::load(&machine)?;
    std::env::set_current_dir(&cfg.workspace)?;
    let no_proxy = std::env::var("NO_PROXY").unwrap_or_default();
    let host = config::ENDPOINT.split_once(':').unwrap().0;
    // Set only the agent's own environment, before any worker threads exist.
    unsafe { std::env::set_var("NO_PROXY", format!("{host},{no_proxy}")) };
    desktop::run(cfg, machine, owner, tray)
}
fn main() {
    if let Err(e) = boot() {
        use windows_sys::Win32::UI::WindowsAndMessaging::*;
        let msg = format!("{e:#}");
        if let Ok(dir) = config::base() {
            let _ = std::fs::write(dir.join("startup-error.txt"), &msg);
        }
        if !std::env::args().any(|a| a == "--tray" || a == "--exit") {
            unsafe {
                MessageBoxW(
                    std::ptr::null_mut(),
                    process::wide(&msg).as_ptr(),
                    process::wide("Rewire Agent").as_ptr(),
                    MB_ICONERROR,
                );
            }
        }
        std::process::exit(1);
    }
}
