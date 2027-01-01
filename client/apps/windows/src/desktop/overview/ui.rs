use super::*;
use Bucket::*;

impl Bucket {
    fn title(self) -> &'static str {
        match self {
            Active => "进行中",
            Unread => "待看",
            Attention => "需关注",
        }
    }
    fn key(self) -> &'static str {
        match self {
            Active => "active",
            Unread => "unread",
            Attention => "attention",
        }
    }
    fn glyph(self, animate: bool) -> El {
        match self {
            Active if animate => spinner(TYPE_UI, SUB),
            Active => icon(&SPINNER, TYPE_UI).color(c(INK)),
            Unread => el().size(7., 7.).radius(4.).fill(c(INK)),
            Attention => icon(&WARN, TYPE_BODY).color(c(INK)),
        }
    }
}

impl Flags {
    pub(in crate::desktop) fn decorate(self, mut row: El, key: &str) -> El {
        if self.unread {
            row = row.child(
                Unread
                    .glyph(false)
                    .key(format!("{key}-unread"))
                    .help("有新回复待看"),
            );
        }
        if let Some(issue) = self.issue {
            row = row.child(
                Attention
                    .glyph(false)
                    .key(format!("{key}-attention"))
                    .help(issue),
            );
        }
        // The active glyph stays next to the actions even with unread/error marks.
        if self.active {
            let (kind, id) = key.split_once('-').unwrap_or(("row", key));
            row = row.pr(2. * SPACE_XS + TYPE_UI).child(
                Active
                    .glyph(true)
                    .key(format!("{kind}-spinner-{id}"))
                    .pin(
                        None,
                        Some((CHAT_NAV_HEIGHT - TYPE_UI) / 2.),
                        Some(SPACE_XS),
                        None,
                    )
                    .help("正在处理"),
            );
        }
        row
    }
}

fn close(s: &mut Desktop) {
    s.overview.open = false
}

pub(in crate::desktop) fn bar(s: &Desktop, summary: &Summary, width: f32) -> El {
    let buckets = [Active, Unread, Attention];
    let counts = buckets.map(|b| format!("{} {}", b.title(), summary.counts[b as usize]));
    let title = format!("会话概览，{}", counts.join("，"));
    let mut bar = row()
        .key("overview")
        .role("button")
        .label(&title)
        .help(title)
        .focusable(true)
        .press_on_return()
        .cursor(rune::Cursor::Pointer)
        .has_popup(rune::HasPopup::Dialog)
        .expanded(s.overview.open)
        .w_full()
        .h(CHAT_NAV_HEIGHT)
        .items_center()
        .px(SPACE_XS)
        .radius(RADIUS_ROW)
        .fill(c(if s.overview.open { TINT } else { SIDEBAR }))
        .hover(c(COLOR_HOVER))
        .on_press(|s: &mut Desktop, tx: &mut Tx| {
            s.overview.open = !s.overview.open;
            if s.overview.open {
                s.overview.reading.set(false);
                tx.scroll_to_instant("overview-list", 0., 0.);
            }
        });
    let narrow = width < 198. || (width < 230. && summary.counts.iter().any(|&n| n >= 10));
    for b in buckets {
        let n = summary.counts[b as usize];
        let limit = if n > 99 {
            "99+".to_owned()
        } else {
            n.to_string()
        };
        let mut count = row()
            .key(format!("overview-count-{}", b.key()))
            .grow(1.)
            .min_w(0.)
            .center()
            .gap(2.)
            .child(b.glyph(false));
        if !narrow {
            count = count.child(label(b.title(), TYPE_NOTE, WEIGHT_NOTE, SUB).max_lines(1))
        }
        bar = bar.child(count.child(label(limit, TYPE_NOTE, WEIGHT_GROUP, INK)));
    }
    bar
}

fn detail(s: &Desktop, b: Bucket, t: &Session, flags: Flags) -> (String, Option<String>, i64) {
    let notes = s.overview.notes(&t.id);
    let failed = b == Attention;
    let first = notes.iter().find(|n| n.failed == failed);
    let at = notes
        .iter()
        .filter(|n| n.failed == failed)
        .map(|n| n.at)
        .max()
        .unwrap_or_default();
    let status = match b {
        Attention => flags.issue.unwrap_or("需关注").to_owned(),
        Unread => elapsed(at),
        Active if t.waiting > 0 && t.busy => format!("处理中 · 排队 {}", t.waiting),
        Active if t.waiting > 0 => format!("排队 {}", t.waiting),
        Active => "处理中".to_string(),
    };
    (
        status,
        if b == Active {
            None
        } else {
            first.map(|n| n.id.clone())
        },
        at,
    )
}
fn item(
    s: &Desktop,
    b: Bucket,
    g: &Group,
    t: &Session,
    status: String,
    target: Option<String>,
) -> El {
    let (short, full) = path(&s.groups, g, t);
    let id = t.id.clone();
    let key = format!("overview-{}-{id}", b.key());
    let name = label(
        &t.name,
        TYPE_BODY,
        if b == Unread { WEIGHT_GROUP } else { WEIGHT_UI },
        INK,
    )
    .min_w(0.)
    .max_lines(1)
    .grow(1.)
    .help_when_truncated(&t.name);
    let title = row()
        .w_full()
        .items_center()
        .gap(SPACE_SM)
        .child(name)
        .child(label(&status, TYPE_NOTE, WEIGHT_NOTE, SUB).max_lines(1));
    let text = col().grow(1.).min_w(0.).gap(2.).child(title).child(
        label(short, TYPE_NOTE, WEIGHT_NOTE, QUIET)
            .max_lines(1)
            .help(&full),
    );
    let mut line = row()
        .key(key)
        .h(54.)
        .w_full()
        .min_w(0.)
        .radius(RADIUS_ROW)
        .px(SPACE_SM)
        .gap(SPACE_SM)
        .items_center()
        .hover(c(COLOR_HOVER))
        .role("button")
        .focusable(true)
        .press_on_return()
        .cursor(rune::Cursor::Pointer)
        .label(format!("{}，{}，{}", t.name, full, status))
        .child(session_editor::glyph(s, &t.icon, SUB))
        .child(text);
    if s.working {
        line = line.disabled(true).help("等待当前操作完成");
    }
    line.on_press(move |s: &mut Desktop, tx: &mut Tx| {
        if s.working {
            return;
        }
        close(s);
        s.navigate(Destination::Overview(id.clone(), target.clone()), tx);
    })
}

pub(in crate::desktop) fn panel(s: &Desktop, height: f32) -> El {
    let mut list = col().w_full().gap(SPACE_XS);
    let mut rows = 0;
    if s.overview.unavailable {
        list = list.child(label("暂时无法同步已读状态", TYPE_NOTE, WEIGHT_NOTE, SUB).px(SPACE_SM));
        rows += 24;
    }
    for b in [Attention, Unread, Active] {
        let mut entries = vec![];
        for g in &s.groups {
            for t in &g.sessions {
                let flags = s.overview.flags(g, t);
                if flags.has(b) {
                    let (status, target, at) = detail(s, b, t, flags);
                    entries.push((g, t, status, target, at));
                }
            }
        }
        if b != Active {
            entries.sort_by_key(|e| std::cmp::Reverse(e.4));
        }
        if b != Attention {
            list = list.child(line());
        }
        list = list.child(
            row()
                .key(format!("overview-head-{}", b.key()))
                .w_full()
                .h(CONTROL_NORMAL)
                .px(SPACE_SM)
                .gap(SPACE_XS)
                .items_center()
                .child(el().size(16., 16.).center().child(b.glyph(false)))
                .child(label(b.title(), TYPE_UI, WEIGHT_GROUP, INK))
                .child(label(
                    entries.len().to_string(),
                    TYPE_NOTE,
                    WEIGHT_NOTE,
                    SUB,
                )),
        );
        rows += entries.len() * 58;
        for (g, t, status, target, _) in entries {
            let mut tile = item(s, b, g, t, status, target);
            if b == Attention
                && s.selected == t.id
                && s.in_chat()
                && !s.working
                && s.binding.is_some()
                && let Some(request) = s.overview.uncertain.get(&t.id)
            {
                let id = t.id.clone();
                let request = request.clone();
                // A missing acknowledgement is not proof of non-delivery.
                // Clear only the marker the user has just investigated.
                tile = row()
                    .w_full()
                    .items_center()
                    .child(tile.grow(1.).min_w(0.).shrink())
                    .child(
                        row()
                            .key("overview-checked")
                            .role("button")
                            .focusable(true)
                            .press_on_return()
                            .cursor(rune::Cursor::Pointer)
                            .h(CONTROL_NORMAL)
                            .px(SPACE_XS)
                            .radius(RADIUS_ROW)
                            .hover(c(COLOR_HOVER))
                            .items_center()
                            .label("已核对会话记录，移除发送待确认提示")
                            .help("只移除提示，保留草稿，不会重发")
                            .child(label("已核对", TYPE_NOTE, WEIGHT_GROUP, INK))
                            .on_press(move |s: &mut Desktop| {
                                if s.overview.uncertain.get(&id) == Some(&request) {
                                    s.overview.uncertain.remove(&id);
                                }
                            }),
                    );
            }
            list = list.child(tile);
        }
    }
    let title = row()
        .h(CHAT_HEADER)
        .w_full()
        .px(SPACE_SM)
        .items_center()
        .child(label("会话概览", TYPE_TITLE, WEIGHT_TITLE, INK))
        .child(space())
        .child(
            el().key("overview-close")
                .size(CONTROL_SMALL, CONTROL_SMALL)
                .center()
                .role("button")
                .label("关闭会话概览")
                .help("关闭")
                .focusable(true)
                .press_on_return()
                .cursor(rune::Cursor::Pointer)
                .radius(RADIUS_ROW)
                .hover(c(COLOR_HOVER))
                .child(icon(&CLOSE, CONTROL_ICON).color(c(SUB)))
                .on_press(close),
        );
    col()
        .key("overview-panel")
        .role("dialog")
        .label("会话概览")
        .modal(true, close)
        .focus_return("overview")
        .anchored_fit("overview", rune::Side::Right, rune::Align::Start, SPACE_MD)
        .anchored_margin(SPACE_SM)
        .w(340.)
        .h((180. + rows as f32).min(height - TITLEBAR_HEIGHT - 2. * SPACE_SM))
        .border(CONTROL_STROKE, c(LINE))
        .radius(RADIUS_SOFT)
        .fill(c(WHITE))
        .shadow(4., 16., Color::BLACK.alpha(0.12))
        .padding(SPACE_SM)
        .focus_group()
        .child(title)
        .child(
            col()
                .key("overview-list")
                .grow(1.)
                .min_h(0.)
                .w_full()
                .scroll(ScrollSpec {
                    stick_bottom: false,
                })
                .child(list),
        )
}
