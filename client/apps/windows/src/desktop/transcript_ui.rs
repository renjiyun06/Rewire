//! Two views of session history and the selected session’s queue.
use super::*;
use crate::transcript::{Entry, Kind, Snapshot};
use crate::wire::history::View as HistoryView;
use rune::{Drag, Key, KeyEvent, Phase};

#[derive(Clone, Copy, Default, PartialEq, Eq)]
enum Tab {
    #[default]
    Activity,
    Journal,
    Queue,
}

mod journal_ui;
#[derive(Default)]
pub(super) struct Panel {
    tab: Tab,
    pub(super) open: bool,
    pub(super) generation: u64,
    pub(super) snapshot: Option<Snapshot>,
    // Scroll identity survives a change of page or polling direction.
    scroll_id: u64,
    before: u64,
    detached: bool,
    near: bool,
    far: bool,
    at_bottom: bool,
    retrying: bool,
    folds: journal_ui::Folds,
}

const LIMIT: usize = 8 * 60;

// Polls deliver only new records. Process one direction at a time and
// evict from the opposite end, always retaining the original event IDs.
fn join<T>(current: &mut Vec<Arc<T>>, mut page: Vec<Arc<T>>, older: bool) {
    if older {
        page.append(current);
        page.truncate(LIMIT);
        *current = page;
    } else {
        current.append(&mut page);
        current.drain(..current.len().saturating_sub(LIMIT));
    }
}

impl Panel {
    pub(super) fn reset_tab(&mut self) {
        self.tab = Tab::Activity;
    }

    fn view(&self) -> Option<HistoryView> {
        match (self.open, self.tab) {
            (true, Tab::Activity) => Some(HistoryView::Activity),
            (true, Tab::Journal) => Some(HistoryView::Timeline),
            _ => None,
        }
    }

    fn earlier(&self) -> Option<u64> {
        match self.snapshot.as_ref()? {
            Snapshot::Messages(_, cursor, _) => *cursor,
            Snapshot::Journal(rows, _) => rows.first().map(|r| r.seq).filter(|&seq| seq > 1),
            _ => None,
        }
    }

    fn last(&self) -> u64 {
        match &self.snapshot {
            Some(Snapshot::Messages(rows, ..)) => rows.last().map_or(0, |r| r.seq),
            Some(Snapshot::Journal(rows, _)) => rows.last().map_or(0, |r| r.seq),
            _ => 0,
        }
    }

    pub(super) fn hold_page(&self, generation: u64, tx: &mut Tx) {
        if self.generation != generation || self.before == 0 || !self.near {
            return;
        }
        // Rune's automatic scroll anchor intentionally releases at offset zero.
        // In that case put the original first row back at its measured offset.
        let (key, top) = match &self.snapshot {
            Some(Snapshot::Messages(..)) => (format!("trace-message-{}", self.before), SPACE_SM),
            Some(Snapshot::Journal(rows, _)) => self.folds.first_anchor(rows),
            _ => return,
        };
        let scroll = self.scroll_id;
        tx.read_scroll_offset(
            format!("transcript-scroll-{scroll}"),
            move |s: &mut Desktop, pos, tx| {
                if s.transcript.scroll_id == scroll
                    && let Some(pos) = pos
                {
                    tx.scroll_key_to(key, top - pos.offset[1]);
                }
            },
        );
    }

    pub(super) fn receive(&mut self, generation: u64, snapshot: Snapshot) {
        if self.view().is_none()
            || self.generation != generation
            || self.detached && self.before == 0
        {
            return;
        }
        let older = self.before != 0;
        match (self.tab, snapshot) {
            (_, Snapshot::Unavailable) => {
                self.retrying = true;
                if self.snapshot.is_none() {
                    self.snapshot = Some(Snapshot::Unavailable)
                }
                return;
            }
            (Tab::Activity, Snapshot::Messages(page, cursor, pending)) => {
                if let Some(Snapshot::Messages(rows, first, waiting)) = &mut self.snapshot {
                    let more = if older {
                        cursor.is_some()
                    } else {
                        first.is_some() || rows.len() + page.len() > LIMIT
                    };
                    join(rows, page, older);
                    *waiting = pending;
                    *first = rows.first().filter(|_| more).map(|r| r.seq);
                } else {
                    self.snapshot = Some(Snapshot::Messages(page, cursor, pending));
                }
            }
            (Tab::Journal, Snapshot::Journal(page, pending)) => {
                if let Some(Snapshot::Journal(rows, waiting)) = &mut self.snapshot {
                    join(rows, page, older);
                    *waiting = pending;
                    self.folds.retain(rows);
                } else {
                    self.snapshot = Some(Snapshot::Journal(page, pending));
                }
            }
            _ => return,
        }
        self.before = 0;
        self.retrying = false;
    }
}

impl Desktop {
    fn has_queue(&self) -> bool {
        self.has_drawer() && self.binding.is_some() && self.control.is_some()
    }

    pub(super) fn has_drawer(&self) -> bool {
        self.in_chat()
            && !self.archived()
            && !self.selected.is_empty()
            && locate(&self.groups, &self.selected).is_some()
            && (self.binding.is_some() || self.selected.starts_with("node_"))
    }

    pub(super) fn bind_transcript(&mut self) {
        // select() closes and invalidates the panel on a session change.
        // A new executor or context within this session keeps the same cursor.
        if !self.has_drawer() {
            self.show_transcript(false);
        } else if self.transcript.tab == Tab::Queue && !self.has_queue() {
            self.transcript.reset_tab();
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

    #[cfg(test)]
    pub(super) fn show_queue(&mut self) {
        self.show_transcript(true);
        self.switch_tab(Tab::Queue);
    }

    fn switch_tab(&mut self, tab: Tab) {
        if !self.transcript.open || self.transcript.tab == tab {
            return;
        }
        if match tab {
            Tab::Activity | Tab::Journal => self.has_drawer(),
            Tab::Queue => self.has_queue(),
        } {
            self.transcript.tab = tab;
            self.watch_transcript();
        }
    }

    fn watch_transcript(&mut self) {
        let panel = &mut self.transcript;
        *panel = Panel {
            open: panel.open,
            tab: panel.tab,
            generation: panel.generation + 1,
            scroll_id: panel.generation + 1,
            ..Panel::default()
        };
        self.ctl
            .transcript
            .set(panel.generation, &self.selected, panel.view(), 0, 0);
    }

    fn follow_history(&mut self, bottom: bool) -> bool {
        let p = &mut self.transcript;
        if p.detached != bottom || p.last() == 0 {
            return false;
        }
        p.detached = !bottom;
        p.before = 0;
        p.retrying = false;
        p.generation += 1;
        // Discard even an in-flight response if the user has scrolled up.
        let view = if bottom { p.view() } else { None };
        self.ctl
            .transcript
            .set(p.generation, &self.selected, view, 0, p.last());
        if !bottom {
            self.request_older();
        }
        true
    }

    fn request_older(&mut self) -> bool {
        let p = &mut self.transcript;
        if !p.near || !p.detached || p.before != 0 {
            return false;
        }
        let Some(first) = p.earlier() else {
            return false;
        };
        p.generation += 1;
        p.before = first;
        self.ctl
            .transcript
            .set(p.generation, &self.selected, p.view(), first, 0);
        true
    }
}

pub(super) fn grip(s: &Desktop) -> El {
    let opened = s.transcript.open;
    let hint = if opened {
        "点击或下拉收起面板"
    } else if s.has_queue() {
        "点击或上拉查看活动、时间线和调用队列"
    } else {
        "点击或上拉查看活动和时间线"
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
fn message(entry: &Entry) -> El {
    let index = entry.seq;
    let key = format!("trace-message-{index}");
    match entry.kind {
        Kind::Input => match entry.call_id() {
            Some(id) => {
                incoming_message(key, &format!("收到请求 {id}"), &entry.at).help(&entry.text)
            }
            None => incoming_message(key, &entry.text, &entry.at),
        },
        Kind::Commentary | Kind::Reply => assistant_message(key, &entry.text, &entry.at),
        Kind::Marker => label(
            format!("{}  {}", entry.at.label().unwrap_or(""), entry.text),
            TYPE_NOTE,
            WEIGHT_NOTE,
            SUB,
        )
        .key(key)
        .wrap(),
    }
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
        Tab::Journal => ("tab-journal", "时间线"),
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

fn history(s: &Desktop) -> El {
    let p = &s.transcript;
    let mut list = match &p.snapshot {
        None => return empty("正在读取…"),
        Some(Snapshot::Unavailable) => return empty("暂时无法同步，请确认服务端已升级。正在重试…"),
        Some(Snapshot::Messages(rows, _, _)) if rows.is_empty() => {
            return empty("还没有活动消息，新调用会显示在这里。");
        }
        Some(Snapshot::Journal(rows, _)) if rows.is_empty() => {
            return empty("还没有活动记录，新调用会显示在这里。");
        }
        Some(Snapshot::Messages(rows, ..)) => rows.iter().fold(
            col()
                .key("transcript-content")
                .w_full()
                .gap(CHAT_PAIR_GAP)
                .px(SPACE_LG)
                .py(SPACE_SM),
            |list, entry| list.child(message(entry)),
        ),
        Some(Snapshot::Journal(rows, _)) => journal_ui::list(rows, &p.folds),
    };
    if !p.detached
        && matches!(
            p.snapshot,
            Some(Snapshot::Messages(_, _, true) | Snapshot::Journal(_, true))
        )
    {
        list = list.child(label("部分活动尚未同步完成", TYPE_NOTE, WEIGHT_NOTE, SUB));
    }
    let id = p.scroll_id;
    let scroll = format!("transcript-scroll-{id}");
    let reader = col()
        .key(scroll.clone())
        .w_full()
        .min_h(0.)
        .grow(1.)
        .scroll(ScrollSpec { stick_bottom: true })
        .scroll_anchor()
        .on_at_bottom_if(move |s: &mut Desktop, bottom| {
            if s.transcript.scroll_id != id {
                return false;
            }
            s.transcript.at_bottom = bottom;
            s.follow_history(bottom)
        })
        .on_far_from_bottom_if(72., None, move |s: &mut Desktop, far| {
            if s.transcript.scroll_id != id || s.transcript.far == far {
                return false;
            }
            s.transcript.far = far;
            true
        })
        .on_near_top_if(64., move |s: &mut Desktop, near| {
            if s.transcript.scroll_id != id {
                return false;
            }
            s.transcript.near = near;
            s.request_older()
        })
        .on_wheel(move |s: &mut Desktop, w: rune::WheelEvent, _: &mut Tx| {
            // A whole page of tools may fold down to one line. There is
            // then no native movement to trigger a near-top transition.
            if s.transcript.scroll_id != id || !s.transcript.near {
                return false;
            }
            if w.dy < 0. && s.transcript.at_bottom && s.transcript.detached {
                s.follow_history(true);
            }
            if w.dy > 0. && s.transcript.earlier().is_some() {
                if s.transcript.detached {
                    s.request_older();
                } else {
                    s.follow_history(false);
                }
            }
            false
        })
        .child(list);
    let mut body = col().w_full().min_h(0.).grow(1.).child(reader);
    if p.detached && (p.far || p.at_bottom && p.near) {
        let jump = row()
            .key("trace-latest")
            .role("button")
            .focusable(true)
            .label("回到最新")
            .cursor(rune::Cursor::Pointer)
            .items_center()
            .gap(SPACE_XS)
            .h(CONTROL_SMALL)
            .px(SPACE_MD)
            .radius(RADIUS_ROUND)
            .fill(c(WHITE))
            .border(CONTROL_STROKE, c(LINE))
            .shadow(1., 5., Color::BLACK.alpha(0.09))
            .hover(c(TINT))
            .child(icon(&LAST, 14.).color(c(SUB)))
            .child(label("回到最新", TYPE_NOTE, WEIGHT_NOTE, INK))
            .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                tx.scroll_to_bottom_instant(scroll.clone());
                s.follow_history(true);
            });
        body = body.child(
            row()
                .pin(Some(0.), None, Some(0.), Some(SPACE_SM))
                .center()
                .child(jump),
        );
    }
    if p.retrying {
        body = body.child(
            label("正在重试…", TYPE_NOTE, WEIGHT_NOTE, SUB)
                .fill(c(WHITE))
                .pin(None, Some(SPACE_XS), Some(SPACE_MD), None),
        );
    }
    body
}

pub(super) fn drawer(s: &Desktop) -> El {
    let panel = &s.transcript;
    let mut tabs = row()
        .role("tablist")
        .label("会话详情")
        .items_center()
        .gap(SPACE_XS);
    tabs = tabs
        .child(tab(s, Tab::Activity))
        .child(tab(s, Tab::Journal));
    if s.has_queue() {
        tabs = tabs.child(tab(s, Tab::Queue));
    }
    let bar = row()
        .w_full()
        .px(SPACE_SM)
        .h(CONTROL_NORMAL)
        .items_center()
        .gap(SPACE_SM)
        .child(tabs)
        .child(space());
    let inner = if panel.tab != Tab::Queue {
        history(s)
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
