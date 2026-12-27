//! The read-only local transcript and the selected session’s server queue.
use super::*;
use crate::transcript::{Entry, Kind, Snapshot};
use rune::{Drag, Key, KeyEvent, Phase};

#[derive(Clone, Copy, Default, PartialEq, Eq)]
enum Tab {
    #[default]
    Activity,
    Queue,
}

#[derive(Default)]
pub(super) struct Panel {
    tab: Tab,
    pub(super) open: bool,
    pub(super) thread: Option<String>,
    pub(super) generation: u64,
    pub(super) snapshot: Option<Snapshot>,
    detached: bool,
    // Only lay out the most recent page initially, even for a long rollout.
    visible: usize,
}

const PAGE: usize = 60;

impl Panel {
    pub(super) fn reset_tab(&mut self) {
        self.tab = Tab::Activity;
    }

    pub(super) fn receive(&mut self, generation: u64, snapshot: Snapshot) {
        if !self.open
            || self.tab != Tab::Activity
            || self.generation != generation
            || self.thread.is_none()
        {
            return;
        }
        if let (Some(Snapshot::Messages(old)), Snapshot::Messages(new)) =
            (&self.snapshot, &snapshot)
            && (self.detached || self.visible > PAGE)
        {
            // Never remove a message from the top while the reader is looking back.
            self.visible += new.len().saturating_sub(old.len());
        }
        self.snapshot = Some(snapshot);
    }
}

impl Desktop {
    pub(super) fn local_transcript(&self) -> bool {
        self.in_chat()
            && !self.archived()
            && self.binding.is_some()
            && locate(&self.groups, &self.selected).is_some_and(|(g, _)| g.local)
    }

    fn has_queue(&self) -> bool {
        self.in_chat() && !self.archived() && self.binding.is_some() && self.control.is_some()
    }

    pub(super) fn has_drawer(&self) -> bool {
        self.local_transcript() || self.has_queue()
    }

    pub(super) fn bind_transcript(&mut self, thread: Option<String>) {
        let local = self.local_transcript();
        let thread = if local { thread } else { None };
        if !self.has_drawer() {
            self.show_transcript(false);
            self.transcript.thread = None;
            return;
        }
        let tab = if !local {
            Tab::Queue
        } else if !self.has_queue() {
            Tab::Activity
        } else {
            self.transcript.tab
        };
        if self.transcript.thread != thread || self.transcript.tab != tab {
            self.transcript.thread = thread;
            self.transcript.tab = tab;
            self.watch_transcript();
        }
    }

    pub(super) fn show_transcript(&mut self, open: bool) {
        if open == self.transcript.open || (open && !self.has_drawer()) {
            return;
        }
        self.transcript.open = open;
        self.watch_transcript();
    }

    fn switch_tab(&mut self, tab: Tab) {
        if !self.transcript.open || self.transcript.tab == tab {
            return;
        }
        if match tab {
            Tab::Activity => self.local_transcript(),
            Tab::Queue => self.has_queue(),
        } {
            self.transcript.tab = tab;
            self.watch_transcript();
        }
    }

    fn watch_transcript(&mut self) {
        let panel = &mut self.transcript;
        panel.generation += 1;
        panel.snapshot = None;
        panel.detached = false;
        panel.visible = PAGE;
        let target = if panel.open && panel.tab == Tab::Activity {
            panel.thread.as_deref()
        } else {
            None
        };
        self.ctl
            .transcript
            .set(panel.generation, target, &self.cfg.workspace);
    }
}

pub(super) fn grip(s: &Desktop) -> El {
    let opened = s.transcript.open;
    let hint = if opened {
        "点击或下拉收起面板"
    } else if !s.local_transcript() {
        "点击或上拉查看调用队列"
    } else if s.has_queue() {
        "点击或上拉查看活动和调用队列"
    } else {
        "点击或上拉查看活动"
    };
    row().w_full().center().child(
        row()
            .key("transcript-grip")
            .role("button")
            .label(hint)
            .help(hint)
            .expanded(opened)
            .cursor(rune::Cursor::Pointer)
            .focusable(true)
            .w(88.)
            .h(18.)
            .radius(RADIUS_ROUND)
            .center()
            .hover(c(COLOR_SUBTLE))
            .child(
                el().w(38.)
                    .h(4.)
                    .radius(RADIUS_ROUND)
                    .fill(c(COLOR_OUTLINE)),
            )
            .on_press(move |s: &mut Desktop| s.show_transcript(!opened))
            .on_drag(move |s: &mut Desktop, d: &mut Drag, _: &mut Tx| {
                if !matches!(d.phase, Phase::Up) || d.cancelled || d.dy.abs() <= d.dx.abs() {
                    return;
                }
                if d.dy < -10. {
                    s.show_transcript(true);
                }
                if d.dy > 10. {
                    s.show_transcript(false);
                }
            }),
    )
}

// Every caller sends the same ID-only notice. This view must not look up
// the caller's arguments in the main chat, even when a turn happens to match.
fn message(index: usize, entry: &Entry) -> El {
    let key = format!("trace-message-{index}");
    match entry.kind {
        Kind::Input => match entry.call_id() {
            Some(id) => {
                incoming_message(key, &format!("收到请求 {id}"), &entry.at).help(&entry.text)
            }
            None => incoming_message(key, &entry.text, &entry.at),
        },
        Kind::Commentary | Kind::Reply => assistant_message(key, &entry.text, &entry.at),
    }
}

fn records(visible: usize, rows: &[Arc<Entry>]) -> El {
    let mut list = col()
        .key("transcript-content")
        .w_full()
        .gap(CHAT_PAIR_GAP)
        .px(SPACE_LG)
        .py(SPACE_SM);
    let skip = rows.len().saturating_sub(visible);
    if skip > 0 {
        list = list.child(button(
            "trace-earlier",
            "显示更早的消息",
            false,
            |s, _| s.transcript.visible += PAGE,
        ));
    }
    for (i, entry) in rows.iter().enumerate().skip(skip) {
        list = list.child(message(i, entry));
    }
    list
}

fn empty(text: &str) -> El {
    col()
        .w_full()
        .min_h(0.)
        .grow(1.)
        .center()
        .px(SPACE_LG)
        .child(label(text, TYPE_UI, WEIGHT_UI, SUB).wrap())
}

fn tab(s: &Desktop, value: Tab) -> El {
    let selected = value == s.transcript.tab;
    let (key, title) = match value {
        Tab::Activity => ("tab-activity", "活动"),
        Tab::Queue => ("tab-queue", "调用队列"),
    };
    let mut item = row()
        .key(key)
        .role("tab")
        .a11y_selected(selected)
        .focusable(true)
        .label(title)
        .cursor(rune::Cursor::Pointer)
        .radius(RADIUS_ROW)
        .px(SPACE_SM)
        .h(CONTROL_SMALL)
        .items_center()
        .gap(SPACE_XS)
        .child(label(
            title,
            TYPE_UI,
            if selected { WEIGHT_TITLE } else { WEIGHT_UI },
            if selected { INK } else { SUB },
        ))
        .on_press(move |s: &mut Desktop| s.switch_tab(value));
    if value == Tab::Queue
        && let Some(control) = &s.control
        && !control.waiting_calls.is_empty()
    {
        let count = control.waiting_calls.len();
        item = item.label(format!("调用队列，{count} 个等待")).child(
            label(count.to_string(), TYPE_NOTE, WEIGHT_GROUP, SUB)
                .key("queue-count")
                .help(format!("{count} 个调用正在排队")),
        );
    }
    if selected {
        item.fill(c(TINT))
    } else {
        item.hover(c(COLOR_SUBTLE))
    }
}

pub(super) fn drawer(s: &Desktop) -> El {
    let panel = &s.transcript;
    let generation = panel.generation;
    let scroll = format!("transcript-scroll-{generation}");
    let activity = panel.tab == Tab::Activity && s.local_transcript();
    let mut tabs = row()
        .role("tablist")
        .label("会话详情")
        .items_center()
        .gap(SPACE_XS);
    if s.local_transcript() {
        tabs = tabs.child(tab(s, Tab::Activity));
    }
    if s.has_queue() {
        tabs = tabs.child(tab(s, Tab::Queue));
    }
    let mut bar = row()
        .w_full()
        .px(SPACE_SM)
        .h(CONTROL_NORMAL)
        .items_center()
        .gap(SPACE_SM)
        .child(tabs)
        .child(space());
    if activity && panel.detached {
        let key = scroll.clone();
        bar = bar.child(
            row()
                .key("trace-latest")
                .role("button")
                .label("回到最新")
                .focusable(true)
                .items_center()
                .h(CONTROL_SMALL)
                .px(SPACE_SM)
                .radius(RADIUS_ROW)
                .hover(c(TINT))
                .child(label("回到最新", TYPE_NOTE, WEIGHT_NOTE, COLOR_ACTIVE))
                .on_press(move |_: &mut Desktop, tx: &mut Tx| {
                    tx.scroll_to_bottom_instant(key.clone())
                }),
        );
    }
    let inner = if activity {
        match (&panel.thread, &panel.snapshot) {
            (None, _) if s.pending => empty("正在等待本次调用绑定 Codex 线程…"),
            (None, _) if s.turns.last().is_none_or(|t| t.context_after) => {
                empty("新上下文还没有活动，下一次调用后会显示在这里。")
            }
            (None, _) => empty("暂未取得本机会话的线程标识。"),
            (_, None) => empty("正在读取本机活动…"),
            (_, Some(Snapshot::Missing)) => {
                empty("还没找到此线程的本机记录，正在等待 Codex 写入。")
            }
            (_, Some(Snapshot::Unavailable)) => empty("无法读取或核对此线程的本机记录。"),
            (_, Some(Snapshot::Messages(rows))) if rows.is_empty() => {
                empty("正在等待此线程的第一条消息…")
            }
            (_, Some(Snapshot::Messages(rows))) => col()
                .key(scroll)
                .w_full()
                .min_h(0.)
                .grow(1.)
                .scroll(ScrollSpec { stick_bottom: true })
                .child(records(panel.visible, rows))
                .on_at_bottom_if(move |s: &mut Desktop, bottom: bool| {
                    if s.transcript.generation != generation || s.transcript.detached != bottom {
                        return false;
                    }
                    s.transcript.detached = !bottom;
                    true
                }),
        }
    } else if s
        .control
        .as_ref()
        .is_some_and(|c| c.current_call.is_none() && c.waiting_calls.is_empty())
    {
        empty("没有正在处理或排队的调用。")
    } else {
        queue_ui::contents(s)
    };
    col()
        .key("transcript-panel")
        .w_full()
        .grow(1.5)
        .min_h(0.)
        .fill(c(WHITE))
        .radius(CHAT_INPUT_RADIUS)
        .border(CONTROL_STROKE, c(LINE))
        .shadow(1., 4., Color::BLACK.alpha(0.04))
        .child(grip(s))
        .child(bar)
        .child(line())
        .child(inner)
}

pub(super) fn escape(s: &Desktop, root: El) -> El {
    if !s.transcript.open {
        return root;
    }
    root.key_layer(|s: &mut Desktop, ev: &KeyEvent, _: &mut Tx| {
        if ev.key != Key::Escape || ev.mods != Default::default() {
            return false;
        }
        s.show_transcript(false);
        true
    })
}
