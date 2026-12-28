//! A project is independent of the active conversation, its executor and pin order.
use super::Wire;
use anyhow::{Result, ensure};
use serde::{Deserialize, Serialize};
use serde_json::json;

#[derive(Debug, Clone, PartialEq, Deserialize)]
pub struct Project {
    pub id: String,
    pub name: String,
    pub icon: String,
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
        let page: Listing = serde_json::from_value(reply["page"].clone())?;
        ensure!(
            matches!(page.separator.as_str(), "/" | "\\") && page.items.len() <= 64,
            "目录回执无效"
        );
        Ok(Reply::Page(page))
    }
}
