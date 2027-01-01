//! A project is independent of the active conversation, its executor and pin order.
use super::Wire;
use anyhow::{Result, ensure};
use serde::{Deserialize, Serialize};
use serde_json::json;

// A 512 KiB block fits in one Base64 JSON reply under the gateway's 1 MiB limit.
pub const DOWNLOAD_BLOCK: u64 = 512 * 1024;
pub const MAX_DOWNLOAD: u64 = 1_000_001 * DOWNLOAD_BLOCK;

#[cfg(all(windows, feature = "desktop"))]
pub use crate::projects::local::{DownloadFile, suggested_name};

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Project {
    pub id: String,
    pub name: String,
    pub icon: String,
    #[serde(default, rename = "iconVersion")]
    pub icon_version: u64,
    pub path: String,
}

#[derive(Clone, Debug, Deserialize, PartialEq, Eq, Copy)]
#[serde(rename_all = "lowercase")]
pub enum Kind {
    Dir,
    File,
    Link,
}

#[derive(Clone, Debug, Default, Deserialize)]
pub struct Listing {
    pub path: String,
    pub parent: String,
    pub separator: String,
    pub items: Vec<(String, Kind)>,
    pub next: Option<usize>,
    pub skipped: bool,
}
impl Listing {
    pub fn child(&self, name: &str) -> String {
        if self.path.is_empty() || self.path.ends_with(&self.separator) {
            format!("{}{name}", self.path)
        } else {
            format!("{}{}{name}", self.path, self.separator)
        }
    }
}

#[derive(Clone, Debug, Serialize)]
#[serde(tag = "op")]
pub enum Query {
    #[serde(rename = "project-pick")]
    Pick { path: String, offset: usize },
    #[serde(rename = "project-create")]
    Create {
        path: String,
        name: String,
        icon: String,
    },
    #[serde(rename = "project-icon")]
    SetIcon {
        project: String,
        #[serde(rename = "iconVersion")]
        version: u64,
        icon: String,
    },
    #[serde(rename = "project-list")]
    List {
        project: String,
        parts: Vec<String>,
        offset: usize,
    },
}

#[derive(Debug)]
pub enum Reply {
    Page(Listing),
    Created(Project),
    IconChanged(Project),
}
impl Wire {
    pub fn project(&self, owner: &str, binding: &str, query: &Query) -> Result<Reply> {
        let mut body = serde_json::to_value(query)?;
        let op = body["op"].as_str().unwrap().to_owned();
        body["owner"] = json!(owner);
        body["binding"] = json!(binding);
        let reply = self.op(&op, body)?;
        ensure!(
            reply["owner"] == owner && reply["binding"] == binding,
            "主机连接已变化"
        );
        if let Query::Create { name, icon, .. } = query {
            let item: Project = serde_json::from_value(reply["project"].clone())?;
            ensure!(
                !item.id.is_empty() && item.name == *name && item.icon == *icon,
                "项目回执无效"
            );
            return Ok(Reply::Created(item));
        }
        if let Query::SetIcon {
            project,
            version,
            icon,
        } = query
        {
            let item: Project = serde_json::from_value(reply["project"].clone())?;
            ensure!(
                item.id == *project
                    && item.icon == *icon
                    && Some(item.icon_version) == version.checked_add(1),
                "项目图标回执无效"
            );
            return Ok(Reply::IconChanged(item));
        }
        let page: Listing = serde_json::from_value(reply["page"].clone())?;
        ensure!(
            matches!(page.separator.as_str(), "/" | "\\") && page.items.len() <= 64,
            "目录回执无效"
        );
        Ok(Reply::Page(page))
    }
}

#[cfg(feature = "desktop")]
pub enum Preview {
    Text(String),
    Png(Vec<u8>),
}

#[cfg(feature = "desktop")]
impl Wire {
    pub fn read_project_file(
        &self,
        owner: &str,
        binding: &str,
        project: &str,
        parts: &[String],
    ) -> Result<Preview> {
        use crate::projects::preview::{PNG_LIMIT, TEXT_LIMIT};
        let reply = self.op(
            "project-read",
            json!({
                "owner":owner, "binding":binding, "project":project, "parts":parts
            }),
        )?;
        ensure!(
            reply["owner"] == owner && reply["binding"] == binding,
            "主机连接已变化"
        );
        let page = &reply["page"];
        let encoded = page["data"]
            .as_str()
            .ok_or_else(|| anyhow::anyhow!("文件回执无效"))?;
        ensure!(encoded.len() <= PNG_LIMIT / 3 * 4, "预览超过大小限制");
        let bytes = rune_base64::STANDARD
            .decode(encoded)
            .map_err(|_| anyhow::anyhow!("文件回执无效"))?;
        match page["kind"].as_str() {
            Some("text") if bytes.len() <= TEXT_LIMIT => Ok(Preview::Text(
                String::from_utf8(bytes).map_err(|_| anyhow::anyhow!("文件不是 UTF-8 文本"))?,
            )),
            Some("png") if bytes.starts_with(b"\x89PNG\r\n\x1a\n") => Ok(Preview::Png(bytes)),
            _ => anyhow::bail!("文件回执无效"),
        }
    }
}
