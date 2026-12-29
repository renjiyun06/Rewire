use super::*;
use crate::guide::{Change, Edit, Source};
use rune::{Env, Runtime};
use std::fs;

fn press(rt: &mut Runtime<Desktop>, key: &str) {
    let [x, y, w, h] = rt
        .elements()
        .iter()
        .find(|e| e.key.as_deref() == Some(key))
        .unwrap_or_else(|| panic!("missing {key}"))
        .rect;
    let (x, y) = (x + w / 2., y + h / 2.);
    rt.pointer_move(x, y);
    rt.pointer_down(x, y);
    rt.pointer_up(x, y);
    for _ in 0..100 {
        rt.frame(1. / 60.);
        if !rt.animating() {
            break;
        }
    }
}

#[test]
fn dirty_settings_guard_all_departures_and_discard_keeps_message() {
    for key in ["item-b", "folder-new-session", "back", "exit"] {
        let (mut state, rx) = fixture();
        state.receive(update(Some("a"), true));
        state.draft = TextEdit::new("还在写");
        state.enter_settings();
        state.name = TextEdit::new("未保存");
        let mut rt = Runtime::new(state, view, (740., 535.), Env::new(true, 1.25));
        rt.frame(0.);
        press(&mut rt, "settings");
        assert!(rt.state.dirty());
        if key == "folder-new-session" {
            press(&mut rt, "host-more-a");
        }
        press(&mut rt, key);
        assert!(rt.state.departure.is_some(), "{key}");
        assert!(!rt.state.ctl.closing());
        assert!(rx.try_recv().is_err());
        press(&mut rt, "stay");
        assert!(rt.state.settings && rt.state.dirty() && rt.state.departure.is_none());
        assert_eq!(rt.state.close_request(), rune::CloseResponse::Defer);
        assert_eq!(rt.state.departure, Some(Destination::Tray));
        rt.state.departure = None;
        press(&mut rt, "back");
        press(&mut rt, "discard");
        assert_eq!(rt.state.draft.text, "还在写");
        assert!(!rt.state.settings);
        assert_eq!(rt.state.name.text, rt.state.cfg.name);
        assert!(rx.try_recv().is_err());
    }
}

#[test]
fn save_and_leave_waits_for_success_and_does_not_hide_invalid_input() {
    let (mut state, rx) = fixture();
    state.receive(update(Some("a"), true));
    state.enter_settings();
    state.name = TextEdit::new("invalid name");
    let mut rt = Runtime::new(state, view, (940., 680.), Env::new(true, 1.));
    rt.frame(0.);
    press(&mut rt, "item-b");
    press(&mut rt, "save-leave");
    assert!(rx.try_recv().is_err());
    assert!(rt.state.settings && rt.state.dirty() && rt.state.departure.is_none());
    rt.state.name = TextEdit::new("Valid");
    press(&mut rt, "item-b");
    press(&mut rt, "save-leave");
    let Action::Save(cfg, None) = rx.try_recv().unwrap() else {
        panic!("not a save")
    };
    assert!(rt.state.working && rt.state.settings);
    assert_eq!(rt.state.selected, "a");
    assert_eq!(cfg.name, "Valid");
    assert!(rx.try_recv().is_err());
    rt.state.receive(Event::Saved(cfg, None));
    rt.state.finish_departure(&mut Tx::default());
    assert!(!rt.state.settings && !rt.state.dirty());
    assert!(matches!(rx.try_recv(),Ok(Action::Open(id)) if id=="b"));
}

#[test]
fn review_queues_both_changes_until_one_save_and_refuses_stale_guide() -> Result<()> {
    let (mut state, rx) = fixture();
    let root = std::env::temp_dir().join(format!("Rewire-Settings-{}", uuid::Uuid::new_v4()));
    let ws = root.join("workspace");
    fs::create_dir_all(&ws)?;
    state.cfg.workspace = ws.clone();
    let file = ws.join("AGENTS.md");
    fs::write(&file, "原版")?;
    let mut stored = state.cfg.clone();
    state.receive(update(Some("a"), true));
    state.enter_settings();
    let mut rt = Runtime::new(state, view, (740., 535.), Env::new(true, 1.));
    rt.frame(0.);
    press(&mut rt, "guide-reset");
    press(&mut rt, "guide-cancel");
    assert!(!rt.state.dirty());
    press(&mut rt, "guide-reset");
    press(&mut rt, "guide-stage");
    assert!(rt.state.dirty());
    press(&mut rt, "back");
    press(&mut rt, "stay");
    assert_eq!(fs::read_to_string(&file)?, "原版");
    assert!(rx.try_recv().is_err());
    rt.state.name = TextEdit::new("New-01");
    fs::write(&file, "外部改动")?;
    press(&mut rt, "save");
    let Action::Save(next, Some(change)) = rx.try_recv().unwrap() else {
        panic!("missing both changes")
    };
    let err = stored.apply(next, Some(&change)).unwrap_err();
    assert!(!root.join("settings.json").exists());
    assert_eq!(fs::read_to_string(&file)?, "外部改动");
    rt.update(|s, _| s.receive(Event::Saved(stored.clone(), Some(err.to_string()))));
    assert!(rt.state.dirty() && rt.state.settings);
    rt.frame(0.);
    press(&mut rt, "guide-undo");
    let suggestion = |after: &str| {
        Change::prepare(
            &ws,
            Source::Chat(Edit {
                before: "外部改动".into(),
                after: after.into(),
            }),
        )
    };
    assert!(rt.state.guide.staged.is_none());
    let proposed = suggestion("已选")?;
    rt.update(|s, _| s.receive(Event::Guide(proposed)));
    rt.frame(0.);
    press(&mut rt, "guide-review");
    let newer = suggestion("另一项")?;
    rt.update(|s, _| s.receive(Event::Guide(newer)));
    press(&mut rt, "guide-stage");
    assert_eq!(fs::read_to_string(&file)?, "外部改动");
    press(&mut rt, "save");
    let Action::Save(next, Some(change)) = rx.try_recv().unwrap() else {
        panic!("not saved")
    };
    stored.apply(next, Some(&change))?;
    rt.state.receive(Event::Saved(stored.clone(), None));
    assert_eq!(stored.name, "New-01");
    assert_eq!(fs::read_to_string(&file)?, "已选");
    assert_eq!(fs::read_dir(&root)?.count(), 2);
    assert!(!rt.state.dirty());
    assert!(rx.try_recv().is_err());
    fs::remove_file(file)?;
    fs::remove_file(root.join("settings.json"))?;
    fs::remove_dir(ws)?;
    fs::remove_dir(root)?;
    Ok(())
}

#[test]
fn node_mcp_add_edit_import_remove_and_save() -> Result<()> {
    let (mut state, rx) = fixture();
    state.receive(update(Some("a"), true));
    state.enter_settings();
    let mut rt = Runtime::new(state, view, (940., 680.), Env::new(true, 1.25));
    rt.frame(0.);
    let elements = rt.elements();
    let section: Vec<_> = elements
        .iter()
        .filter(|e| e.path.contains("/mcp-section/"))
        .filter_map(|e| e.text.as_deref())
        .collect();
    assert_eq!(section, ["MCP 服务", "本机所有会话共用", "添加服务"]);
    press(&mut rt, "mcp-add");
    press(&mut rt, "mcp-name");
    rt.paste("docs");
    press(&mut rt, "mcp-url");
    rt.paste("https://example.org/mcp");
    press(&mut rt, "mcp-stage");
    assert!(rt.state.dirty());
    assert!(rt.state.cfg.mcp.is_empty() && rx.try_recv().is_err());
    press(&mut rt, "mcp-edit-docs");
    press(&mut rt, "mcp-stdio");
    press(&mut rt, "mcp-command");
    rt.paste("node");
    press(&mut rt, "mcp-args");
    rt.paste(r#"["tools.js"]"#);
    press(&mut rt, "mcp-stage");
    assert_eq!(
        rt.state.mcp.draft.iter().next().unwrap().1.args,
        ["tools.js"]
    );
    press(&mut rt, "mcp-add");
    press(&mut rt, "mcp-import");
    press(&mut rt, "mcp-json");
    rt.paste(r#"{"mcpServers":{"other":{"url":"https://example.org/mcp"}}}"#);
    press(&mut rt, "mcp-stage");
    assert_eq!(rt.state.mcp.draft.iter().count(), 2);
    press(&mut rt, "mcp-remove-other");
    press(&mut rt, "save");
    let Action::Save(cfg, None) = rx.try_recv()? else {
        panic!("save expected")
    };
    assert_eq!(
        serde_json::to_value(&cfg.mcp)?,
        serde_json::json!({"docs":{"command":"node","args":["tools.js"]}})
    );
    rt.update(|s, _| s.receive(Event::Saved(cfg.clone(), None)));
    assert!(!rt.state.dirty());
    press(&mut rt, "mcp-remove-docs");
    press(&mut rt, "back");
    press(&mut rt, "discard");
    rt.state.enter_settings();
    assert_eq!(rt.state.mcp.draft, cfg.mcp);
    Ok(())
}
#[test]
fn reserved_service_cannot_be_saved_even_when_leaving() {
    let (mut state, rx) = fixture();
    state.receive(update(Some("a"), true));
    state.enter_settings();
    let mut rt = Runtime::new(state, view, (740., 535.), Env::new(true, 1.));
    rt.frame(0.);
    press(&mut rt, "mcp-add");
    press(&mut rt, "mcp-name");
    rt.paste("Rewire");
    press(&mut rt, "mcp-url");
    rt.paste("http://localhost/mcp");
    press(&mut rt, "item-b");
    press(&mut rt, "save-leave");
    assert!(
        rt.elements()
            .iter()
            .any(|e| e.key.as_deref() == Some("mcp-error"))
    );
    assert!(rt.state.settings && rt.state.cfg.mcp.is_empty());
    assert!(rx.try_recv().is_err());
    press(&mut rt, "mcp-cancel");
    assert!(!rt.state.dirty());
}
