//! Local and forwarded summaries share the same composer strip and controls.
use super::*;
use crate::activity::{Kind, Status, Step, Timeline, remote::Watch};
use rune::{Curve, Easing, Key, KeyEvent, Transition};
use std::collections::HashSet;

const ROW: f32 = CONTROL_SMALL;
const ROWS: usize = 5;

const PROCESSING: &str = "正在处理…";
const SLIDE: f32 = 0.22;
const CADENCE: f64 = 0.48;
const MAX_BEHIND: usize = 3;

// Keep a cursor into the current timeline, never a second copy of the steps.
struct Headline {
    call: String,
    seq: usize,
    next_at: f64,
}

#[derive(Default)]
pub(super) struct Panel {
    headline: Option<Headline>,
    changed: bool,
    wake: Option<f64>,
    by_session: HashMap<String, Arc<Timeline>>,
    remote: Option<Watch>,
    received: Option<Arc<Timeline>>,
    open: HashSet<String>,
    groups: HashSet<(String, usize)>,
    detached: HashSet<String>,
}
impl Panel {
    pub(super) fn bind(&mut self, target: Option<Watch>) {
        if self.remote != target {
            self.received = None;
            if let Some(old) = self.remote.take() {
                self.fold(&old.call);
            }
            self.remote = target;
            self.reset_headline();
        }
    }
    pub(super) fn receive(&mut self, target: Watch, value: Option<Arc<Timeline>>) {
        if self.remote.as_ref() != Some(&target) {
            return;
        }
        if let Some(t) = &value {
            if t.session != target.session || t.call != target.call || t.status != Status::Running {
                return;
            }
            self.trim(t);
        } else {
            self.fold(&target.call);
        }
        self.received = value;
        self.changed = true;
    }
    fn trim(&mut self, t: &Timeline) {
        if t.total > crate::activity::LIMIT {
            self.groups
                .retain(|(id, seq)| id != &t.call || t.steps.iter().any(|s| s.seq == *seq));
        }
    }
    pub(super) fn update(&mut self, t: Arc<Timeline>) {
        self.changed = true;
        if t.status != Status::Running {
            // A late end from the previous call must not close its successor.
            if self
                .by_session
                .get(&t.session)
                .is_some_and(|live| live.call == t.call)
            {
                self.by_session.remove(&t.session);
                self.fold(&t.call);
            }
            return;
        }
        self.trim(&t);
        if let Some(previous) = self.by_session.insert(t.session.clone(), t.clone())
            && previous.call != t.call
        {
            self.fold(&previous.call);
        }
    }
    pub(super) fn reset_headline(&mut self) {
        self.changed = true;
        self.headline = None;
        self.wake = None;
    }
    fn fold(&mut self, id: &str) {
        if self.headline.as_ref().is_some_and(|h| h.call == id) {
            self.reset_headline();
        }
        self.open.remove(id);
        self.detached.remove(id);
        self.groups.retain(|(call, _)| call != id);
    }
    #[cfg(test)]
    pub(super) fn open_example(&mut self, id: &str, group: bool) {
        self.open.insert(id.into());
        if group {
            self.groups.insert((id.into(), 3));
        }
    }
    fn toggle(&mut self, id: &str) {
        self.reset_headline();
        if !self.open.insert(id.to_owned()) {
            self.fold(id)
        }
    }
}
pub(super) fn subscribe(s: &Desktop) {
    s.ctl.watch(if !s.in_chat() {
        None
    } else {
        s.activity.remote.clone()
    });
}
fn current(s: &Desktop, id: &str) -> bool {
    s.control
        .as_ref()
        .and_then(|c| c.current_call.as_ref())
        .is_none_or(|call| {
            call.id == id && !matches!(call.state.as_str(), "suspended" | "finishing")
        })
}
pub(super) fn live(s: &Desktop) -> Option<&Timeline> {
    if !s.in_chat() {
        return None;
    }
    let (group, _) = locate(&s.groups, &s.selected)?;
    let t = if group.local {
        s.activity.by_session.get(&s.selected)?
    } else {
        let t = s.activity.received.as_ref()?;
        let control = s.control.as_ref()?;
        let call = control.current_call.as_ref()?;
        if !group.ready
            || !control.online
            || control.paused
            || s.binding.is_none()
            || t.session != s.selected
            || call.id != t.call
            || call.state != "running"
        {
            return None;
        }
        t
    };
    // Page snapshots and local progress arrive independently. Never show a
    // completed answer with a still-running timeline from the same call.
    if !current(s, &t.call) {
        return None;
    }
    if s.turns.iter().rev().any(|turn| {
        turn.id == t.call
            && (!turn.answer.is_empty()
                || matches!(
                    turn.state.as_str(),
                    "completed" | "failed" | "cancelled" | "suspended"
                ))
    }) {
        return None;
    }
    Some(t)
}
// Only the collapsed, visible strip advances. The list always has the latest
// data, even when one notification delivers several operations at once.
pub(super) fn poll(s: &mut Desktop, now: f64, tx: &mut Tx) -> bool {
    if !s.activity.changed && s.activity.wake.is_none_or(|at| now < at) {
        return false;
    }
    s.activity.changed = false;
    let previous = s.activity.headline.take();
    let Some(t) = live(s).filter(|t| !s.activity.open.contains(&t.call)) else {
        s.activity.wake = None;
        return false;
    };
    let mut h = previous
        .filter(|h| h.call == t.call)
        .unwrap_or_else(|| Headline {
            call: t.call.clone(),
            seq: t.total,
            next_at: now,
        });
    let advance = h.seq < t.total && now >= h.next_at;
    if advance {
        // Limit lag after a burst. Older actions remain in the expanded list.
        h.seq = (h.seq + 1).max(t.total.saturating_sub(MAX_BEHIND));
        h.next_at = now + CADENCE;
        tx.animated();
    }
    let wake = (h.seq < t.total).then_some(h.next_at);
    if let Some(at) = wake
        && s.activity.wake != wake
    {
        tx.wake_at(at);
    }
    s.activity.wake = wake;
    s.activity.headline = Some(h);
    advance
}

fn headline<'a>(panel: &Panel, t: &'a Timeline) -> Option<&'a Step> {
    match &panel.headline {
        Some(h) if h.call == t.call && h.seq == 0 => None,
        Some(h) if h.call == t.call && h.seq < t.total => t
            .steps
            .iter()
            .rev()
            .find(|step| step.seq == h.seq)
            .or_else(|| t.steps.back()),
        _ => t.steps.back(),
    }
}

fn duration(ms: u64) -> String {
    if ms >= 60000 {
        return format!("{} 分 {} 秒", ms / 60000, ms / 1000 % 60);
    }
    if ms == 0 {
        return "—".into();
    }
    if ms < 100 {
        return "< 0.1 秒".into();
    }
    let tenths = (ms + 50) / 100;
    if tenths % 10 == 0 {
        format!("{} 秒", tenths / 10)
    } else {
        format!("{}.{:01} 秒", tenths / 10, tenths % 10)
    }
}
fn clock(ms: u64) -> String {
    let secs = ms / 1000;
    let mmss = format!("{:02}:{:02}", secs / 60 % 60, secs % 60);
    if secs >= 3600 {
        format!("{}:{mmss}", secs / 3600)
    } else {
        mmss
    }
}
fn glyph(kind: Kind) -> &'static Icon {
    match kind {
        Kind::Note => &NOTE,
        Kind::Plan => &PLAN,
        Kind::Search => &SEARCH,
        Kind::Read => &FILE,
        Kind::Context => &CONTEXT,
        Kind::Edit => &EDIT,
        Kind::Command => &SHELL,
        Kind::Tool => &TOOL,
        Kind::Think => &BRAIN,
    }
}
fn group_name(kind: Kind, n: usize) -> String {
    match kind {
        Kind::Read => format!("读取 {n} 次"),
        Kind::Edit => format!("修改文件 {n} 次"),
        Kind::Tool => format!("调用工具 {n} 次"),
        Kind::Search => format!("搜索 {n} 次"),
        Kind::Command => format!("执行命令 {n} 次"),
        _ => unreachable!(),
    }
}
fn ranges(t: &Timeline) -> Vec<std::ops::Range<usize>> {
    let mut out = Vec::new();
    let mut i = 0;
    while i < t.steps.len() {
        let step = &t.steps[i];
        let mut end = i + 1;
        if step.status == Status::Done
            && matches!(
                step.kind,
                Kind::Read | Kind::Edit | Kind::Tool | Kind::Command | Kind::Search
            )
        {
            while end < t.steps.len()
                && t.steps[end].status == Status::Done
                && t.steps[end].kind == step.kind
            {
                end += 1
            }
        }
        out.push(i..end);
        i = end;
    }
    out
}
fn entry(t: &Timeline, step: &Step, inset: bool) -> El {
    let elapsed = step.duration(t.elapsed);
    let (color, mark, name) = match step.status {
        Status::Failed => (DANGER, &WARN, format!("失败 · {}", step.title)),
        Status::Stopped => (QUIET, &CLOSE, format!("已停止 · {}", step.title)),
        Status::Running => (COLOR_ACTIVE, glyph(step.kind), step.title.clone()),
        Status::Done => (COLOR_READING, glyph(step.kind), step.title.clone()),
    };
    let mut line = row()
        .key(format!("activity-step-{}-{}", t.call, step.seq))
        .w_full()
        .h(ROW)
        .items_center()
        .gap(SPACE_SM)
        .pr(SPACE_LG)
        .pl(if inset { SPACE_BLOCK } else { SPACE_SM })
        .child(
            icon(mark, TYPE_BODY).color(c(if step.status == Status::Done {
                QUIET
            } else {
                color
            })),
        )
        .child(
            label(&name, TYPE_UI, WEIGHT_UI, color)
                .min_w(0.)
                .shrink()
                .max_lines(1)
                .help_when_truncated(&name),
        );
    line = line.child(space()).child(label(
        duration(elapsed),
        TYPE_NOTE,
        WEIGHT_NOTE,
        if step.status == Status::Done {
            SUB
        } else {
            color
        },
    ));
    if step.status == Status::Running {
        line = line.child(spinner(TYPE_NOTE, color));
    }
    line
}
fn details(s: &Desktop, t: &Timeline, rows_limit: usize) -> El {
    let mut rows = col().w_full();
    let mut count = 0;
    if t.total > t.steps.len() {
        rows = rows.child(row().h(ROW).px(SPACE_SM).items_center().child(label(
            "较早的活动已省略",
            TYPE_NOTE,
            WEIGHT_NOTE,
            QUIET,
        )));
        count += 1;
    }
    if t.steps.is_empty() {
        rows = rows.child(
            row()
                .h(ROW)
                .px(SPACE_SM)
                .items_center()
                .child(label(PROCESSING, TYPE_UI, WEIGHT_UI, SUB)),
        );
        count += 1;
    }
    let scroll = format!("activity-list-{}", t.call);
    for span in ranges(t) {
        let step = &t.steps[span.start];
        if span.len() == 1 {
            rows = rows.child(entry(t, step, false));
            count += 1;
            continue;
        }
        let group = (t.call.clone(), step.seq);
        let opened = s.activity.groups.contains(&group);
        let name = group_name(step.kind, span.len());
        let elapsed = span
            .clone()
            .map(|i| t.steps[i].duration(t.elapsed))
            .fold(0, u64::saturating_add);
        let key = scroll.clone();
        let top = count as f32 * ROW;
        rows = rows.child(
            row()
                .w_full()
                .h(ROW)
                .pl(SPACE_SM)
                .pr(SPACE_LG)
                .gap(SPACE_SM)
                .key(format!("activity-group-{}-{}", t.call, step.seq))
                .role("button")
                .expanded(opened)
                .label(&name)
                .focusable(true)
                .items_center()
                .hover(c(COLOR_HOVER))
                .child(icon(glyph(step.kind), TYPE_BODY).color(c(QUIET)))
                .child(label(name, TYPE_UI, WEIGHT_UI, COLOR_READING))
                .child(
                    icon(
                        if opened {
                            &CHEVRON_DOWN
                        } else {
                            &CHEVRON_RIGHT
                        },
                        TYPE_NOTE,
                    )
                    .color(c(QUIET)),
                )
                .child(space())
                .child(label(duration(elapsed), TYPE_NOTE, WEIGHT_NOTE, SUB))
                .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                    if !s.activity.groups.insert(group.clone()) {
                        s.activity.groups.remove(&group);
                    }
                    tx.scroll_to_y(key.clone(), top);
                }),
        );
        count += 1;
        if opened {
            count += span.len();
            for i in span {
                rows = rows.child(entry(t, &t.steps[i], true))
            }
        }
    }
    let id = t.call.clone();
    col()
        .key(scroll)
        .w_full()
        .h(ROW * count.min(rows_limit) as f32)
        .radius(RADIUS_FIELD)
        .fill(c(SIDEBAR))
        .scroll(ScrollSpec { stick_bottom: true })
        .child(rows)
        .on_at_bottom_if(move |s: &mut Desktop, bottom: bool| {
            if !s.activity.open.contains(&id) {
                return false;
            }
            if bottom {
                s.activity.detached.remove(&id)
            } else {
                s.activity.detached.insert(id.clone())
            }
        })
}
pub(super) fn bar(s: &Desktop, height: f32) -> Option<El> {
    if let Some(t) = live(s) {
        // Leave the drawer room for its tabs and at least one row of content.
        let limit = if s.transcript.open && height < 620. {
            if s.draft.text.lines().count() > 2 || s.draft.text.chars().take(60).count() >= 60 {
                1
            } else {
                3
            }
        } else {
            ROWS
        };
        return Some(details_bar(s, t, limit));
    }
    // Older agents and the first pending read have no summary yet.
    let (group, _) = locate(&s.groups, &s.selected)?;
    if !group.ready || !s.in_chat() {
        return None;
    }
    // Program calls need no chat row. Show the control even before the first activity.
    let (id, running) = if let Some(call) = s.control.as_ref().and_then(|c| c.cancellable()) {
        if !matches!(call.state.as_str(), "connecting" | "running") {
            return None;
        }
        (&call.id, call.state == "running")
    } else {
        if group.local {
            return None;
        }
        let turn = s.turns.iter().rev().find(|t| {
            t.answer.is_empty() && matches!(t.state.as_str(), "connecting" | "running" | "opening")
        })?;
        if !current(s, &turn.id) {
            return None;
        }
        (&turn.id, turn.state == "running")
    };
    let name = if running {
        PROCESSING
    } else {
        "正在等待执行…"
    };
    let mut bar = row()
        .key("activity-pending")
        .w_full()
        .h(ROW)
        .items_center()
        .gap(SPACE_SM)
        .px(SPACE_SM)
        .radius(RADIUS_FIELD)
        .fill(c(SIDEBAR))
        .child(label(name, TYPE_UI, WEIGHT_UI, INK))
        .child(space())
        .child(spinner(CONTROL_ICON, COLOR_ACTIVE).key("activity-spinner"));
    if let Some(cancel) = queue_ui::cancel_button(s, id, "activity-cancel") {
        bar = bar.child(cancel);
    }
    Some(bar)
}
// A single clipped line moves exactly one row. Its siblings (including
// the clock) stay mounted, and an update to the same step keeps its key.
fn rolling_title(
    call: &str,
    seq: usize,
    name: &str,
    mark: Option<&'static Icon>,
    color: &str,
) -> El {
    let motion = Curve::tween(SLIDE, Easing::EASE_IN_OUT);
    let mut item = row()
        .key(format!("activity-title-{call}-{seq}"))
        .h(ROW)
        .w_full()
        .items_center()
        .gap(SPACE_SM)
        .transition(Transition::asymmetric(
            Transition::offset(0., ROW),
            Transition::offset(0., -ROW),
        ))
        .transition_motion(motion, motion);
    if let Some(mark) = mark {
        item = item.child(icon(mark, CONTROL_ICON).color(c(color)));
    }
    item = item.child(
        label(name, TYPE_UI, WEIGHT_UI, INK)
            .shrink()
            .min_w(0.)
            .max_lines(1)
            .help_when_truncated(name),
    );
    col()
        .key(format!("activity-viewport-{call}"))
        .transition(Transition::none())
        .mount_whole()
        .h(ROW)
        .w(0.)
        .min_w(0.)
        .grow(1.)
        .clip_fade(0., 0., 0., 0.)
        .child(item)
}

fn details_bar(s: &Desktop, t: &Timeline, rows_limit: usize) -> El {
    let id = t.call.clone();
    let opened = s.activity.open.contains(&id);
    let detached = opened && s.activity.detached.contains(&id);
    let (seq, name, mark, color) = match headline(&s.activity, t) {
        _ if opened => (0, "执行中".to_owned(), None, COLOR_ACTIVE),
        Some(x) if x.status == Status::Failed => {
            (x.seq, format!("失败 · {}", x.title), Some(&WARN), DANGER)
        }
        Some(x) => (x.seq, x.title.clone(), Some(glyph(x.kind)), COLOR_ACTIVE),
        None => (0, PROCESSING.to_owned(), None, COLOR_ACTIVE),
    };
    let elapsed = clock(t.elapsed);
    let mut container = col()
        .key("activity-live")
        .w_full()
        .radius(RADIUS_FIELD)
        .fill(c(SIDEBAR));
    if opened {
        container = container.child(details(s, t, rows_limit))
    }
    let mut strip = row()
        .h(ROW)
        .w_full()
        .items_center()
        .radius(RADIUS_ROW)
        .fill(c(if opened { COLOR_HOVER } else { SIDEBAR }));
    let mut toggle = row()
        .key("activity-toggle")
        .h(ROW)
        .grow(1.)
        .min_w(0.)
        .px(SPACE_SM)
        .gap(SPACE_SM)
        .role("button")
        .label(format!("{name}，已用时 {elapsed}"))
        .expanded(opened)
        .focusable(true)
        .items_center()
        .radius(RADIUS_ROW)
        .hover(c(if opened { TINT } else { COLOR_HOVER }))
        .on_press(move |s: &mut Desktop| s.activity.toggle(&id));
    if opened {
        toggle = toggle
            .child(label(name, TYPE_UI, WEIGHT_UI, INK))
            .child(space());
    } else {
        toggle = toggle.child(rolling_title(&t.call, seq, &name, mark, color));
    }
    let trailing = row()
        .key("activity-status")
        .items_center()
        .gap(SPACE_SM)
        .child(
            text(elapsed)
                .key("activity-elapsed")
                .font(font(TYPE_NOTE, WEIGHT_NOTE).mono())
                .color(c(SUB))
                .max_lines(1),
        )
        .child(spinner(CONTROL_ICON, COLOR_ACTIVE).key("activity-spinner"));
    if detached {
        let key = format!("activity-list-{}", t.call);
        strip = strip
            .child(toggle)
            .pr(SPACE_SM)
            .gap(SPACE_SM)
            .child(
                row()
                    .key("activity-latest")
                    .role("button")
                    .label("回到最新")
                    .focusable(true)
                    .h(ROW)
                    .items_center()
                    .px(SPACE_SM)
                    .radius(RADIUS_ROW)
                    .hover(c(TINT))
                    .child(label("回到最新", TYPE_NOTE, WEIGHT_NOTE, COLOR_ACTIVE))
                    .on_press(move |_: &mut Desktop, tx: &mut Tx| {
                        tx.scroll_to_bottom_instant(key.clone())
                    }),
            )
            .child(trailing);
    } else {
        strip = strip.child(toggle.child(trailing));
    }
    if let Some(cancel) = queue_ui::cancel_button(s, &t.call, "activity-cancel") {
        strip = strip.child(cancel);
    }
    container.child(strip)
}
pub(super) fn escape(s: &Desktop, root: El) -> El {
    if !s.in_chat() || s.activity.open.is_empty() {
        return root;
    }
    root.key_layer(|s: &mut Desktop, ev: &KeyEvent, _: &mut Tx| {
        if ev.key != Key::Escape || ev.mods != Default::default() {
            return false;
        }
        let current = live(s)
            .map(|t| &t.call)
            .filter(|id| s.activity.open.contains(*id))
            .cloned();
        if let Some(id) = current {
            s.activity.fold(&id);
            true
        } else {
            false
        }
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;
    #[test]
    fn activity_failure_breaks_groups() {
        let mut t = Timeline::new("a".into(), "live".into());
        for i in 1..=120 {
            t.observe(&json!({"type":"commandExecution","id":i.to_string(),"exitCode":if i==60{1}else{0}}),true,i);
        }
        assert_eq!(ranges(&t), vec![0..59, 59..60, 60..120]);
    }

    #[test]
    fn only_live_calls_retain_ui_state_even_on_resume_and_late_end() {
        let mut p = Panel::default();
        for end in [Status::Done, Status::Failed, Status::Stopped] {
            let mut t = Timeline::new("a".into(), "same".into());
            p.update(Arc::new(t.clone()));
            p.open_example("same", true);
            p.detached.insert("same".into());
            t.end(end, 11);
            p.update(Arc::new(t));
            assert!(p.by_session.is_empty());
            assert!(p.open.is_empty() && p.groups.is_empty() && p.detached.is_empty());
        }
        let mut previous = Timeline::new("a".into(), "previous".into());
        p.update(Arc::new(previous.clone()));
        p.open_example("previous", true);
        p.update(Arc::new(Timeline::new("b".into(), "other".into())));
        p.update(Arc::new(Timeline::new("a".into(), "next".into())));
        previous.end(Status::Done, 10);
        p.update(Arc::new(previous));
        assert_eq!(p.by_session.len(), 2);
        assert_eq!(p.by_session["a"].call, "next");
        assert_eq!(p.by_session["b"].call, "other");
        assert!(p.open.is_empty() && p.groups.is_empty());
    }

    #[test]
    fn each_activity_kind_has_its_own_symbol() {
        use Kind::*;
        let kinds = [
            Note, Plan, Read, Search, Edit, Command, Tool, Think, Context,
        ];
        let symbols: HashSet<_> = kinds.iter().map(|k| glyph(*k).body).collect();
        assert_eq!(symbols.len(), kinds.len());
    }
}
