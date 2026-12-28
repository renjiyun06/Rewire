//! Compact window commands. The controls stay in the same place with the rail closed.
use super::*;
use rune::{Key, KeyEvent};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub(super) enum Menu {
    Session,
    View,
    Help,
}

impl Menu {
    const TABS: [Self; 3] = [Self::Session, Self::View, Self::Help];
    fn key(self) -> &'static str {
        match self {
            Self::Session => "menu-session",
            Self::View => "menu-view",
            Self::Help => "menu-help",
        }
    }
    fn name(self) -> &'static str {
        match self {
            Self::Session => "会话",
            Self::View => "视图",
            Self::Help => "帮助",
        }
    }
    fn step(self, forward: bool) -> Self {
        let tabs = Self::TABS;
        tabs[(self as usize + if forward { 1 } else { tabs.len() - 1 }) % tabs.len()]
    }
}

pub(super) fn toggle_sidebar(s: &mut Desktop) {
    s.menu = None;
    s.archive.menu = None;
    s.sidebar_collapsed = !s.sidebar_collapsed;
}

pub(super) fn bar(s: &Desktop) -> El {
    let mut bar = row()
        .key("menubar")
        .role("menubar")
        .label("应用菜单")
        .focus_group()
        .focus_group_axis(rune::FocusGroupAxis::Horizontal)
        .pl(MENU_INSET)
        .modal_exempt(s.menu.is_some());
    for tab in Menu::TABS {
        let active = s.menu == Some(tab);
        // The padding and the rest of the strip still belong to the native drag zone.
        let item = row()
            .key(tab.key())
            .role("menuitem")
            .label(tab.name())
            .has_popup(if tab == Menu::Help {
                rune::HasPopup::Dialog
            } else {
                rune::HasPopup::Menu
            })
            .expanded(active)
            .focusable(true)
            .no_window_drag()
            .size(MENU_WIDTH, CONTROL_SMALL)
            .center()
            .radius(RADIUS_ROW)
            .fill(c(if active { TINT } else { SIDEBAR }))
            .hover(c(if active { TINT } else { COLOR_HOVER }))
            .child(label(
                tab.name(),
                TYPE_MENU,
                WEIGHT_MENU,
                if active { INK } else { BASE_GRAPHITE },
            ))
            .on_press(move |s: &mut Desktop| s.menu = (!active).then_some(tab))
            .on_key(move |s: &mut Desktop, event: &KeyEvent, _| {
                if event.key == Key::Down && event.mods == Default::default() {
                    s.menu = Some(tab);
                    true
                } else {
                    false
                }
            });
        bar = bar.child(item);
    }
    bar
}

pub(super) fn command(
    key: &'static str,
    glyph: &'static Icon,
    title: &'static str,
    enabled: bool,
    run: impl Fn(&mut Desktop, &mut Tx) + 'static,
) -> El {
    let ink = if enabled {
        COLOR_READING
    } else {
        COLOR_SOFT_ICON
    };
    let item = row()
        .key(key)
        .label(title)
        .role("menuitem")
        .focusable(enabled)
        .aria_disabled(!enabled)
        .w_full()
        .h(MENU_ROW)
        .items_center()
        .px(SPACE_SM)
        .gap(SPACE_SM)
        .radius(RADIUS_ROW)
        .child(icon(glyph, CONTROL_ICON).color(c(if enabled { SUB } else { ink })))
        .child(label(title, TYPE_UI, WEIGHT_CONTROL, ink));
    if !enabled {
        return item;
    }
    item.focus_highlight(c(COLOR_HOVER))
        .on_press(move |s: &mut Desktop, tx: &mut Tx| {
            s.menu = None;
            run(s, tx);
        })
}

fn tips(mut panel: El) -> El {
    panel = panel
        .px(SPACE_MD)
        .py(SPACE_SM)
        .child(
            row()
                .w_full()
                .items_center()
                .h(CONTROL_SMALL)
                .child(label("Rewire", TYPE_UI, WEIGHT_GROUP, INK))
                .child(space())
                .child(label(format!("v{VERSION}"), TYPE_NOTE, WEIGHT_NOTE, QUIET)),
        )
        .child(line());
    for (hint, key) in [
        ("发送消息", "Enter"),
        ("插入换行", "Shift + Enter"),
        ("关闭菜单", "Esc"),
    ] {
        panel = panel.child(
            row()
                .w_full()
                .items_center()
                .h(CONTROL_SMALL)
                .child(label(hint, TYPE_UI, WEIGHT_UI, COLOR_READING))
                .child(space())
                .child(label(key, TYPE_NOTE, WEIGHT_NOTE, SUB)),
        );
    }
    panel
}

pub(super) fn panel(s: &Desktop, tab: Menu) -> El {
    let help = tab == Menu::Help;
    let panel = col()
        .key(format!("{}-panel", tab.key()))
        .label(tab.name())
        .role(if help { "dialog" } else { "menu" })
        .modal(true, |s: &mut Desktop| s.menu = None)
        .focus_return(tab.key())
        .anchored_fit(tab.key(), rune::Side::Bottom, rune::Align::Start, SPACE_XS)
        .anchored_margin(SPACE_SM)
        .w(if help { MENU_HELP } else { MENU_PANEL })
        .border(CONTROL_STROKE, c(LINE))
        .fill(c(WHITE))
        .radius(RADIUS_FIELD)
        .shadow(4., 16., Color::BLACK.alpha(0.12))
        .key_layer(move |s: &mut Desktop, ev: &KeyEvent, _: &mut Tx| {
            if ev.mods != Default::default() || !matches!(ev.key, Key::Left | Key::Right) {
                return false;
            }
            s.menu = Some(tab.step(ev.key == Key::Right));
            true
        });
    if help {
        return tips(panel);
    }
    let panel = panel.padding(SPACE_XS).focus_group();
    let local = s
        .groups
        .iter()
        .find(|g| g.local)
        .and_then(Group::create_target);
    match tab {
        Menu::Session => panel
            .child(command(
                "menu-new",
                &ADD,
                "新建本机会话",
                !s.working && local.is_some(),
                move |s, tx| {
                    if let Some(target) = &local {
                        s.navigate(Destination::New(target.clone()), tx);
                    }
                },
            ))
            .child(command(
                "menu-appearance",
                &EDIT,
                "名称和图标",
                session_editor::available(s),
                session_editor::open,
            ))
            .child(command(
                "menu-context",
                &CONTEXT,
                "开启新上下文",
                context_ui::available(s),
                |s, _| context_ui::open(s),
            ))
            .child(command(
                "menu-model",
                &MODEL,
                "执行器与模型",
                s.in_chat()
                    && !s.archived()
                    && !s.working
                    && s.profile.is_some()
                    && s.binding.is_some(),
                |s, _| execution_ui::open(s),
            )),
        Menu::View => panel
            .child(command(
                "menu-rail",
                if s.sidebar_collapsed {
                    &EXPAND_SIDEBAR
                } else {
                    &COLLAPSE_SIDEBAR
                },
                if s.sidebar_collapsed {
                    "展开侧边栏"
                } else {
                    "收起侧边栏"
                },
                true,
                |s, _| toggle_sidebar(s),
            ))
            .child(command(
                "menu-archive",
                if s.archive.showing {
                    &ARROW_LEFT
                } else {
                    &ARCHIVE
                },
                if s.archive.showing {
                    "返回会话列表"
                } else {
                    "已归档"
                },
                archive_ui::supported(s),
                |s, tx| s.show_archive(!s.archive.showing, tx),
            ))
            .child(command(
                "menu-settings",
                if s.settings { &ARROW_LEFT } else { &SETTINGS },
                if s.settings {
                    "返回会话"
                } else {
                    "本机设置"
                },
                !s.working,
                |s, tx| {
                    if s.settings {
                        s.navigate(Destination::Chat, tx)
                    } else {
                        s.enter_settings()
                    }
                },
            ))
            .child(line())
            .child(
                label(
                    s.login.name().unwrap_or_default(),
                    TYPE_NOTE,
                    WEIGHT_UI,
                    QUIET,
                )
                .px(SPACE_SM)
                .py(SPACE_XS)
                .max_lines(1),
            )
            .child(command(
                "menu-logout",
                super::login::SIGN_OUT,
                "退出登录",
                true,
                |s, tx| s.navigate(Destination::Logout, tx),
            )),
        Menu::Help => unreachable!(),
    }
}
