//! Shared Rewire node protocol and Codex execution. No window or service loop.
pub mod activity;
pub mod codex;
pub mod config;
pub mod execution;
pub mod host;
#[cfg(windows)]
#[path = "platform/windows_guide.rs"]
pub mod guide;
#[cfg(feature = "desktop")]
pub mod message_time;
#[cfg(windows)]
#[path = "platform/windows.rs"]
pub mod process;
#[cfg(target_os = "linux")]
#[path = "platform/linux.rs"]
pub mod process;
pub mod wire;
pub mod worker;

pub const DEFAULT_GUIDE: &[u8] = include_bytes!("../../../assets/workspace-agents.md");
