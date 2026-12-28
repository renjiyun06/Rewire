use super::*;
use rune::Key;

fn badge(count: u64) -> El {
    row()
        .min_w(18.)
        .h(18.)
        .px(SPACE_XS)
        .center()
        .radius(9.)
        .fill(c(INK))
        .child(label(
            if count > 99 {
                "99+".to_owned()
            } else {
                count.to_string()
            },
            TYPE_NOTE,
            WEIGHT_GROUP,
            WHITE,
        ))
}
fn nav(key: impl Into<String>, hint: &str) -> El {
    row()
        .key(key.into())
        .role("button")
        .label(hint)
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .min_w(0.)
        .h(CHAT_NAV_HEIGHT)
        .radius(RADIUS_ROW)
        .items_center()
}
pub(in crate::desktop) fn section(s: &Desktop, width: f32, owner: bool) -> El {
    let d = &s.direct;
    let inbox = &d.inbox;
    let folded = owner && s.folders.folded.contains(SECTION);
    let unread = inbox.threads.iter().map(|t| t.unread).sum::<u64>();
    let mut title = if owner {
        nav(
            "dm-fold",
            if folded {
                "展开聊天"
            } else {
                "收起聊天"
            },
        )
        .expanded(!folded)
        .child(folders::arrow(!folded))
        .on_press(|s: &mut Desktop| s.folders.toggle_section(SECTION))
    } else {
        row().pl(SPACE_SM).h(CHAT_NAV_HEIGHT).items_center()
    }
    .grow(1.)
    .child(icon(&CHAT, CONTROL_ICON).color(c(SUB)))
    .child(el().w(SPACE_SM))
    .child(label("聊天", TYPE_UI, WEIGHT_GROUP, INK));
    if unread > 0 && folded {
        title = title.child(el().w(SPACE_SM)).child(badge(unread))
    }
    let new = inbox.writable && !inbox.contacts.is_empty();
    let mut block = col().key("dm-section").w_full();
    let head = row()
        .w_full()
        .pr(SPACE_XS)
        .items_center()
        .radius(RADIUS_ROW)
        .group_fill(c(COLOR_HOVER))
        .child(title)
        .child(
            nav("dm-new", "发起聊天")
                .size(CONTROL_SMALL, CONTROL_SMALL)
                .center()
                .has_popup(rune::HasPopup::Dialog)
                .help(if new {
                    "发起聊天"
                } else if !inbox.writable {
                    "当前设备仅可查看"
                } else {
                    "暂无其他用户"
                })
                .disabled(!new)
                .hover_brightness(0.65)
                .child(icon(&ADD, CONTROL_ICON).color(c(if new { SUB } else { QUIET })))
                .on_press(start_dialog),
        );
    block = block.child(row().w_full().hover_group_pointer().child(head));
    if !folded {
        let mut items = col().w_full();
        for t in &inbox.threads {
            let id = t.id.clone();
            let selected = d.feed.id == id;
            let hint = if t.subject.is_empty() {
                t.peer.clone()
            } else {
                format!("{} · {}", t.subject, t.peer)
            };
            let draft = !selected
                && d.drafts
                    .get(&id)
                    .is_some_and(|v| !v.edit.text.trim().is_empty());
            let mut row_item = nav(format!("dm-row-{id}"), &hint)
                .w_full()
                .pl(folders::ICON_INSET)
                .pr(SPACE_SM)
                .gap(SPACE_SM)
                .fill(c(if selected { CHAT_NAV_FILL } else { SIDEBAR }))
                .hover(c(if selected { CHAT_NAV_FILL } else { COLOR_HOVER }))
                .help(&hint)
                .child(
                    row()
                        .size(CONTROL_ICON, CONTROL_ICON)
                        .radius(8.)
                        .center()
                        .fill(c(WHITE))
                        .child(label(
                            t.peer.chars().take(1).collect::<String>().to_uppercase(),
                            TYPE_NOTE,
                            WEIGHT_GROUP,
                            SUB,
                        )),
                )
                .child(
                    label(
                        t.caption(),
                        TYPE_UI,
                        if selected { WEIGHT_SELECTED } else { WEIGHT_UI },
                        if selected { INK } else { SUB },
                    )
                    .grow(1.)
                    .min_w(0.)
                    .max_lines(1),
                );
            if !t.subject.is_empty() && width >= 188. && (!draft || t.unread == 0) {
                row_item = row_item.child(
                    label(&t.peer, TYPE_NOTE, WEIGHT_NOTE, QUIET)
                        .max_w((width * 0.23).min(80.))
                        .max_lines(1),
                );
            }
            if draft {
                row_item = row_item.child(label("草稿", TYPE_NOTE, WEIGHT_NOTE, QUIET))
            }
            if t.unread > 0 {
                row_item = row_item.child(badge(t.unread))
            }
            items = items.child(
                row_item.on_press(move |s: &mut Desktop, tx: &mut Tx| select(s, tx, id.clone())),
            );
        }
        if inbox.threads.is_empty() && new {
            let hint = if inbox.contacts.len() == 1 {
                format!("和 {} 聊天", inbox.contacts[0])
            } else {
                "发起聊天".to_owned()
            };
            items = items.child(
                nav("dm-first", &hint)
                    .w_full()
                    .pl(CHAT_NAV_INDENT)
                    .hover(c(COLOR_HOVER))
                    .child(
                        label(hint, TYPE_UI, WEIGHT_UI, SUB)
                            .max_lines(1)
                            .min_w(0.)
                            .shrink(),
                    )
                    .on_press(start_dialog),
            );
        }
        let scroll = col()
            .w_full()
            .key("dm-threads")
            .scroll(ScrollSpec {
                stick_bottom: false,
            })
            .child(items);
        block = if owner {
            block.child(scroll.max_h(CHAT_NAV_HEIGHT * 4.))
        } else {
            block.grow(1.).min_h(0.).child(scroll.grow(1.).min_h(0.))
        };
    }
    if let Some(note) = d.issue.or_else(|| {
        (!inbox.revision.is_empty() && inbox.contacts.is_empty()).then_some("暂无其他用户")
    }) {
        block = block.child(
            label(note, TYPE_NOTE, WEIGHT_NOTE, QUIET)
                .px(SPACE_SM)
                .wrap(),
        )
    }
    block
}

pub(in crate::desktop) fn header(thread: &Thread, top: El) -> El {
    let mut top = top.gap(SPACE_MD).child(
        label(thread.caption(), TYPE_TITLE, WEIGHT_TITLE, INK)
            .max_lines(1)
            .min_w(0.)
            .shrink()
            .help_when_truncated(thread.caption()),
    );
    if !thread.subject.is_empty() {
        top = top.child(label("·", TYPE_UI, WEIGHT_UI, QUIET)).child(
            label(&thread.peer, TYPE_UI, WEIGHT_UI, SUB)
                .max_w(180.)
                .max_lines(1)
                .help_when_truncated(&thread.peer),
        );
    }
    col().w_full().px(CHAT_GUTTER).child(top).child(line())
}

pub(in crate::desktop) fn member(s: &Desktop, cx: &mut Cx<Desktop>, name: &str) -> El {
    let d = &s.direct;
    let width = SIDEBAR_WIDTH;
    let rail = col()
        .w(width)
        .h_full()
        .px(CHAT_NAV_INSET)
        .gap(SPACE_SM)
        .pb(SPACE_SM)
        .child(
            row()
                .items_center()
                .px(SPACE_SM)
                .h(CHAT_HEADER)
                .gap(BRAND_GAP)
                .child(s.logo.view(SPACE_XXL, cx.env().scale))
                .child(s.logo.wordmark()),
        )
        .child(section(s, width, false))
        .child(
            row()
                .w_full()
                .px(SPACE_SM)
                .items_center()
                .gap(SPACE_SM)
                .child(
                    label(name, TYPE_UI, WEIGHT_GROUP, SUB)
                        .grow(1.)
                        .min_w(0.)
                        .max_lines(1)
                        .help_when_truncated(name),
                )
                .child(
                    nav("member-logout", "退出登录")
                        .help("退出登录")
                        .size(CONTROL_SMALL, CONTROL_SMALL)
                        .center()
                        .hover(c(COLOR_HOVER))
                        .child(icon(login::SIGN_OUT, CONTROL_ICON).color(c(SUB)))
                        .on_press(login::logout),
                ),
        );
    let panel = col()
        .grow(1.)
        .min_w(0.)
        .h_full()
        .fill(c(WHITE))
        .corners([RADIUS_SOFT, 0., 0., 0.]);
    let panel = if let Some(t) = d.current() {
        panel
            .child(header(t, row().h(CHAT_HEADER).w_full().items_center()))
            .child(body(s, t, cx.window_focused()))
    } else {
        let note = if d.issue.is_some() {
            "正在重新连接…"
        } else if d.inbox.revision.is_empty() {
            "正在读取聊天…"
        } else if d.inbox.contacts.is_empty() {
            "暂无其他用户"
        } else if d.inbox.threads.is_empty() {
            "开始聊天"
        } else {
            "从左侧选择聊天"
        };
        let mut empty = panel
            .center()
            .gap(SPACE_MD)
            .child(s.logo.view(SPACE_SECTION, cx.env().scale))
            .child(label(note, TYPE_TITLE, WEIGHT_TITLE, INK));
        if d.inbox.writable && !d.inbox.contacts.is_empty() {
            empty = empty.child(button("dm-welcome", "发起聊天", true, start_dialog))
        }
        empty
    };
    let root = col()
        .key("dm-workspace")
        .w_full()
        .h_full()
        .fill(c(SIDEBAR))
        .child(row().w_full().h(TITLEBAR_HEIGHT).window_drag())
        .child(row().w_full().grow(1.).min_h(0.).child(rail).child(panel));
    if let Some(form) = dialog(s) {
        root.child(form)
    } else {
        root
    }
}

pub(in crate::desktop) fn body(s: &Desktop, t: &Thread, focused: bool) -> El {
    let d = &s.direct;
    d.focused.set(focused);
    let feed = &d.feed;
    let draft = d.draft();
    let id = &t.id;
    let mut messages = col().gap(SPACE_LG).w_full().py(SPACE_MD);
    if feed.first() > 1 {
        messages = messages.child(
            row().w_full().center().child(
                button("dm-older", "查看更早的消息", false, |s, _| {
                    fetch(s, true)
                })
                .disabled(feed.fetching),
            ),
        );
    }
    for msg in &feed.lines {
        let key = format!("dm-line-{id}-{}", msg.number);
        let mine = Some(msg.author.as_str()) == s.login.name();
        let stamp = chrono::DateTime::from_timestamp(msg.time, 0).map(|dt| {
            dt.with_timezone(&chrono::Local)
                .format("%m/%d %H:%M")
                .to_string()
        });
        let content = message_text(&msg.text);
        let content = if mine {
            user_bubble(content)
        } else {
            content.w_full()
        };
        messages = messages.child(stamped_message(key, content, stamp.as_deref(), mine));
    }
    let feed_key = format!("dm-feed-{id}");
    let mut history = col().key(feed_key.clone()).w_full().grow(1.).min_h(0.);
    history = if feed.lines.is_empty() {
        history.center().child(label(
            if t.count == 0 {
                "还没有消息"
            } else {
                "正在读取消息…"
            },
            TYPE_UI,
            WEIGHT_UI,
            QUIET,
        ))
    } else {
        history
            .scroll(ScrollSpec { stick_bottom: true })
            .on_scroll_tail_gap_if(38., |s: &mut Desktop, far| {
                let old = s.direct.feed.far;
                s.direct.feed.far = far;
                old != far
            })
            .child(messages)
    };
    let mut stack = col()
        .w_full()
        .max_w(CHAT_COLUMN)
        .grow(1.)
        .min_h(0.)
        .gap(SPACE_SM)
        .child(history);
    if feed.far {
        stack = stack.child(row().w_full().center().child(button(
            "dm-latest",
            if t.unread > 0 {
                "查看新消息"
            } else {
                "回到最新"
            },
            false,
            move |_, tx| tx.scroll_to_bottom_instant(feed_key.clone()),
        )));
    }
    let too_long = draft.edit.text.chars().count() > 8000;
    let notice = feed.issue.or(draft.issue).or(if !d.inbox.writable {
        Some("当前设备仅可查看")
    } else if too_long {
        Some("这条消息超过 8000 字，请拆分发送。")
    } else if draft.sending {
        Some("正在发送…")
    } else {
        None
    });
    if let Some(message) = notice {
        stack = stack.child(
            label(
                message,
                TYPE_UI,
                WEIGHT_UI,
                if feed.issue.is_some() || draft.issue.is_some() || too_long {
                    DANGER
                } else {
                    SUB
                },
            )
            .wrap(),
        );
    }
    let (edit, submit, click) = (id.clone(), id.clone(), id.clone());
    let input = text_input(&draft.edit, font(TYPE_BODY, WEIGHT_BODY))
        .key(format!("dm-text-{id}"))
        .w_full()
        .min_h(LEADING_BODY)
        .color(c(INK))
        .caret_color(c(INK))
        .selection_color(c(COLOR_SELECTION))
        .label(format!("发给 {} 的消息", t.peer))
        .placeholder(format!("写给 {}…", t.peer), c(QUIET))
        .wrap()
        .disabled(!d.inbox.writable)
        .on_edit(move |s: &mut Desktop| &mut s.direct.drafts.entry(edit.clone()).or_default().edit)
        .on_submit(move |s: &mut Desktop, _: &mut Tx| send(s, &submit));
    let ready = d.ready();
    let submit = nav("dm-send", "发送")
        .size(CONTROL_NORMAL, CONTROL_NORMAL)
        .center()
        .radius(CONTROL_NORMAL / 2.)
        .fill(c(if ready { ACTION } else { COLOR_HOVER }))
        .help("发送")
        .help_keys(["Enter"])
        .child(icon(&SEND, CONTROL_ICON).color(c(if ready { WHITE } else { QUIET })))
        .disabled(!ready)
        .on_press(move |s: &mut Desktop, tx: &mut Tx| {
            send(s, &click);
            tx.focus(format!("dm-text-{click}"), false)
        });
    let editor = col()
        .w_full()
        .min_h(CHAT_COMPOSER_MIN)
        .px(CHAT_COMPOSER_PAD_X)
        .pt(SPACE_MD)
        .pb(CHAT_COMPOSER_PAD_Y)
        .gap(CHAT_COMPOSER_GAP)
        .radius(CHAT_INPUT_RADIUS)
        .border(CONTROL_STROKE, c(CHAT_INPUT_BORDER))
        .fill(c(WHITE))
        .shadow(1., 4., Color::BLACK.alpha(0.045))
        .child(
            col()
                .w_full()
                .key(format!("dm-field-{id}"))
                .px(SPACE_SM)
                .max_h(LEADING_BODY + CHAT_COMPOSER_MAX - CHAT_COMPOSER_MIN)
                .scroll(ScrollSpec {
                    stick_bottom: false,
                })
                .child(input),
        )
        .child(row().w_full().items_center().child(space()).child(submit));
    col()
        .key("dm-pane")
        .w_full()
        .grow(1.)
        .min_h(0.)
        .px(CHAT_GUTTER)
        .pt(SPACE_SM)
        .pb(SPACE_MD)
        .items_center()
        .child(stack.child(editor))
}

fn choose(s: &mut Desktop, index: usize, tx: &mut Tx) {
    let d = &mut s.direct;
    if let Some(form) = &mut d.dialog
        && !form.sending
        && let Some(peer) = d.inbox.contacts.get(index)
    {
        form.peer = peer.clone();
        form.options = false;
        form.highlight = index;
        form.issue = None;
        tx.focus("dm-subject", false);
    }
}
fn picker_key(s: &mut Desktop, ev: &rune::KeyEvent, tx: &mut Tx) -> bool {
    let d = &mut s.direct;
    let Some(form) = &mut d.dialog else {
        return false;
    };
    let n = d.inbox.contacts.len();
    if n == 0 || form.sending || ev.mods != Default::default() {
        return false;
    }
    let i = form.highlight;
    match ev.key {
        Key::Down => form.highlight = if form.options { (i + 1) % n } else { i },
        Key::Up => form.highlight = if form.options { (i + n - 1) % n } else { i },
        Key::Home => form.highlight = 0,
        Key::End => form.highlight = n - 1,
        Key::Enter if form.options => {
            choose(s, i, tx);
            return true;
        }
        Key::Escape if form.options => {
            form.options = false;
            return true;
        }
        _ => return false,
    }
    form.options = true;
    tx.scroll_into_view(format!("dm-option-{}", form.highlight));
    true
}
pub(in crate::desktop) fn dialog(s: &Desktop) -> Option<El> {
    let d = &s.direct;
    let form = d.dialog.as_ref()?;
    let sending = form.sending;
    let has_peer = !form.peer.is_empty();
    let valid =
        has_peer && !sending && d.inbox.writable && form.subject.text.trim().chars().count() <= 64;
    let prompt = if has_peer {
        form.peer.as_str()
    } else {
        "选择用户"
    };
    let selector = nav("dm-peer", "和谁聊")
        .w_full()
        .h(38.)
        .border(CONTROL_STROKE, c(CHAT_INPUT_BORDER))
        .px(SPACE_MD)
        .gap(SPACE_SM)
        .expanded(form.options)
        .disabled(sending)
        .child(
            label(
                prompt,
                TYPE_UI,
                WEIGHT_UI,
                if has_peer { INK } else { QUIET },
            )
            .max_lines(1)
            .grow(1.)
            .min_w(0.),
        )
        .child(
            icon(
                if form.options {
                    &CHEVRON_UP
                } else {
                    &CHEVRON_DOWN
                },
                14.,
            )
            .color(c(SUB)),
        )
        .on_key_preview(picker_key)
        .on_press(|s: &mut Desktop, tx: &mut Tx| {
            if let Some(form) = &mut s.direct.dialog {
                form.options = !form.options;
                tx.focus("dm-peer", false);
                if form.options {
                    tx.scroll_into_view(format!("dm-option-{}", form.highlight));
                }
            }
        });
    let mut fields = col()
        .w_full()
        .gap(SPACE_SM)
        .child(label("和谁聊", TYPE_UI, WEIGHT_GROUP, SUB))
        .child(selector);
    if form.options {
        let mut list = col().w_full().padding(SPACE_XS);
        for (i, name) in d.inbox.contacts.iter().enumerate() {
            let mut item = nav(format!("dm-option-{i}"), name)
                .px(SPACE_SM)
                .w_full()
                .fill(c(if *name == form.peer {
                    TINT
                } else if i == form.highlight {
                    COLOR_HOVER
                } else {
                    WHITE
                }))
                .hover(c(COLOR_HOVER))
                .child(
                    label(name, TYPE_UI, WEIGHT_UI, INK)
                        .min_w(0.)
                        .grow(1.)
                        .max_lines(1),
                );
            if *name == form.peer {
                item = item.child(icon(&CHECK, CONTROL_ICON).color(c(INK)))
            }
            list = list.child(item.on_press(move |s: &mut Desktop, tx: &mut Tx| choose(s, i, tx)));
        }
        fields = fields.child(
            col()
                .key("dm-choices")
                .w_full()
                .max_h(136.)
                .fill(c(WHITE))
                .radius(RADIUS_ROW)
                .border(CONTROL_STROKE, c(LINE))
                .scroll(ScrollSpec {
                    stick_bottom: false,
                })
                .child(list),
        );
    }
    let subject = text_input(&form.subject, font(TYPE_UI, WEIGHT_UI))
        .single_line()
        .key("dm-subject")
        .label("主题（选填）")
        .placeholder("留空时显示对方的用户名", c(QUIET))
        .color(c(INK))
        .selection_color(c(COLOR_SELECTION))
        .caret_color(c(INK))
        .w_full()
        .disabled(sending)
        .on_edit(|s: &mut Desktop| &mut s.direct.dialog.as_mut().unwrap().subject)
        .on_submit(create);
    fields = fields
        .child(el().h(SPACE_XS))
        .child(label("主题（选填）", TYPE_UI, WEIGHT_GROUP, SUB))
        .child(
            row()
                .w_full()
                .h(38.)
                .items_center()
                .px(SPACE_MD)
                .radius(RADIUS_ROW)
                .border(CONTROL_STROKE, c(CHAT_INPUT_BORDER))
                .child(subject),
        );
    if let Some(msg) = form
        .issue
        .or((form.subject.text.trim().chars().count() > 64).then_some("主题最多 64 个字。"))
    {
        fields = fields.child(label(msg, TYPE_NOTE, WEIGHT_NOTE, DANGER).wrap())
    }
    let card = col()
        .w(368.)
        .padding(SPACE_LG)
        .gap(SPACE_LG)
        .fill(c(WHITE))
        .radius(RADIUS_SOFT)
        .shadow(4., 24., Color::BLACK.alpha(0.14))
        .child(label("发起聊天", TYPE_TITLE, WEIGHT_TITLE, INK))
        .child(fields)
        .child(
            row()
                .w_full()
                .gap(SPACE_SM)
                .items_center()
                .child(space())
                .child(
                    button("dm-cancel", "取消", false, |s, _| s.direct.dialog = None)
                        .disabled(sending),
                )
                .child(
                    button(
                        "dm-start",
                        if sending {
                            "正在创建…"
                        } else {
                            "开始聊天"
                        },
                        true,
                        create,
                    )
                    .disabled(!valid)
                    .opacity(if valid { 1. } else { 0.48 }),
                ),
        );
    Some(
        col()
            .key("dm-dialog")
            .role("dialog")
            .label("发起聊天")
            .pin(Some(0.), Some(0.), Some(0.), Some(0.))
            .center()
            .fill(Color::BLACK.alpha(0.13))
            .modal(true, cancel)
            .focus_return("dm-new")
            .child(card),
    )
}
