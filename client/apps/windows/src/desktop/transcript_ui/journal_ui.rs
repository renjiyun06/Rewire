//! The display follows step start order. Cursors and expandable source events
//! retain the relay's sequence numbers, including across page boundaries.
use super::*;
use crate::{activity::Kind as ActionKind, transcript::Record};
use std::collections::HashSet;

#[derive(Default)]
pub(super) struct Folds {
    closed: HashSet<u64>,
    groups: HashSet<u64>,
    steps: HashSet<u64>,
}

impl Folds {
    pub(super) fn retain(&mut self, rows: &[Arc<Record>]) {
        let (Some(first), Some(last)) = (rows.first(), rows.last()) else {
            return;
        };
        for ids in [&mut self.closed, &mut self.groups, &mut self.steps] {
            ids.retain(|seq| (first.seq..=last.seq).contains(seq));
        }
    }

    pub(super) fn first_anchor(&self, rows: &[Arc<Record>]) -> (String, f32) {
        let call = rows.chunk_by(|a, b| a.call == b.call).next().unwrap();
        let first = &call[0];
        if call.iter().any(|r| self.closed.contains(&r.seq)) {
            return (
                format!("journal-heading-{}", call.last().unwrap().seq),
                SPACE_XS,
            );
        }
        let steps = paired(call);
        let group = steps.chunk_by(together).next().unwrap();
        // A prepend can replace a completion with its earlier start, or
        // add tools to a group. The last completion in the row is stable.
        let key = format!("journal-anchor-{}", group.last().unwrap().end.seq);
        (
            key,
            SPACE_XS
                + if first.call.is_empty() {
                    0.
                } else {
                    CONTROL_SMALL
                },
        )
    }

    fn open(&self, batch: &[Step<'_>]) -> bool {
        batch
            .iter()
            .any(|s| self.groups.contains(&s.start.seq) || self.groups.contains(&s.end.seq))
    }
}

struct Step<'a> {
    start: &'a Record,
    end: &'a Record,
    action: Option<ActionKind>,
}

fn action(kind: &str) -> Option<ActionKind> {
    use ActionKind::*;
    Some(match kind {
        "read" => Read,
        "edit" => Edit,
        "search" => Search,
        "command" => Command,
        "tool" => Tool,
        "think" => Think,
        "note" => Note,
        "plan" => Plan,
        "context" => Context,
        _ => return None,
    })
}

fn paired(rows: &[Arc<Record>]) -> Vec<Step<'_>> {
    let mut active = HashMap::new();
    let mut steps: Vec<Step<'_>> = Vec::new();
    for r in rows {
        if matches!(r.kind.as_str(), "gap" | "end" | "paused") {
            active.clear()
        }
        let action = action(&r.kind);
        if let Some(n) = r.details.step.filter(|n| *n > 0)
            && action.is_some()
            && !r.run.is_empty()
        {
            let id = (&r.run, &r.kind, n);
            if r.status == "running" {
                active.insert(id, steps.len());
            } else if let Some(i) = active.remove(&id) {
                steps[i].end = r;
                continue;
            }
        }
        steps.push(Step {
            start: r,
            end: r,
            action,
        });
    }
    steps
}

fn together(a: &Step<'_>, b: &Step<'_>) -> bool {
    use ActionKind::*;
    matches!(a.action, Some(Read | Search | Edit | Command | Tool))
        && a.action == b.action
        && a.end.run == b.end.run
        && [a, b]
            .iter()
            .all(|s| s.end.status == "done" && !s.end.text.starts_with("延迟补传 · "))
}

fn title(r: &Record) -> &str {
    let mut text = r.text.as_str();
    if let Some(ms) = r.details.duration_ms {
        text = text.strip_suffix(&format!(" · {ms} ms")).unwrap_or(text);
    }
    if (r.details.step.unwrap_or(0) > 0 || r.kind == "end") && r.kind != "note" {
        let suffix = match r.status.as_str() {
            "running" => " · 开始",
            "done" => " · 完成",
            "failed" => " · 失败",
            "stopped" => " · 中断",
            _ => "",
        };
        text = text.strip_suffix(suffix).unwrap_or(text);
    }
    if text.is_empty() { &r.text } else { text }
}

fn time_ms(ms: u64) -> String {
    match ms {
        0..1000 => format!("{ms} ms"),
        1000..60000 => format!("{} 秒", ((ms + 50) / 100) as f64 / 10.),
        _ => format!("{} 分 {} 秒", ms / 60000, ms / 1000 % 60),
    }
}

fn disclosure(key: String, name: &str, open: bool, inset: f32) -> El {
    row()
        .key(key)
        .role("button")
        .label(name)
        .expanded(open)
        .focusable(true)
        .press_on_return()
        .cursor(rune::Cursor::Pointer)
        .w_full()
        .min_w(0.)
        .h(CONTROL_NORMAL)
        .items_center()
        .gap(SPACE_SM)
        .pl(SPACE_SM + inset)
        .pr(SPACE_SM)
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
}
fn arrow(open: bool) -> El {
    icon(if open { &CHEVRON_DOWN } else { &CHEVRON_RIGHT }, TYPE_NOTE).color(c(QUIET))
}
fn name_label(name: &str, color: &str, strong: bool) -> El {
    label(
        name,
        TYPE_UI,
        if strong { WEIGHT_SELECTED } else { WEIGHT_UI },
        color,
    )
    .min_w(0.)
    .max_lines(1)
    .shrink()
    .help_when_truncated(name)
}
fn stamp(line: El, start: &Record, duration: Option<u64>, sum: bool) -> El {
    let mut line = line.child(space());
    if let Some(ms) = duration {
        line = line.child(
            label(time_ms(ms), TYPE_NOTE, WEIGHT_NOTE, SUB).help(if sum {
                "各步骤合计耗时"
            } else {
                "步骤耗时"
            }),
        );
    }
    line.child(
        label(&start.time, TYPE_NOTE, WEIGHT_NOTE, SUB)
            .help(format!("{} {} · #{}", start.date, start.time, start.seq)),
    )
}
fn set(ids: &mut HashSet<u64>, keys: &[u64], on: bool) {
    for &seq in keys {
        if on {
            ids.insert(seq);
        } else {
            ids.remove(&seq);
        }
    }
}

fn operation(
    mut list: El,
    step: &Step<'_>,
    folds: &Folds,
    nested: bool,
    live_run: Option<&str>,
) -> El {
    let (a, r) = (step.start, step.end);
    let seq = a.seq;
    let pair = [seq, r.seq];
    let open = pair.iter().any(|key| folds.steps.contains(key));
    let failed = r.status == "failed" || r.kind == "gap";
    let running = r.status == "running" && r.details.step.unwrap_or(0) > 0;
    let live = running && live_run == Some(r.run.as_str());
    let glyph = step
        .action
        .map(activity_ui::glyph)
        .unwrap_or(match r.kind.as_str() {
            "request" | "rowboat" | "final" => &CHAT,
            "lease" => &EXECUTOR,
            "started" => &PLAY,
            "result" => &CHECK,
            "end" => &STOP,
            "paused" => &PAUSE,
            "gap" => &WARN,
            "transport" => &PULSE,
            _ => &INFO,
        });
    let name = title(r);
    let inset = if nested { SPACE_LG } else { 0. };
    let tone = if failed {
        DANGER
    } else if live {
        COLOR_ACTIVE
    } else {
        QUIET
    };
    let mut line = disclosure(format!("journal-{seq}"), name, open, inset)
        .child(icon(glyph, CONTROL_ICON).color(c(tone)))
        .child(name_label(name, if failed { DANGER } else { INK }, failed))
        .on_press(move |s: &mut Desktop, tx: &mut Tx| {
            tx.keep_on_screen(format!("journal-{seq}"));
            set(&mut s.transcript.folds.steps, &pair, !open)
        });
    let status = if failed {
        line = line
            .fill(c(COLOR_ERROR_BG))
            .child(icon(&WARN, TYPE_NOTE).color(c(DANGER)));
        if r.kind == "gap" { "缺失" } else { "失败" }
    } else if live {
        line = line.child(spinner(TYPE_NOTE, COLOR_ACTIVE).key(format!("journal-live-{seq}")));
        "进行中"
    } else if running {
        "开始"
    } else if r.status == "stopped" {
        "已停止"
    } else {
        ""
    };
    if !status.is_empty() {
        line = line.label(format!("{name} · {status}")).child(label(
            status,
            TYPE_NOTE,
            WEIGHT_GROUP,
            tone,
        ));
    }
    let line = stamp(line, a, r.details.duration_ms, false);
    list = list.child(if nested {
        line
    } else {
        anchored_line(line, r.seq)
    });
    if open {
        let mut log = col()
            .w_full()
            .px(SPACE_MD)
            .py(SPACE_SM)
            .gap(SPACE_XS)
            .fill(c(COLOR_SUBTLE))
            .radius(RADIUS_ROW);
        if let Some(n) = r.details.step.filter(|n| *n > 0) {
            log = log.child(label(format!("步骤 {n}"), TYPE_NOTE, WEIGHT_NOTE, SUB));
        }
        for record in std::iter::once(a).chain((a.seq != r.seq).then_some(r)) {
            log = log.child(
                row()
                    .w_full()
                    .gap(SPACE_SM)
                    .child(label(
                        format!("#{}  {}", record.seq, record.time),
                        TYPE_NOTE,
                        WEIGHT_NOTE,
                        SUB,
                    ))
                    .child(
                        label(&record.text, TYPE_NOTE, WEIGHT_UI, INK)
                            .key(format!("journal-event-{}", record.seq))
                            .min_w(0.)
                            .grow(1.)
                            .wrap(),
                    ),
            );
        }
        list = list.child(col().w_full().pl(inset + SPACE_LG).child(log));
    }
    list
}

fn anchored_line(line: El, seq: u64) -> El {
    col()
        .key(format!("journal-anchor-{seq}"))
        .w_full()
        .child(line)
}

fn batch(mut list: El, steps: &[Step<'_>], folds: &Folds, live_run: Option<&str>) -> El {
    let first = steps[0].start;
    let seq = first.seq;
    let kind = steps[0].action.unwrap();
    let open = folds.open(steps);
    let same = title(steps[0].end);
    let count = steps.len();
    let caption = if steps.iter().all(|s| title(s.end) == same) {
        same
    } else {
        activity_ui::group_title(kind)
    };
    let name = format!("{caption} {count} 次");
    let duration = steps
        .iter()
        .try_fold(0_u64, |ms, s| ms.checked_add(s.end.details.duration_ms?));
    let ids: Vec<_> = steps
        .iter()
        .flat_map(|s| [s.start.seq, s.end.seq])
        .collect();
    let line = disclosure(format!("journal-batch-{seq}"), &name, open, 0.)
        .child(icon(activity_ui::glyph(kind), CONTROL_ICON).color(c(QUIET)))
        .child(name_label(caption, INK, true))
        .child(
            label(format!("{count} 次"), TYPE_NOTE, WEIGHT_NOTE, SUB)
                .px(SPACE_XS)
                .radius(RADIUS_ROW)
                .fill(c(COLOR_SUBTLE)),
        )
        .child(arrow(open))
        .on_press(move |s: &mut Desktop, tx: &mut Tx| {
            tx.keep_on_screen(format!("journal-batch-{seq}"));
            set(&mut s.transcript.folds.groups, &ids, !open)
        });
    list = list.child(anchored_line(
        stamp(line, first, duration, true),
        steps.last().unwrap().end.seq,
    ));
    if open {
        for step in steps {
            list = operation(list, step, folds, true, live_run);
        }
    }
    list
}

pub(super) fn list(rows: &[Arc<Record>], folds: &Folds) -> El {
    let mut list = col().w_full().px(SPACE_MD).py(SPACE_XS);
    let tail = rows
        .last()
        .filter(|r| !matches!(r.kind.as_str(), "gap" | "end" | "paused"));
    for call in rows.chunk_by(|a, b| a.call == b.call) {
        let first = &call[0];
        if !first.call.is_empty() {
            let seq = first.seq;
            let open = !call.iter().any(|r| folds.closed.contains(&r.seq));
            let name = format!("调用  {}", first.call);
            let ids: Vec<_> = call.iter().map(|r| r.seq).collect();
            let heading = disclosure(format!("journal-call-{seq}"), &name, open, 0.)
                .h(CONTROL_SMALL)
                .fill(c(COLOR_SUBTLE))
                .child(arrow(open))
                .child(
                    label(&name, TYPE_NOTE, WEIGHT_GROUP, SUB)
                        .min_w(0.)
                        .grow(1.)
                        .max_lines(1)
                        .help_when_truncated(&name),
                )
                .child(label(&first.date, TYPE_NOTE, WEIGHT_NOTE, SUB))
                .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                    tx.keep_on_screen(format!("journal-call-{seq}"));
                    set(&mut s.transcript.folds.closed, &ids, open)
                });
            list = list.child(
                col()
                    .w_full()
                    .key(format!("journal-heading-{}", call.last().unwrap().seq))
                    .child(heading),
            );
            if !open {
                continue;
            }
        }
        let live_run = tail
            .filter(|r| r.call == first.call)
            .map(|r| r.run.as_str());
        let steps = paired(call);
        for group in steps.chunk_by(together) {
            list = if group.len() == 1 {
                operation(list, &group[0], folds, false, live_run)
            } else {
                batch(list, group, folds, live_run)
            };
        }
    }
    list
}
