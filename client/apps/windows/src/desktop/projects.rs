//! Projects share a host with conversations but don't change selection,
//! open a turn or switch the executor's workspace.
use super::*;
use crate::wire::projects::{Kind, Listing, Project, Query, Reply};
use std::{
    sync::mpsc::{self, Receiver, TryRecvError},
    time::Duration,
};
mod download;
mod edit;
mod external;
mod viewer;
pub(super) use viewer::open as open_file;
#[cfg(test)]
pub(super) use viewer::provide_text;
mod tree;
pub(super) use edit::dialog;
pub(super) use tree::append_files;

#[derive(Default)]
pub(super) struct State {
    editor: Option<Editor>,
    external: Option<external::Job>,
    download: Option<download::Job>,
    pub(super) file: Option<viewer::Viewer>,
    branches: HashMap<Branch, Read>,
}

#[derive(Clone, Debug, Eq, Hash, PartialEq)]
pub(super) struct Branch {
    owner: String,
    binding: String,
    project: String,
    parts: Vec<String>,
}

impl Branch {
    fn key(&self) -> String {
        format!("project-{}-{}", self.project, self.parts.join("/"))
    }
    fn child(&self, part: &str) -> Self {
        let mut next = self.clone();
        next.parts.push(part.to_owned());
        next
    }
    fn inside(&self, ancestor: &Self) -> bool {
        self.owner == ancestor.owner
            && self.project == ancestor.project
            && self.parts.starts_with(&ancestor.parts)
    }
}

impl State {
    pub(super) fn current_project(&self, owner: &str) -> Option<&str> {
        let file = &self.file.as_ref()?.file;
        (file.owner == owner).then_some(file.project.as_str())
    }

    pub(super) fn icons_mut(&mut self) -> Option<&mut session_editor::IconPicker> {
        self.editor.as_mut().map(|e| &mut e.icons)
    }
    pub(super) fn editing(&self) -> bool {
        self.editor.is_some()
    }
    pub(super) fn close_file(&mut self) {
        self.file = None;
        self.external = None;
    }
    pub(super) fn refresh(&mut self, groups: &[Group]) {
        if let Some(job) = &mut self.download {
            job.refresh(groups);
        }
        if self
            .external
            .as_ref()
            .is_some_and(|job| !job.current(groups))
        {
            self.external = None;
        }
        if self.file.as_ref().is_some_and(|f| !f.current(groups)) {
            self.close_file();
        }
        self.branches.retain(|b, _| {
            current(groups, &b.owner, &b.binding)
                .is_some_and(|g| g.projects.iter().any(|p| p.id == b.project))
        });
    }
}

fn current<'a>(groups: &'a [Group], owner: &str, binding: &str) -> Option<&'a Group> {
    groups
        .iter()
        .find(|g| agent_id(g) == owner && g.project_binding.as_deref() == Some(binding))
}
fn unavailable(g: &Group) -> &'static str {
    if g.agent_version.is_some() || g.ready {
        "请将目标主机的代理升级至 v0.30.0 或更高版本。"
    } else {
        "主机离线，上线后可重试。"
    }
}

struct Editor {
    owner: String,
    binding: String,
    host: String,
    anchor: String,
    name: TextEdit,
    path: TextEdit,
    existing: Option<Project>,
    icons: session_editor::IconPicker,
    picker: Read,
}

impl Editor {
    // Editing an icon is a host metadata change and works without a directory connection.
    fn host<'a>(&self, groups: &'a [Group]) -> Option<&'a Group> {
        if self.existing.is_some() {
            groups.iter().find(|g| {
                agent_id(g) == self.owner
                    && g.outline
                        .as_ref()
                        .is_some_and(|o| o.binding == self.binding)
            })
        } else {
            current(groups, &self.owner, &self.binding)
        }
    }
}
#[derive(Default)]
struct Read {
    page: Listing,
    error: Option<String>,
    loading: Option<Pending>,
}
struct Pending {
    query: Query,
    result: Receiver<Result<Reply, String>>,
}

impl Read {
    fn saving(&self) -> bool {
        matches!(
            &self.loading,
            Some(Pending {
                query: Query::Create { .. } | Query::SetIcon { .. },
                ..
            })
        )
    }
    fn receive(&mut self) -> Option<Result<Reply, String>> {
        let pending = self.loading.as_ref()?;
        let result = match pending.result.try_recv() {
            Ok(r) => r,
            Err(TryRecvError::Empty) => return None,
            Err(TryRecvError::Disconnected) => Err("目录读取中断，请重试。".into()),
        };
        if let Ok(Reply::Page(_)) = &result
            && matches!(
                &pending.query,
                Query::Pick { offset: 0, .. } | Query::List { offset: 0, .. }
            )
        {
            self.page = Listing::default();
        }
        self.loading = None;
        Some(result)
    }
    fn apply(&mut self, result: Result<Reply, String>) {
        match result {
            Ok(Reply::Page(mut page)) => {
                self.page.items.append(&mut page.items);
                page.items = std::mem::take(&mut self.page.items);
                self.page = page;
                self.error = None;
            }
            Ok(Reply::Created(_) | Reply::IconChanged(_)) => unreachable!(),
            Err(error) => self.error = Some(error),
        }
    }
}

// Keep slow I/O off the UI and chat threads. Dropping a dialog, branch or
// connection drops its receiver, so a late response cannot reopen the tree.
fn start(s: &Desktop, tx: &mut Tx, owner: &str, binding: &str, query: Query) -> Pending {
    let (sender, result) = mpsc::channel();
    let owner = owner.to_owned();
    let binding = binding.to_owned();
    if !matches!(query, Query::SetIcon { .. })
        && s.projects
            .branches
            .values()
            .filter(|r| r.loading.is_some())
            .count()
            >= 8
    {
        let _ = sender.send(Err("正在读取多个目录，请稍后重试。".into()));
    } else if let Some(wire) = s.ctl.media_client() {
        let q = query.clone();
        let _ = thread::Builder::new()
            .name("project-browser".into())
            .spawn(move || {
                let _ = sender.send(
                    wire.project(&owner, &binding, &q)
                        .map_err(|e| e.to_string()),
                );
            });
    } else {
        let _ = sender.send(Err("本机代理正在连接，请稍后重试。".into()));
    }
    tx.wake_after(Duration::from_millis(30));
    Pending { query, result }
}

pub(super) fn open(s: &mut Desktop, tx: &mut Tx, owner: &str, anchor: &str) {
    s.folders.popup = None;
    let Some((g, _)) = locate(&s.groups, owner) else {
        return;
    };
    let Some(binding) = &g.project_binding else {
        s.archive.issue = Some(unavailable(g).into());
        return;
    };
    s.archive.issue = None;
    s.projects.editor = Some(Editor {
        owner: owner.to_owned(),
        binding: binding.clone(),
        host: agent_title(&s.groups, g),
        anchor: anchor.to_owned(),
        name: TextEdit::new(""),
        path: TextEdit::new(""),
        existing: None,
        icons: session_editor::IconPicker::new("code", false, None),
        picker: Read::default(),
    });
    tx.focus("project-name", false);
    request(
        s,
        tx,
        Query::Pick {
            path: String::new(),
            offset: 0,
        },
    )
}

pub(super) fn change_icon(s: &mut Desktop, tx: &mut Tx, owner: &str, id: &str, anchor: &str) {
    s.folders.popup = None;
    let Some((g, _)) = locate(&s.groups, owner) else {
        return;
    };
    let Some(outline) = &g.outline else { return };
    let Some(item) = g.projects.iter().find(|p| p.id == id) else {
        return;
    };
    s.archive.issue = None;
    s.projects.editor = Some(Editor {
        owner: owner.into(),
        binding: outline.binding.clone(),
        host: agent_title(&s.groups, g),
        anchor: anchor.into(),
        name: TextEdit::new(&item.name),
        path: TextEdit::new(""),
        existing: Some(item.clone()),
        icons: session_editor::IconPicker::new(&item.icon, true, s.session_images.get(&item.icon)),
        picker: Read::default(),
    });
    tx.focus("project-toggle-icons", false);
}

fn request(s: &mut Desktop, tx: &mut Tx, q: Query) {
    let Some(e) = &s.projects.editor else { return };
    if e.picker.loading.is_some() || e.host(&s.groups).is_none() {
        return;
    }
    let pending = start(s, tx, &e.owner, &e.binding, q);
    let e = s.projects.editor.as_mut().unwrap();
    e.picker.error = None;
    e.picker.loading = Some(pending);
}

fn expand(s: &mut Desktop, tx: &mut Tx, branch: &Branch, offset: usize) {
    let Some(g) = current(&s.groups, &branch.owner, &branch.binding) else {
        if let Some((g, _)) = locate(&s.groups, &branch.owner) {
            s.archive.issue = Some(unavailable(g).into())
        }
        return;
    };
    if !g.projects.iter().any(|p| p.id == branch.project) {
        return;
    }
    if offset == 0 {
        s.projects.branches.retain(|b, _| !b.inside(branch))
    }
    let query = Query::List {
        project: branch.project.clone(),
        parts: branch.parts.clone(),
        offset,
    };
    let pending = start(s, tx, &branch.owner, &branch.binding, query);
    let read = s.projects.branches.entry(branch.clone()).or_default();
    read.loading = Some(pending);
    read.error = None;
}

pub(super) fn status(s: &Desktop) -> Option<El> {
    match (external::status(s), download::status(s)) {
        (Some(a), Some(b)) => Some(col().w_full().child(a).child(b)),
        (a, b) => a.or(b),
    }
}

pub(super) fn poll(s: &mut Desktop, tx: &mut Tx) -> bool {
    let mut changed = viewer::poll(s, tx);
    changed |= external::poll(s, tx);
    changed |= download::poll(s, tx);
    let mut pending = false;
    for r in s.projects.branches.values_mut() {
        if let Some(result) = r.receive() {
            r.apply(result);
            changed = true;
        }
        pending |= r.loading.is_some();
    }
    if let Some(e) = &mut s.projects.editor {
        if let Some(result) = e.picker.receive() {
            changed = true;
            if e.host(&s.groups).is_none() {
                return true;
            }
            match result {
                Ok(Reply::IconChanged(item)) => {
                    if let Some(old) = s
                        .groups
                        .iter_mut()
                        .find(|g| agent_id(g) == e.owner)
                        .and_then(|g| g.projects.iter_mut().find(|p| p.id == item.id))
                        && old.icon_version < item.icon_version
                    {
                        *old = item;
                    }
                    s.projects.editor = None;
                    session_editor::refresh_images(s);
                    s.ctl.request(Action::Refresh);
                }
                Ok(Reply::Created(item)) => {
                    let b = Branch {
                        owner: e.owner.clone(),
                        binding: e.binding.clone(),
                        project: item.id.clone(),
                        parts: vec![],
                    };
                    let g = s
                        .groups
                        .iter_mut()
                        .find(|g| agent_id(g) == b.owner)
                        .unwrap();
                    if let Some(o) = &mut g.outline
                        && o.project_groups
                        && o.folder(&item.id).is_none()
                    {
                        o.folders.push(crate::wire::Folder {
                            id: item.id.clone(),
                            name: item.name.clone(),
                            parent: String::new(),
                            project: true,
                        });
                    }
                    if !g.projects.iter().any(|p| p.id == item.id) {
                        g.projects.push(item)
                    }
                    s.projects.editor = None;
                    session_editor::refresh_images(s);
                    s.ctl.request(Action::Refresh);
                    expand(s, tx, &b, 0);
                    tx.scroll_into_view(b.key());
                }
                other => {
                    if let Ok(Reply::Page(page)) = &other {
                        e.path = TextEdit::new(&page.path)
                    }
                    e.picker.apply(other);
                }
            }
        } else {
            pending |= e.picker.loading.is_some();
        }
    }
    if pending {
        tx.wake_after(Duration::from_millis(30))
    }
    changed
}

#[cfg(test)]
pub(super) fn complete_fixture(s: &mut Desktop, tx: &mut Tx, reply: Reply) -> Query {
    let pending = if let Some(e) = s.projects.editor.as_mut() {
        e.picker.loading.as_mut().unwrap()
    } else {
        s.projects
            .branches
            .values_mut()
            .find_map(|r| r.loading.as_mut())
            .unwrap()
    };
    let (sender, result) = mpsc::channel();
    sender.send(Ok(reply)).unwrap();
    pending.result = result;
    let q = pending.query.clone();
    assert!(poll(s, tx));
    q
}

#[cfg(all(test, feature = "ui-preview"))]
pub(super) fn preview(s: &mut Desktop, name: &str) {
    let g = &mut s.groups[1];
    let owner = agent_id(g).to_owned();
    let binding = "project-demo".to_string();
    let directory = "/home/demo/work/portal";
    g.project_binding = Some(binding.clone());
    g.outline = Some(
        serde_json::from_value(serde_json::json!({"binding":"v1","folders":[],"members":{}}))
            .unwrap(),
    );
    let listing = |items: &[(&str, Kind)]| Read {
        page: Listing {
            path: directory.into(),
            parent: "/home/demo/work".into(),
            separator: "/".into(),
            items: items.iter().map(|(n, k)| (n.to_string(), *k)).collect(),
            ..Default::default()
        },
        ..Default::default()
    };
    if matches!(name, "host-project-picker" | "host-project-icons") {
        s.projects.editor = Some(Editor {
            owner,
            binding,
            host: g.agent.clone(),
            anchor: "host-more-m1".into(),
            name: TextEdit::new("工作台"),
            path: TextEdit::new(directory),
            existing: None,
            icons: session_editor::IconPicker::new("code", name == "host-project-icons", None),
            picker: listing(&[
                ("docs", Kind::Dir),
                ("src", Kind::Dir),
                ("tests", Kind::Dir),
            ]),
        });
    } else {
        g.outline = Some(
            serde_json::from_value(serde_json::json!({
                "binding":"v1","projectGroups":true,"folders":[
                    {"id":"sample","parent":"","name":"工作台","project":true},
                    {"id":"design","parent":"sample","name":"研发记录"}],
                "members":{(g.sessions[1].id.clone()):"design"}
            }))
            .unwrap(),
        );
        let root = Branch {
            owner,
            binding,
            parts: vec![],
            project: "sample".into(),
        };
        g.projects.push(Project {
            id: "sample".into(),
            name: "工作台".into(),
            icon: "code".into(),
            icon_version: 0,
            path: directory.into(),
        });
        if name == "host-project-code" || name == "host-project-markdown" {
            s.projects.file = Some(viewer::reference(&root, name == "host-project-code"));
        }
        s.projects.branches.insert(
            root.child("src"),
            listing(&[
                ("components", Kind::Dir),
                ("index.ts", Kind::File),
                ("logo.svg", Kind::File),
                ("theme.css", Kind::File),
            ]),
        );
        s.projects.branches.insert(
            root,
            listing(&[
                ("docs", Kind::Dir),
                ("src", Kind::Dir),
                ("tests", Kind::Dir),
                ("README.md", Kind::File),
            ]),
        );
    }
}
