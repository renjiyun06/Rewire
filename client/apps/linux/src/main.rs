//! Non-interactive node. Nothing registers automatically at package installation.
mod profile;

use anyhow::{Context, Result, bail, ensure};
use profile::Profile;
use rewire_core::{
    codex,
    config::VERSION,
    worker::{Event, Notify, Worker},
};
use std::{
    env,
    sync::{
        Arc,
        atomic::{AtomicBool, Ordering},
    },
    thread,
    time::Duration,
};

static STOP: AtomicBool = AtomicBool::new(false);

extern "C" fn stopping(_: libc::c_int) {
    STOP.store(true, Ordering::Release);
}

fn subscribe() -> Result<()> {
    for sig in [libc::SIGTERM, libc::SIGINT] {
        // The handler only writes a lock-free atomic. All cleanup is outside it.
        let old = unsafe { libc::signal(sig, stopping as *const () as libc::sighandler_t) };
        if old == libc::SIG_ERR {
            return Err(std::io::Error::last_os_error().into());
        }
    }
    Ok(())
}

fn main() -> Result<()> {
    let args: Vec<_> = env::args_os().skip(1).collect();
    ensure!(args.len() <= 1, "只接受一个操作，使用 --help 查看");
    let cmd = match args.first() {
        None => "--help",
        Some(s) => s.to_str().context("参数不是有效的 UTF-8")?,
    };
    match cmd {
        "--help" | "-h" => {
            println!(
                "Rewire Agent {VERSION} (Linux)\n  rewire-agent run        以前台进程运行节点，按 Ctrl+C 停止\n  rewire-agent --check    检查本机配置、Codex、Pi 和 OpenCode，未注册节点\n  rewire-agent --version  显示版本"
            );
            return Ok(());
        }
        "--version" | "-V" => {
            println!("Rewire Agent {VERSION}");
            return Ok(());
        }
        "run" | "--check" => (),
        _ => bail!("无效操作，请使用 --help 查看"),
    }
    ensure!(
        unsafe { libc::geteuid() } != 0,
        "请使用独立的普通用户运行，不能使用 root"
    );
    let profile = Profile::load(cmd == "--check")?;
    if cmd == "--check" {
        let missing = profile.cfg.mcp.unavailable();
        ensure!(
            missing.is_empty(),
            "请检查以下 MCP 服务的环境变量，{}",
            missing.join("、")
        );
        let cwd = env::current_dir()?;
        let codex = profile
            .codex()
            .context("找不到 Codex，请检查 PATH 或 REWIRE_CODEX")
            .and_then(|exe| codex::probe(&exe, &cwd, &STOP));
        let pi = rewire_core::pi::catalog(&cwd, &STOP);
        println!("Rewire Agent {VERSION}，未连接 Rewire。");
        println!(
            "MCP 配置通过，内置 Rewire 和 {} 个扩展服务。",
            profile.cfg.mcp.iter().count()
        );
        match &codex {
            Ok(_) => println!("Codex 登录检查通过"),
            Err(e) => println!("Codex 不可用，{e}"),
        }
        match &pi {
            Ok(m) => println!("Pi 已识别 {} 个 OpenRouter 模型", m.len()),
            Err(e) => println!("Pi 不可用，{e}"),
        }
        let oc = rewire_core::opencode::catalog(&cwd, &STOP);
        match &oc {
            Ok(m) => println!("OpenCode 已识别 {} 个模型", m.len()),
            Err(e) => println!("OpenCode 不可用，{e}"),
        }
        ensure!(
            codex.is_ok() || pi.is_ok() || oc.is_ok(),
            "没有可用的执行器"
        );
        return Ok(());
    }
    let _single = profile.prepare()?;
    env::set_current_dir(&profile.cfg.workspace)?;
    // Before any threads are created, keep direct LAN MCP traffic off proxies.
    let host = profile.endpoint.split_once(':').unwrap().0;
    for key in ["NO_PROXY", "no_proxy"] {
        let previous = env::var(key).unwrap_or_default();
        unsafe { env::set_var(key, format!("{host},{previous}")) };
    }
    subscribe()?;
    let worker = Arc::new(Worker::new(profile.cfg.clone()));
    let node = worker.clone();
    let notify: Notify = Arc::new(|event| match event {
        Event::Status(_, label) => eprintln!("{label}"),
        Event::Problem(msg) => eprintln!("{msg}"),
        // No GUI, chat text, command argument or activity stream in the journal.
        Event::Connection(_) | Event::Refresh | Event::Progress(_) => {}
    });
    let handle = thread::Builder::new()
        .name("rewire-node".into())
        .spawn(move || {
            node.run(
                &profile.machine,
                &profile.endpoint,
                &|| profile.codex(),
                &notify,
            );
        })?;
    while !handle.is_finished() && !STOP.load(Ordering::Acquire) {
        thread::sleep(Duration::from_millis(100));
    }
    worker.request_stop();
    handle
        .join()
        .map_err(|_| anyhow::anyhow!("代理工作线程意外终止"))?;
    Ok(())
}
