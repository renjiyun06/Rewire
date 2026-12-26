//! The visible queue is a server snapshot, independent of local Codex activity.
use super::*;
use crate::wire::{CallInfo, SessionControl};

pub(super) fn cancel_button(s: &Desktop, call_id: &str, key: &'static str) -> Option<El> {
    let control = s.control.as_ref()?;
    let call = control.cancellable().filter(|call| call.id == call_id)?;
    let binding = s.binding.clone()?;
    let pending = s.cancelling.as_deref() == Some(call_id);
    let caption = if pending {
        "正在取消…"
    } else {
        "取消本次"
    };
    let mut button = button_frame(key, caption, false)
        .size(92., CONTROL_SMALL)
        .gap(SPACE_XS);
    if !pending {
        button = button.child(el().size(9., 9.).radius(2.).fill(c(INK)));
    }
    let button = button.child(label(
        caption,
        TYPE_NOTE,
        WEIGHT_CONTROL,
        if pending { SUB } else { INK },
    ));
    if pending {
        return Some(button.aria_disabled(true));
    }
    if !s.session_ready() || s.usage_open || s.context.is_some() {
        return Some(button.disabled(true));
    }
    let id = s.selected.clone();
    let version = control.version.clone();
    let call_id = call.id.clone();
    Some(
        button
            .focusable(true)
            .cursor(rune::Cursor::Pointer)
            .hover(c(TINT))
            .help("仅取消本次调用，已完成的操作不会撤销")
            .on_press(move |s: &mut Desktop, _: &mut Tx| {
                if !s.session_ready()
                    || s.usage_open
                    || s.context.is_some()
                    || s.selected != id
                    || s.binding.as_ref() != Some(&binding)
                    || !s.control.as_ref().is_some_and(|c| {
                        c.version == version
                            && c.cancellable().is_some_and(|current| current.id == call_id)
                    })
                {
                    return;
                }
                s.working = true;
                s.cancelling = Some(call_id.clone());
                s.ctl.request(Action::Cancel {
                    id: id.clone(),
                    binding: binding.clone(),
                    version: version.clone(),
                    call_id: call_id.clone(),
                });
            }),
    )
}

fn row_for(call: &CallInfo, title: String, now: u64, cancel: Option<El>) -> El {
    let age = now.saturating_sub(call.at);
    let elapsed = if age < 60 {
        format!("{age} 秒")
    } else {
        format!("{} 分 {} 秒", age / 60, age % 60)
    };
    let kind = if call.asynchronous {
        "异步"
    } else {
        "同步"
    };
    let detail = format!("{} · {kind} · 已过 {elapsed}", call.source);
    let mut heading = row().w_full().items_center().gap(SPACE_SM).child(
        label(
            format!("{title}   {}", call.summary),
            TYPE_UI,
            WEIGHT_GROUP,
            INK,
        )
        .min_w(0.)
        .grow(1.)
        .wrap()
        .selectable(true),
    );
    if let Some(button) = cancel {
        heading = heading.child(button);
    }
    col()
        .w_full()
        .key(format!("call-{}", call.id))
        .gap(SPACE_XS)
        .py(SPACE_SM)
        .child(heading)
        .child(label(detail, TYPE_NOTE, WEIGHT_NOTE, SUB).w_full().wrap())
        .child(
            label(
                format!("{}  {}", call.selector, call.id),
                TYPE_NOTE,
                WEIGHT_NOTE,
                QUIET,
            )
            .selectable(true)
            .w_full()
            .wrap(),
        )
}

// Only connection problems need a label next to the agent. The sidebar
// and activity strip already show ordinary work, including a busy session.
pub(super) fn connection(s: &Desktop, group: Option<&Group>) -> Option<&'static str> {
    if s.selected.is_empty() && s.state == State::Connecting {
        Some("连接中")
    } else if !group.is_some_and(|g| g.ready)
        || s.control.as_ref().is_some_and(|c| !c.online)
        || matches!(s.state, State::Offline | State::Stopping)
    {
        Some("离线")
    } else if s.binding.is_none() {
        Some(if s.working { "加载中" } else { "离线" })
    } else {
        None
    }
}

pub(super) fn actions(s: &Desktop, compact: bool, scale: f32) -> El {
    let bar = row()
        .key("session-actions")
        .items_center()
        .gap(if compact { SPACE_XS } else { SPACE_SM })
        .child(execution_ui::trigger(s, compact))
        .child(context_ui::usage_trigger(s, compact, scale));
    if let Some(control) = &s.control {
        bar.child(session_toggle(s, control))
    } else {
        bar
    }
}

fn session_toggle(s: &Desktop, control: &SessionControl) -> El {
    let paused = control.paused;
    let pausing = s.pausing
        || control
            .current_call
            .as_ref()
            .is_some_and(|c| c.state == "pausing");
    if !pausing && !control.supported && !paused && control.online {
        return label("需升级", TYPE_NOTE, WEIGHT_NOTE, SUB)
            .help("请将执行电脑上的 Rewire 更新到 0.10.0");
    }
    let offline = !control.online
        || s.binding.is_none()
        || matches!(s.state, State::Offline | State::Stopping);
    // Keep the entire hit area and the adjacent controls stationary while waiting for the server.
    let (caption, glyph) = if pausing {
        (
            "正在暂停…",
            spinner(CONTROL_ICON, QUIET).key("session-pausing"),
        )
    } else if paused {
        (
            "继续",
            icon(&PLAY, CHAT_TOOL_ICON)
                .key("session-resume-icon")
                .color(c(if offline { COLOR_SOFT_ICON } else { WHITE })),
        )
    } else {
        (
            "暂停",
            icon(&PAUSE, CHAT_TOOL_ICON)
                .key("session-pause-icon")
                .color(c(if offline {
                    COLOR_SOFT_ICON
                } else {
                    BASE_GRAPHITE
                })),
        )
    };
    let toggle = button_frame("session-toggle", caption, paused && !pausing && !offline)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .help_side(rune::Side::Bottom)
        .child(glyph);
    if pausing {
        return toggle.aria_disabled(true).help(caption);
    }
    if offline {
        return toggle
            .aria_disabled(true)
            .help(format!("会话未连接，暂时无法{caption}"));
    }
    if s.working || s.editor.is_some() || s.usage_open {
        // A popover blocks input without changing the session's pause state.
        return toggle.disabled(true);
    }
    let id = s.selected.clone();
    let version = control.version.clone();
    let binding = s.binding.clone();
    toggle
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .hover(c(if paused {
            COLOR_ACTION_HOVER
        } else {
            COLOR_HOVER
        }))
        .help(if paused {
            "继续处理当前调用和队列"
        } else {
            "暂停处理，保留当前调用和队列"
        })
        .on_press(move |s: &mut Desktop, _: &mut Tx| {
            if s.working
                || s.selected != id
                || s.binding != binding
                || !s.control.as_ref().is_some_and(|c| {
                    c.online
                        && c.version == version
                        && c.paused == paused
                        && !c
                            .current_call
                            .as_ref()
                            .is_some_and(|a| a.state == "pausing")
                })
            {
                return;
            }
            s.working = true;
            s.pausing = !paused;
            s.ctl.request(Action::Pause {
                id: id.clone(),
                binding: binding.clone().unwrap(),
                version: version.clone(),
                pause: !paused,
            });
        })
}

pub(super) fn contents(s: &Desktop) -> El {
    let Some(control) = &s.control else {
        return col();
    };
    let paused = control.paused;
    let count = control.waiting_calls.len();
    let now = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .unwrap_or_default()
        .as_secs();
    let mut entries = col().w_full().px(SPACE_LG).py(SPACE_SM);
    if let Some(current) = &control.current_call {
        let phase = match current.state.as_str() {
            "pausing" => "正在暂停",
            "suspended" if paused => "等待继续",
            "suspended" => "等待接续",
            "connecting" => "正在启动",
            "finishing" => "正在收尾",
            _ => "正在处理",
        };
        entries = entries.child(row_for(
            current,
            phase.into(),
            now,
            cancel_button(s, &current.id, "queue-cancel"),
        ));
    } else {
        entries = entries.child(label("暂无当前调用", TYPE_UI, WEIGHT_UI, SUB).py(SPACE_SM));
    }
    if count == 0 {
        entries = entries.child(label("没有排队的调用", TYPE_UI, WEIGHT_UI, SUB).pb(SPACE_SM));
    }
    for (i, call) in control.waiting_calls.iter().enumerate() {
        entries = entries
            .child(line())
            .child(row_for(call, format!("排队 {}", i + 1), now, None));
    }
    col()
        .key(format!("queue-{}", s.selected))
        .w_full()
        .min_h(0.)
        .grow(1.)
        .scroll(ScrollSpec {
            stick_bottom: false,
        })
        .child(entries)
}
