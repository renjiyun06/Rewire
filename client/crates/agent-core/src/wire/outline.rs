//! Virtual folders are metadata on the owning host. No folder name or ID is
//! ever used as a session key, conversation binding, or filesystem path.
use super::*;
use std::collections::HashMap;

#[derive(Deserialize, Debug, Clone, PartialEq, Eq)]
pub struct Folder {
    pub id: String,
    pub name: String,
    pub parent: String,
    #[serde(default)]
    pub project: bool,
}

#[derive(Deserialize, Debug, Clone, PartialEq, Eq)]
pub struct Outline {
    pub binding: String,
    pub folders: Vec<Folder>,
    pub members: HashMap<String, String>,
    #[serde(default, rename = "projectGroups")]
    pub project_groups: bool,
    #[serde(default)]
    pub orders: HashMap<String, Vec<String>>,
}

impl Outline {
    pub fn folder(&self, id: &str) -> Option<&Folder> {
        self.folders.iter().find(|f| f.id == id)
    }
    pub fn parent(&self, id: &str) -> &str {
        self.folder(id)
            .map(|f| f.parent.as_str())
            .or_else(|| self.members.get(id).map(String::as_str))
            .unwrap_or_default()
    }
    pub fn ancestors(&self, id: &str) -> Vec<&Folder> {
        // Bound the walk even if a malformed directory contains a cycle.
        std::iter::successors(self.folder(id), |f| self.folder(&f.parent))
            .take(self.folders.len())
            .collect()
    }
    pub fn allows(&self, item: &str, parent: &str) -> bool {
        parent.is_empty()
            || (self.folder(parent).is_some()
                && !self.ancestors(parent).iter().any(|f| f.id == item))
    }
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct FolderTarget {
    pub id: String,
    pub binding: String,
}

impl CreateTarget {
    fn same_registration(&self, group: &Group) -> bool {
        group
            .create_target()
            .is_some_and(|t| t.owner == self.owner && t.remote_binding == self.remote_binding)
    }
    pub fn matches(&self, group: &Group) -> bool {
        self.same_registration(group)
            && self.folder.as_ref().is_none_or(|f| {
                group
                    .outline
                    .as_ref()
                    .is_some_and(|o| o.binding == f.binding && o.folder(&f.id).is_some())
            })
    }

    // Placing the new session rotates the outline binding. Check the new
    // membership in the response instead of expecting the old snapshot.
    pub(super) fn confirmed(&self, group: &Group, id: &str) -> bool {
        self.same_registration(group)
            && self.folder.as_ref().is_none_or(|f| {
                group.outline.as_ref().is_some_and(|o| {
                    !o.binding.is_empty()
                        && o.binding != f.binding
                        && o.folder(&f.id).is_some()
                        && o.members.get(id) == Some(&f.id)
                })
            })
    }
}

#[derive(Serialize, Debug, Clone, Copy, PartialEq, Eq)]
#[serde(rename_all = "lowercase")]
pub enum Edge {
    Before,
    After,
    Inside,
}

#[derive(Serialize, Debug, Clone, PartialEq, Eq)]
#[serde(tag = "op", rename_all = "kebab-case")]
pub enum Change {
    CreateGroup {
        parent: String,
        name: String,
    },
    RenameGroup {
        folder: String,
        name: String,
    },
    DissolveGroup {
        folder: String,
    },
    MoveGroup {
        folder: String,
        parent: String,
    },
    GroupSession {
        session: String,
        folder: String,
    },
    OrderRow {
        item: String,
        parent: String,
        anchor: String,
        edge: Edge,
    },
}

#[derive(Serialize, Debug, Clone, PartialEq, Eq)]
pub struct LayoutRequest {
    pub owner: String,
    pub binding: String,
    #[serde(flatten)]
    pub change: Change,
}

impl LayoutRequest {
    pub fn check(&self, groups: &[Group]) -> Result<()> {
        let (host, main) = locate(groups, &self.owner).context("目标主机已变化，请重新选择")?;
        let tree = host.outline.as_ref().context("服务端尚未启用会话分组")?;
        ensure!(
            main.main && !self.binding.is_empty() && tree.binding == self.binding,
            "分组或顺序已变化，请重新选择"
        );
        let session = |id: &str| host.sessions.iter().any(|s| s.id == id);
        let folder = |id: &str| tree.folder(id).is_some_and(|f| !f.project);
        let ok = match &self.change {
            Change::CreateGroup { parent, .. } => {
                parent.is_empty() || tree.folder(parent).is_some()
            }
            Change::RenameGroup { folder: id, .. } | Change::DissolveGroup { folder: id } => {
                folder(id)
            }
            Change::MoveGroup { folder: id, parent } => folder(id) && tree.allows(id, parent),
            Change::GroupSession {
                session: id,
                folder,
            } => session(id) && tree.allows(id, folder),
            Change::OrderRow {
                item,
                parent,
                anchor,
                edge,
            } => {
                (folder(item) || session(item))
                    && tree.allows(item, parent)
                    && item != anchor
                    && if *edge == Edge::Inside {
                        anchor.is_empty()
                    } else {
                        (folder(anchor) || session(anchor)) && tree.parent(anchor) == parent
                    }
            }
        };
        ensure!(ok, "会话或分组已变化，请重新选择");
        Ok(())
    }
}

impl Wire {
    pub fn organize(&self, request: &LayoutRequest) -> Result<()> {
        let data = serde_json::to_value(request)?;
        let op = data["op"].as_str().context("缺少分组操作")?.to_owned();
        let receipt = self.op(&op, data)?;
        let valid = match &request.change {
            Change::OrderRow { item, .. } => receipt["item"] == *item,
            Change::CreateGroup { .. } => receipt["folder"].as_str().is_some_and(|s| !s.is_empty()),
            Change::RenameGroup { folder, .. }
            | Change::DissolveGroup { folder }
            | Change::GroupSession { folder, .. }
            | Change::MoveGroup { folder, .. } => receipt["folder"] == *folder,
        };
        ensure!(
            valid
                && receipt["owner"] == request.owner
                && receipt["outline"]["binding"]
                    .as_str()
                    .is_some_and(|b| !b.is_empty() && b != request.binding),
            "未确认分组操作，请核对列表"
        );
        Ok(())
    }
}
