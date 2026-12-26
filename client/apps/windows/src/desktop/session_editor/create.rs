//! Local-only creation. Keep the sidebar, active conversation and its unsent draft in place.
use super::*;
use std::collections::HashSet;

pub(in crate::desktop) fn new_session(s: &mut Desktop, tx: &mut Tx) {
    if s.working || s.appearance.is_some() {
        return;
    }
    let Some(local) = s.groups.iter().find(|g| g.local && !agent_id(g).is_empty()) else {
        return;
    };
    let owner = agent_id(local).to_owned();
    let mut taken = HashSet::new();
    for entry in &local.sessions {
        taken.insert(entry.name.as_str());
        if let Some(k) = &entry.key {
            taken.insert(k.as_str());
        }
    }
    let suggestion = (2..)
        .map(|n| format!("会话 {n:02}"))
        .find(|name| !taken.contains(name.as_str()))
        .unwrap();
    let editor = Editor {
        mode: Mode::New { owner },
        device: format!("本机 · {}", local.agent),
        expanded: false,
        name: TextEdit::new(&suggestion),
        icon: "chat".into(),
        category: 0,
        upload: None,
        loading: None,
        feedback: None,
        token: uuid::Uuid::new_v4(),
    };
    show(s, tx, editor);
}

pub(super) fn intent<'a>(s: &'a Desktop, owner: &'a str, title: &str) -> Intent<'a> {
    let Some(group) = s.groups.iter().find(|g| g.local && agent_id(g) == owner) else {
        return Intent::Problem("本机连接已变化，请关闭后重新打开。");
    };
    if matches!(
        s.state,
        State::Offline | State::Connecting | State::Stopping
    ) {
        return Intent::Problem("正在等待本机重新连接，已保留输入。");
    }
    if s.selected.is_empty() && !s.draft.text.is_empty() {
        return Intent::Problem("请等待当前会话加载完成。");
    }
    if let Some(error) = title_problem(title) {
        return Intent::Problem(error);
    }
    let mut matches = group.sessions.iter().filter(|t| {
        t.name == title || t.key.as_deref() == Some(title) || (t.main && title == "main")
    });
    match (matches.next(), matches.next()) {
        (None, _) => Intent::Create(owner),
        (Some(t), None) => Intent::Open(t),
        _ => Intent::Problem("本机有多个匹配的会话，请从侧栏选择或换个名称。"),
    }
}
