use anyhow::{Result, ensure};
use serde::{Deserialize, Serialize};
use std::path::PathBuf;

#[cfg(windows)]
#[path = "platform/windows_config.rs"]
mod windows;
#[cfg(windows)]
pub use windows::*;

pub const ENDPOINT: &str = "192.168.1.11:47663";
pub const VERSION: &str = env!("CARGO_PKG_VERSION");

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
pub struct Config {
    pub name: String,
    #[serde(
        rename = "mcpServers",
        default,
        skip_serializing_if = "crate::mcp::Servers::is_empty"
    )]
    pub mcp: crate::mcp::Servers,
    // Derived from the local profile, never from settings.json.
    #[serde(skip)]
    pub workspace: PathBuf,
}
pub fn valid_name(value: &str) -> bool {
    (1..=64).contains(&value.chars().count())
        && value
            .chars()
            .all(|c| c.is_alphanumeric() || c == '_' || c == '-')
}
impl Config {
    pub fn validate(&self) -> Result<()> {
        ensure!(
            valid_name(&self.name),
            "代理名限 1–64 个字母、数字、下划线或短横线"
        );
        self.mcp.validate()
    }
}
