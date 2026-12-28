//! Name lookup and creation are scoped to the computer whose plus button was pressed.
use super::*;
use std::collections::HashSet;

fn destination<'a>(s: &'a Desktop, target: &CreateTarget) -> Option<&'a Group> {
    s.groups.iter().find(|g| target.matches(g))
}

pub(in crate::desktop) fn new_session(s: &mut Desktop, tx: &mut Tx, target: CreateTarget) {
    if s.working || s.appearance.is_some() {
        return;
    }
    let Some(group) = destination(s, &target) else {
        s.error = "目标主机连接已变化，请重新选择。".into();
        return;
    };
    let mut taken = HashSet::new();
    for entry in group.directory() {
        taken.insert(entry.name.as_str());
        if let Some(k) = &entry.key {
            taken.insert(k.as_str());
        }
    }
    let suggestion = (2..)
        .map(|n| format!("会话 {n:02}"))
        .find(|name| !taken.contains(name.as_str()))
        .unwrap();
    let mut device = if group.local {
        format!("本机 · {}", group.agent)
    } else {
        format!("远程 · {}", agent_title(&s.groups, group))
    };
    if let Some(folder) = &target.folder
        && let Some(tree) = &group.outline
    {
        for node in tree.ancestors(&folder.id).into_iter().rev() {
            device.push_str(" / ");
            device.push_str(&node.name);
        }
    }
    let editor = Editor {
        mode: Mode::New { target },
        device,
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

pub(super) fn intent<'a>(s: &'a Desktop, target: &'a CreateTarget, title: &str) -> Intent<'a> {
    let Some(group) = destination(s, target) else {
        if target.folder.is_some() {
            return Intent::Problem("分组或主机连接已变化，请关闭后重新选择。");
        }
        return Intent::Problem("目标主机已离线或连接已变化，请关闭后重新打开。");
    };
    if matches!(
        s.state,
        State::Offline | State::Connecting | State::Reconnecting | State::Stopping
    ) {
        return Intent::Problem("正在等待本机重新连接，已保留输入。");
    }
    if s.selected.is_empty() && !s.draft.text.is_empty() {
        return Intent::Problem("请等待当前会话加载完成。");
    }
    if let Some(error) = title_problem(title) {
        return Intent::Problem(error);
    }
    let mut matches = group.directory().filter(|t| {
        t.name == title || t.key.as_deref() == Some(title) || (t.main && title == "main")
    });
    match (matches.next(), matches.next()) {
        (None, _) => Intent::Create(target),
        (Some(t), None) => Intent::Open(t),
        _ => Intent::Problem("这台主机有多个匹配的会话，请从侧栏选择或换个名称。"),
    }
}
