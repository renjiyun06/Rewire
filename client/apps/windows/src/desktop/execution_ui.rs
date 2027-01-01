//! The draft is bound to both a stable session and one registration generation.
use super::*;
use crate::execution::{Executor, Profile, Settings};

#[derive(Clone, Copy, PartialEq)]
pub(super) enum Page {
    Overview,
    Executors,
    Publishers,
    Models,
    Efforts,
}

pub(super) struct Editor {
    pub(super) page: Page,
    id: String,
    binding: String,
    base: Profile,
    draft: Settings,
    publisher: Option<String>,
}
impl Editor {
    fn matches(&self, s: &Desktop) -> bool {
        self.id == s.selected
            && s.binding.as_ref() == Some(&self.binding)
            && s.profile.as_ref() == Some(&self.base)
    }
}
fn title(s: &str) -> String {
    if s == "default" {
        return "默认".into();
    }
    if s == "xhigh" {
        return "XHigh".into();
    }
    if let Some(tail) = s.strip_prefix("gpt-") {
        let mut name = format!("GPT-{tail}");
        if let Some((v, variant)) = tail.split_once('-') {
            name = format!("GPT-{v} {}", title(variant))
        }
        return name;
    }
    let mut name = s.to_string();
    if let Some(c) = name.get_mut(..1) {
        c.make_ascii_uppercase()
    }
    name
}

pub(super) fn open(s: &mut Desktop) {
    if s.archived() {
        return;
    }
    s.menu = None;
    s.usage_open = false;
    if s.working {
        return;
    }
    if s.editor.take().is_some() {
        s.error.clear();
        return;
    }
    if let (Some(base), Some(binding)) = (&s.profile, &s.binding) {
        s.error.clear();
        s.appearance = None;
        s.editor = Some(Editor {
            page: Page::Overview,
            id: s.selected.clone(),
            binding: binding.clone(),
            base: base.clone(),
            draft: base.current.clone(),
            publisher: None,
        });
    }
}
fn cancel(s: &mut Desktop) {
    if !s.working {
        s.editor = None;
        s.error.clear()
    }
}
fn busy(s: &Desktop) -> bool {
    s.pending || s.control.as_ref().is_none_or(|c| c.busy)
}
// Only shorten labels. Configuration and model selection keep the full ID.
fn model_label(kind: Executor, id: &str) -> &str {
    if kind == Executor::OpenCode {
        return id;
    }
    id.strip_prefix("openrouter/").unwrap_or(id)
}
fn short_model(id: &str) -> &str {
    id.rsplit('/').next().unwrap_or(id)
}
fn publisher(id: &str) -> &str {
    id.split_once('/').map_or("其他", |(p, _)| p)
}
fn save(s: &mut Desktop) {
    let Some(e) = &s.editor else { return };
    if s.working
        || !e.matches(s)
        || (e.draft.executor != e.base.current.executor && busy(s))
        || e.draft.validate(&e.base.options).is_err()
    {
        return;
    }
    if e.draft == e.base.current {
        cancel(s);
        return;
    }
    s.working = true;
    s.error.clear();
    s.ctl.request(Action::Configure {
        id: e.id.clone(),
        binding: e.binding.clone(),
        serial: e.base.serial,
        settings: e.draft.clone(),
    })
}

pub(super) fn trigger(s: &Desktop, compact: bool) -> El {
    let Some(p) = &s.profile else {
        if s.binding.is_none() || !locate(&s.groups, &s.selected).is_some_and(|(g, _)| g.ready) {
            return el();
        }
        return label("需更新目标代理", TYPE_NOTE, WEIGHT_NOTE, QUIET)
            .max_lines(1)
            .min_w(0.)
            .shrink()
            .help("更新目标代理至 0.9.0 或更高版本后可设置模型")
            .help_side(rune::Side::Left);
    };
    let cur = &p.current;
    let external = cur.executor != Executor::Codex;
    let model = if external {
        short_model(&cur.model).to_owned()
    } else {
        title(&cur.model)
    };
    let effort = title(&cur.effort);
    let expanded = s.editor.is_some();
    let info = if external {
        format!(
            "{}，模型 {}，思考强度 {effort}",
            cur.executor.name(),
            model_label(cur.executor, &cur.model)
        )
    } else {
        format!(
            "Codex，模型 {model}，思考强度 {effort}，Fast {}",
            if cur.fast { "开" } else { "关" }
        )
    };
    let mut chip = row()
        .key("session-options")
        .min_w(0.)
        .shrink()
        .role("button")
        .has_popup(rune::HasPopup::Dialog)
        .expanded(expanded)
        .focusable(true)
        .label(format!("会话设置，{info}"))
        .cursor(rune::Cursor::Pointer)
        .items_center()
        .gap(SPACE_SM)
        .px(if compact { SPACE_XS } else { SPACE_SM })
        .h(CONTROL_SMALL)
        .radius(RADIUS_FIELD)
        .fill(c(if expanded { COLOR_HOVER } else { SIDEBAR }))
        .hover(c(COLOR_SUBTLE));
    if !expanded {
        chip = chip.help(info).help_side(rune::Side::Bottom);
    }
    let short = if external {
        model.as_str()
    } else {
        model.strip_prefix("GPT-").unwrap_or(&model)
    };
    let shown = if compact && !external {
        short.split_whitespace().next().unwrap_or(short)
    } else {
        short
    };
    // Shorten the model first, then the effort if both are unusually long.
    // Keep the menu arrow and, for Codex, Fast visible even in compact mode.
    let model_group = row()
        .items_center()
        .min_w(0.)
        .shrink()
        .gap(SPACE_XS)
        .child(
            label(shown, TYPE_UI, WEIGHT_SELECTED, BASE_GRAPHITE)
                .key("status-model")
                .max_w(if compact { 70. } else { 152. })
                .min_w(18.)
                .shrink_by(5.)
                .max_lines(1),
        )
        .child(
            label(effort, TYPE_UI, WEIGHT_UI, QUIET)
                .key("status-effort")
                .max_w(if compact { 46. } else { 84. })
                .min_w(24.)
                .shrink()
                .max_lines(1),
        );
    chip = chip.child(model_group);
    let mut tail = row().items_center().gap(SPACE_XS);
    if !external {
        chip = chip.child(
            el().key("status-divider")
                .size(CONTROL_STROKE, 12.)
                .fill(c(COLOR_OUTLINE)),
        );
        tail = tail.child(
            label(
                if cur.fast { "Fast 开" } else { "Fast 关" },
                TYPE_UI,
                if cur.fast { WEIGHT_SELECTED } else { WEIGHT_UI },
                if cur.fast { INK } else { SUB },
            )
            .key("status-fast")
            .max_lines(1),
        );
    }
    chip.child(
        tail.child(icon(if expanded { &CHEVRON_UP } else { &CHEVRON_DOWN }, 14.).color(c(QUIET))),
    )
    .on_press(open)
}

fn choice(
    key: String,
    caption: String,
    selected: bool,
    handler: impl Fn(&mut Desktop, &mut Tx) + 'static,
) -> El {
    let mut item = row()
        .key(key)
        .label(if selected {
            format!("{caption}，已选择")
        } else {
            caption.clone()
        })
        .role("button")
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .w_full()
        .h(CONTROL_SMALL)
        .px(SPACE_SM)
        .items_center()
        .gap(SPACE_SM)
        .radius(RADIUS_ROW)
        .fill(c(if selected { COLOR_ACTIVE_BG } else { WHITE }))
        .hover(c(COLOR_HOVER))
        .child(
            label(
                &caption,
                TYPE_UI,
                if selected { WEIGHT_SELECTED } else { WEIGHT_UI },
                if selected { COLOR_ACTIVE } else { SUB },
            )
            .help_when_truncated(caption)
            .grow(1.)
            .min_w(0.)
            .max_lines(1),
        );
    if selected {
        item = item.child(icon(&CHECK, CONTROL_ICON).color(c(COLOR_ACTIVE)))
    }
    item.on_press(handler)
}
fn row_link(
    key: &'static str,
    glyph: &'static Icon,
    name: &'static str,
    value: String,
    page: Page,
    enabled: bool,
) -> El {
    let row = row()
        .key(key)
        .label(format!("{name}，{value}"))
        .role("button")
        .focusable(enabled)
        .aria_disabled(!enabled)
        .items_center()
        .gap(SPACE_SM)
        .radius(RADIUS_ROW)
        .w_full()
        .h(CONTROL_NORMAL)
        .px(SPACE_SM)
        .hover(c(COLOR_SUBTLE))
        .child(icon(glyph, CONTROL_ICON).color(c(SUB)))
        .child(label(name, TYPE_UI, WEIGHT_CONTROL, INK))
        .child(space())
        .child(
            label(&value, TYPE_UI, WEIGHT_UI, SUB)
                .max_lines(1)
                .shrink()
                .min_w(0.)
                .help_when_truncated(value),
        )
        .child(icon(&CHEVRON_RIGHT, 13.).color(c(QUIET)));
    if !enabled {
        return row;
    }
    row.cursor(rune::Cursor::Pointer)
        .on_press(move |s: &mut Desktop| {
            if !s.working
                && let Some(edit) = &mut s.editor
            {
                edit.page = page;
            }
        })
}

fn fast_switch(enabled: bool, supported: bool) -> El {
    let hint = if !supported {
        "当前模型不支持 Fast"
    } else {
        "回复更快，用量更高"
    };
    let switch = row()
        .key("fast")
        .role("switch")
        .label("Fast")
        .checked(enabled)
        .focusable(supported)
        .aria_disabled(!supported)
        .help(hint)
        .help_side(rune::Side::Left)
        .gap(SPACE_SM)
        .items_center()
        .h(CONTROL_NORMAL)
        .w_full()
        .px(SPACE_SM)
        .radius(RADIUS_ROW)
        .child(icon(&FAST, CONTROL_ICON).color(c(if supported { COLOR_BOLT } else { QUIET })))
        .child(label(
            "Fast",
            TYPE_UI,
            WEIGHT_CONTROL,
            if supported { INK } else { QUIET },
        ))
        .child(space())
        .child(
            row()
                .size(30., 18.)
                .items_center()
                .pl(if enabled { 14. } else { 2. })
                .radius(9.)
                .fill(c(if enabled {
                    COLOR_ACTIVE
                } else if supported {
                    COLOR_OUTLINE
                } else {
                    LINE
                }))
                .child(el().size(14., 14.).radius(7.).fill(c(WHITE))),
        );
    if !supported {
        return switch;
    }
    switch
        .cursor(rune::Cursor::Pointer)
        .hover(c(COLOR_SUBTLE))
        .on_press(|s: &mut Desktop| {
            if !s.working
                && let Some(edit) = &mut s.editor
            {
                edit.draft.fast = !edit.draft.fast
            }
        })
}

pub(super) fn panel(s: &Desktop, e: &Editor) -> El {
    let draft = &e.draft;
    let external = draft.executor != Executor::Codex;
    let switching = draft.executor != e.base.current.executor;
    let has_choice = e.base.options.iter().any(|m| m.executor != draft.executor);
    let is_busy = busy(s);
    let options = || {
        e.base
            .options
            .iter()
            .filter(|m| m.executor == draft.executor)
    };
    let selected_model = options().find(|m| m.id == draft.model);
    let can_fast = selected_model.is_some_and(|m| m.fast);
    let mut pane = col()
        .key("execution-settings")
        .role("dialog")
        .label("执行器与模型")
        .modal(true, cancel)
        .focus_return("session-options")
        .anchored_fit(
            "session-options",
            rune::Side::Bottom,
            rune::Align::Start,
            SPACE_LG,
        )
        .anchored_in("main-panel")
        .anchored_flip_align(false)
        .anchored_margin(CHAT_GUTTER)
        .w(CHAT_PANEL_WIDTH)
        .padding(SPACE_SM)
        .radius(RADIUS_SOFT)
        .border(CONTROL_STROKE, c(LINE))
        .fill(c(WHITE))
        .shadow(4., 18., Color::BLACK.alpha(0.13));
    // Reuse a single floating surface. A selection returns to the overview,
    // with the draft still scoped to this exact session and registration.
    if e.page != Page::Overview {
        let (id, heading) = match e.page {
            Page::Executors => ("executors", "执行器"),
            Page::Publishers => ("publishers", "厂商"),
            Page::Models => ("models", "模型"),
            _ => ("efforts", "思考强度"),
        };
        let mut list = col().w_full();
        let count = if e.page == Page::Executors {
            let mut count = 0;
            for kind in [Executor::Codex, Executor::Pi, Executor::OpenCode] {
                if !e.base.options.iter().any(|m| m.executor == kind) {
                    continue;
                }
                count += 1;
                list = list.child(choice(
                    format!("executor-{kind:?}"),
                    kind.name().into(),
                    draft.executor == kind,
                    move |s, _| {
                        if s.working || busy(s) {
                            return;
                        }
                        if let Some(edit) = &mut s.editor {
                            if edit.draft.executor != kind {
                                edit.publisher = None;
                                edit.draft = if kind == edit.base.current.executor {
                                    edit.base.current.clone()
                                } else {
                                    Settings {
                                        executor: kind,
                                        model: String::new(),
                                        effort: if kind == Executor::OpenCode {
                                            "default"
                                        } else {
                                            "high"
                                        }
                                        .into(),
                                        ..Default::default()
                                    }
                                };
                            }
                            edit.page = if edit.draft.model.is_empty() {
                                if kind != Executor::Codex {
                                    Page::Publishers
                                } else {
                                    Page::Models
                                }
                            } else {
                                Page::Overview
                            };
                        }
                    },
                ));
            }
            count
        } else if e.page == Page::Publishers {
            let vendors = options()
                .map(|m| publisher(&m.id))
                .collect::<std::collections::BTreeSet<_>>();
            for v in &vendors {
                let vendor = v.to_string();
                list = list.child(choice(
                    format!("publisher-{v}"),
                    if *v == "openrouter" && draft.executor == Executor::Pi {
                        "路由".into()
                    } else {
                        title(v)
                    },
                    !draft.model.is_empty() && publisher(&draft.model) == *v,
                    move |s, _| {
                        if !s.working
                            && let Some(edit) = &mut s.editor
                        {
                            edit.publisher = Some(vendor.clone());
                            edit.page = Page::Models;
                        }
                    },
                ));
            }
            vendors.len()
        } else if e.page == Page::Models {
            let mut count = 0;
            for m in
                options().filter(|m| !external || Some(publisher(&m.id)) == e.publisher.as_deref())
            {
                count += 1;
                let target = m.clone();
                list = list.child(choice(
                    format!("model-{}", m.id),
                    if draft.executor == Executor::OpenCode {
                        m.id.split_once('/')
                            .map_or(m.id.as_str(), |(_, id)| id)
                            .into()
                    } else if external {
                        short_model(&m.id).into()
                    } else {
                        title(&m.id)
                    },
                    m.id == draft.model,
                    move |s, _| {
                        if !s.working
                            && let Some(edit) = &mut s.editor
                        {
                            edit.draft.select(&target);
                            edit.page = Page::Overview;
                        }
                    },
                ));
            }
            count
        } else if let Some(m) = selected_model {
            for name in &m.efforts {
                let pick = name.clone();
                list = list.child(choice(
                    format!("effort-{name}"),
                    title(name),
                    *name == draft.effort,
                    move |s, _| {
                        if !s.working
                            && let Some(edit) = &mut s.editor
                        {
                            edit.draft.effort.clone_from(&pick);
                            edit.page = Page::Overview;
                        }
                    },
                ))
            }
            m.efforts.len()
        } else {
            list = list.child(label("请先选择可用模型", TYPE_UI, WEIGHT_UI, QUIET));
            1
        };
        let back = row()
            .key("picker-back")
            .role("button")
            .label("返回会话选项")
            .focusable(true)
            .h(CONTROL_SMALL)
            .w_full()
            .px(SPACE_XS)
            .items_center()
            .gap(SPACE_SM)
            .radius(RADIUS_ROW)
            .cursor(rune::Cursor::Pointer)
            .hover(c(COLOR_SUBTLE))
            .child(icon(&CHEVRON_LEFT, 15.).color(c(SUB)))
            .child(label(heading, TYPE_UI, WEIGHT_CONTROL, INK))
            .child(space())
            .child(label(count.to_string(), TYPE_NOTE, WEIGHT_NOTE, QUIET))
            .on_press(|s: &mut Desktop| {
                if let Some(e) = &mut s.editor {
                    e.page = if e.page == Page::Models && e.draft.executor != Executor::Codex {
                        Page::Publishers
                    } else {
                        Page::Overview
                    }
                }
            });
        return pane
            .h(55. + CONTROL_SMALL * count.clamp(1, 6) as f32)
            .gap(SPACE_XS)
            .child(back)
            .child(line())
            .child(
                col()
                    .key(id)
                    .w_full()
                    .grow(1.)
                    .min_h(0.)
                    .scroll(ScrollSpec {
                        stick_bottom: false,
                    })
                    .child(list),
            );
    }
    let stale = !e.matches(s);
    let valid = (!switching || !is_busy) && draft.validate(&e.base.options).is_ok();
    let mut actions = row().items_center().gap(SPACE_SM).w_full();
    if (e.base.current.executor == Executor::Codex || !is_busy)
        && Settings::default().validate(&e.base.options).is_ok()
    {
        actions = actions.child(
            row()
                .key("restore-options")
                .role("button")
                .label("恢复默认")
                .help("恢复默认")
                .help_side(rune::Side::Right)
                .focusable(true)
                .cursor(rune::Cursor::Pointer)
                .px(SPACE_SM)
                .h(CONTROL_NORMAL)
                .radius(RADIUS_ROW)
                .items_center()
                .hover(c(COLOR_SUBTLE))
                .child(icon(&RESET, CONTROL_ICON).color(c(SUB)))
                .on_press(|s: &mut Desktop| {
                    if !s.working
                        && let Some(edit) = &mut s.editor
                    {
                        edit.draft = Settings::default()
                    }
                }),
        )
    }
    actions = actions
        .child(space())
        .child(button("cancel-options", "取消", false, |s, _| cancel(s)));
    if stale {
        actions = actions.child(button("reload-options", "重新加载", true, |s, _| {
            if !s.working {
                let id = s.selected.clone();
                s.open(&id)
            }
        }));
    } else if !valid || s.working {
        actions = actions.child(label(
            if s.working {
                "保存中…"
            } else {
                "请选择可用配置"
            },
            TYPE_UI,
            WEIGHT_UI,
            QUIET,
        ))
    } else {
        actions = actions.child(button(
            "save-options",
            if switching { "切换" } else { "保存" },
            true,
            |s, _| save(s),
        ));
    }
    let notice = if !s.error.is_empty() {
        Some(s.error.as_str())
    } else if stale {
        Some("连接或设置已变化，请重新加载。")
    } else if switching && is_busy {
        Some("会话空闲后可切换执行器。")
    } else if !valid && !draft.model.is_empty() {
        Some("当前配置不可用，请重新选择。")
    } else {
        None
    };
    // Fit the overview to the rows and the measured height of the notice.
    pane = pane
        .child(row_link(
            "choose-executor",
            &EXECUTOR,
            "执行器",
            draft.executor.name().into(),
            Page::Executors,
            has_choice && !is_busy,
        ))
        .child(row_link(
            "choose-model",
            &MODEL,
            "模型",
            if draft.model.is_empty() {
                "请选择模型".into()
            } else if external {
                model_label(draft.executor, &draft.model).to_owned()
            } else {
                title(&draft.model)
            },
            if external {
                Page::Publishers
            } else {
                Page::Models
            },
            options().next().is_some(),
        ))
        .child(row_link(
            "choose-effort",
            &EFFORT,
            "思考强度",
            title(&draft.effort),
            Page::Efforts,
            selected_model.is_some(),
        ));
    if !external {
        pane = pane.child(fast_switch(draft.fast, can_fast));
    }
    pane = pane
        .child(el().h(SPACE_XS))
        .child(line())
        .child(el().h(SPACE_XS));
    let hint = if has_choice {
        "空闲后可切换执行器，设置下轮生效"
    } else {
        "模型设置将在下次调用时生效"
    };
    if let Some(msg) = notice.or_else(|| is_busy.then_some(hint)) {
        let note = if notice.is_some() {
            label(msg, TYPE_NOTE, WEIGHT_NOTE, DANGER)
        } else {
            label(msg, TYPE_NOTE, WEIGHT_NOTE, QUIET).key("execution-next-call")
        };
        pane = pane
            .child(
                note.w_full()
                    .min_w(0.)
                    .px(SPACE_SM)
                    .wrap()
                    .max_lines(2)
                    .help_when_truncated(msg),
            )
            .child(el().h(SPACE_SM));
    }
    pane.child(actions)
}

#[cfg(test)]
pub(super) fn sample() -> Profile {
    use crate::execution::Model;
    let options = [
        "gpt-6.3-astra",
        "gpt-6.2-astra",
        "gpt-6.2-sol",
        "gpt-6.1-terra",
        "gpt-6.1-sol",
        "gpt-6-astra",
        "gpt-6-sol",
        "gpt-6-luna",
        "gpt-5.6-luna",
    ]
    .into_iter()
    .enumerate()
    .map(|(i, id)| Model {
        executor: Executor::Codex,
        id: id.into(),
        efforts: [
            "low",
            "medium",
            "high",
            "xhigh",
            "max",
            "ultra",
            "persistent",
        ]
        .into_iter()
        .take(if i == 0 {
            7
        } else if i < 7 {
            6
        } else {
            5
        })
        .map(String::from)
        .collect(),
        fast: true,
    })
    .collect();
    Profile {
        current: Settings::default(),
        serial: 0,
        options,
    }
}
