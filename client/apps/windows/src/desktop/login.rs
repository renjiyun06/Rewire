//! A distinct window tree for the signed-out and unprivileged states.
use super::*;
use crate::account::{Command, Identity, Problem};
use rune::{SecretInput, secret_input};
use std::sync::mpsc::Sender;
mod artwork;

symbol!(
    PERSON,
    "M16 7A4 4 0 1 1 8 7A4 4 0 1 1 16 7ZM4 21V19Q4 14 12 14T20 19V21"
);
symbol!(LOCK, "M5 10H19V21H5ZM8 10V7A4 4 0 0 1 16 7V10M12 14V17");
symbol!(
    EYE,
    "M2 12Q6 4.5 12 4.5T22 12Q18 19.5 12 19.5T2 12ZM15 12A3 3 0 1 1 9 12A3 3 0 1 1 15 12Z"
);
symbol!(
    HIDE,
    "M2 12Q6 4.5 12 4.5T22 12Q18 19.5 12 19.5T2 12ZM15 12A3 3 0 1 1 9 12A3 3 0 1 1 15 12ZM3.5 3.5L20.5 20.5"
);
symbol!(NEXT, "M3 12H21M13 4L21 12L13 20");
symbol!(OUT, "M10 3H4V21H10M9 12H21M16 7L21 12L16 17");
pub(super) static SIGN_OUT: &Icon = &OUT;

#[derive(Default)]
pub(super) struct Form {
    pub(super) sender: Option<Sender<Command>>,
    user: Option<Identity>,
    username: TextEdit,
    password: SecretInput,
    problem: Option<&'static str>,
    pending: bool,
    attempt: u64,
    field: Option<&'static str>,
    motion: artwork::Motion,
}

impl Form {
    pub(super) fn name(&self) -> Option<&str> {
        self.user.as_ref().map(|u| u.name.as_str())
    }
    pub(super) fn close_window(&mut self) {
        self.password.clear_and_hide();
        self.field = None;
        if self.pending {
            self.reset();
        }
    }
    fn reset(&mut self) {
        self.attempt += 1;
        self.user = None;
        self.pending = false;
        self.username = TextEdit::new("");
        self.password.clear_and_hide();
        self.problem = None;
        self.field = None;
        if let Some(sender) = &self.sender {
            let _ = sender.send(Command::Logout);
        }
    }
    pub(super) fn poll(&mut self, now: f64, tx: &mut Tx) -> bool {
        self.motion.poll(now, tx, self.field, self.user.is_none())
    }
    fn submit(&mut self, tx: &mut Tx) {
        if self.pending || self.user.is_some() {
            return;
        }
        let name = self.username.text.trim();
        if name.is_empty() || name.chars().count() > 48 {
            self.problem = Some("请输入有效的用户名。");
            tx.focus("login-name", false);
            return;
        }
        if self.password.is_empty() || self.password.len() > 512 {
            self.problem = Some("请输入有效的密码。");
            tx.focus("login-password", false);
            return;
        }
        self.attempt += 1;
        self.problem = None;
        let secret = self.password.take_secret();
        self.password.clear_and_hide();
        self.pending = self.sender.as_ref().is_some_and(|sender| {
            sender
                .send(Command::Login(self.attempt, name.to_owned(), secret))
                .is_ok()
        });
        if !self.pending {
            self.problem = Some(Problem::Unavailable.message())
        }
    }
}

fn conceal(s: &mut Desktop) {
    s.ctl.panel_access(false);
    s.menu = None;
    s.archive.menu = None;
    s.departure = None;
    s.usage_open = false;
    s.context = None;
    s.editor = None;
    s.appearance = None;
    s.working = false;
    s.sending = None;
    s.pausing = false;
    s.cancelling = None;
    s.show_transcript(false);
    s.activity.bind(None);
    s.media.suspend();
    host_ui::leave(s);
}
pub(super) fn logout(s: &mut Desktop) {
    conceal(s);
    s.login.reset();
}
pub(super) fn receive(
    s: &mut Desktop,
    tx: &mut Tx,
    attempt: u64,
    result: Result<Identity, Problem>,
) {
    if s.login.attempt != attempt || s.ctl.closing() {
        return;
    }
    s.login.pending = false;
    s.login.password.clear_and_hide();
    match result {
        Ok(user) => {
            let owner = user.owner;
            s.login.user = Some(user);
            s.login.username = TextEdit::new("");
            s.login.problem = None;
            s.login.field = None;
            s.ctl.panel_access(owner);
            if owner {
                tx.request_poll();
            }
        }
        Err(problem) => {
            if s.login.user.is_some() {
                conceal(s);
                s.login.user = None;
            }
            s.login.problem = Some(problem.message());
            tx.focus(
                if s.login.username.text.is_empty() {
                    "login-name"
                } else {
                    "login-password"
                },
                false,
            );
        }
    }
}

fn field(form: &Form, pass: bool) -> El {
    let (id, title, glyph) = if pass {
        ("login-password", "密码", &LOCK)
    } else {
        ("login-name", "用户名", &PERSON)
    };
    let active = form.field == Some(id);
    let style = font(TYPE_BODY, WEIGHT_BODY);
    let edit = if pass {
        secret_input(&form.password, style)
            .on_secret_edit(|s: &mut Desktop| &mut s.login.password)
            .on_submit(|s: &mut Desktop, tx| s.login.submit(tx))
    } else {
        text_input(&form.username, style)
            .on_edit(|s: &mut Desktop| &mut s.login.username)
            .on_submit(|_: &mut Desktop, tx| tx.focus("login-password", false))
    };
    let edit = edit
        .single_line()
        .label(title)
        .key(id)
        .color(c(INK))
        .caret_color(c(INK))
        .selection_color(c(COLOR_SELECTION))
        .min_w(0.)
        .grow(1.)
        .disabled(form.pending)
        .on_input_change(|s: &mut Desktop, _| s.login.problem = None)
        .on_focus_change(move |s: &mut Desktop, focused, tx| {
            if focused {
                s.login.field = Some(id);
            } else if s.login.field == Some(id) {
                s.login.field = None;
            }
            tx.request_poll();
        });
    let mut row = row()
        .w_full()
        .h(48.)
        .items_center()
        .pl(SPACE_LG)
        .gap(SPACE_MD)
        .border(1., c(if active { COLOR_FOCUS } else { COLOR_OUTLINE }))
        .radius(RADIUS_SOFT)
        .fill(c(WHITE))
        .child(icon(glyph, 16.).color(c(if active { INK } else { COLOR_SOFT_ICON })))
        .child(edit);
    if pass {
        let shown = form.password.is_revealed();
        let label = if shown {
            "隐藏密码"
        } else {
            "显示密码"
        };
        row = row.pr(2.).child(
            el().key("login-eye")
                .role("button")
                .disabled(form.pending)
                .label(label)
                .help(label)
                .size(44., 44.)
                .radius(RADIUS_SOFT)
                .center()
                .focusable(true)
                .cursor(rune::Cursor::Pointer)
                .hover(c(COLOR_SUBTLE))
                .child(icon(if shown { &HIDE } else { &EYE }, 18.).color(c(QUIET)))
                .on_press(|s: &mut Desktop| {
                    s.login.password.toggle_visibility();
                }),
        );
    } else {
        row = row.pr(SPACE_LG)
    }
    col()
        .w_full()
        .gap(SPACE_SM)
        .child(label(title, TYPE_BODY, WEIGHT_GROUP, INK))
        .child(row)
}
fn form(f: &Form) -> El {
    let column = col().key("login-form").w(344.);
    let mut notice = row()
        .key("login-problem")
        .w_full()
        .h(32.)
        .items_center()
        .gap(SPACE_SM);
    if let Some(msg) = f.problem {
        notice = notice
            .role("alert")
            .label(msg)
            .child(
                el().size(14., 14.)
                    .center()
                    .radius(7.)
                    .border(1., c(INK))
                    .child(label("!", 11., WEIGHT_GROUP, INK)),
            )
            .child(label(msg, TYPE_UI, WEIGHT_UI, DANGER));
    }
    let mut submit = row()
        .key("login-submit")
        .role("button")
        .label("登录")
        .w_full()
        .h(48.)
        .center()
        .gap(SPACE_SM)
        .radius(RADIUS_SOFT)
        .fill(c(ACTION));
    submit = if f.pending {
        submit
            .aria_disabled(true)
            .child(spinner(16., WHITE))
            .child(label("正在登录…", TYPE_BODY, WEIGHT_GROUP, WHITE))
    } else {
        submit
            .focusable(true)
            .cursor(rune::Cursor::Pointer)
            .hover(c(COLOR_ACTION_HOVER))
            .child(label("登录", TYPE_BODY, WEIGHT_GROUP, WHITE))
            .child(icon(&NEXT, 16.).color(c(WHITE)))
            .on_press(|s: &mut Desktop, tx: &mut Tx| s.login.submit(tx))
    };
    column
        .child(field(f, false))
        .child(el().h(SPACE_XL))
        .child(field(f, true))
        .child(notice)
        .child(submit)
}
fn member(user: &Identity) -> El {
    col()
        .key("member-empty")
        .w(344.)
        .items_center()
        .child(label("暂无可访问的内容", TYPE_TITLE, WEIGHT_TITLE, INK))
        .child(el().h(SPACE_SM))
        .child(
            label(
                format!("已登录为 {}", user.name),
                TYPE_BODY,
                WEIGHT_BODY,
                QUIET,
            )
            .max_w(344.)
            .max_lines(1),
        )
        .child(el().h(SPACE_XXL))
        .child(
            button("member-logout", "退出登录", true, |s, _| logout(s))
                .h(48.)
                .w_full()
                .radius(RADIUS_SOFT),
        )
}

pub(super) fn view(s: &Desktop, cx: &mut Cx<Desktop>) -> El {
    let (w, h) = cx.window_size();
    let f = &s.login;
    let mut panel = col()
        .key("login-panel")
        .w_full()
        .h_full()
        .fill(c(WHITE))
        .child(
            row()
                .key("login-caption")
                .w_full()
                .h(TITLEBAR_HEIGHT)
                .window_drag(),
        );
    let body = col()
        .w_full()
        .grow(1.)
        .center()
        .pb(TITLEBAR_HEIGHT)
        .child(artwork::banner(
            s,
            w,
            cx.env().scale,
            cx.window_focused() && !cx.is_reduced_motion(),
        ))
        .child(el().h(SPACE_MD))
        .child(artwork::wordmark())
        .child(el().h(SPACE_BLOCK))
        .child(match &f.user {
            Some(user) => member(user),
            None => form(f),
        });
    panel = panel.shape(artwork::grid(w, h));
    panel.child(body)
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::account::Identity;
    use crate::desktop::tests::caption_tests::{key, press, settle};
    use rune::{Env, Key, Runtime};

    fn start() -> (
        Runtime<Desktop>,
        std::sync::mpsc::Receiver<Command>,
        std::sync::mpsc::Receiver<Action>,
    ) {
        let cfg = Config {
            name: "PrivateHost".into(),
            workspace: std::env::current_dir().unwrap(),
        };
        let (ctl, rx) = Control::new(cfg.clone(), true);
        let mut s = Desktop::init(cfg, ctl, TrayIcon::from_png(LOGO).unwrap());
        let (sender, cmd) = std::sync::mpsc::channel();
        s.login.sender = Some(sender);
        s.draft = TextEdit::new("PrivateDraft");
        let mut rt = Runtime::new(s, super::super::view, (740., 535.), Env::new(true, 1.25));
        settle(&mut rt);
        (rt, cmd, rx)
    }
    fn hidden(rt: &Runtime<Desktop>) {
        assert!(!rt.state.ctl.authorized());
        assert!(!rt.state.ctl.closing());
        assert!(!rt.elements().iter().any(|e| {
            matches!(
                e.key.as_deref(),
                Some("main-panel" | "menubar" | "options" | "toggle-sidebar")
            ) || [&e.label, &e.text]
                .iter()
                .any(|opt| opt.as_deref().is_some_and(|s| s.contains("Private")))
        }));
    }
    #[test]
    fn locked_tray_and_toasts_cannot_navigate_and_secret_is_masked() {
        let (mut rt, cmd, rx) = start();
        rt.update(|s, tx| {
            s.receive(Event::Status(State::Busy, "Private status".into()));
            s.enter_settings();
            s.open_reply("a", tx);
        });
        settle(&mut rt);
        hidden(&rt);
        assert!(!rt.state.settings && rt.state.state == State::Busy);
        assert!(rx.try_recv().is_err());
        press(&mut rt, "login-name");
        key(&mut rt, Key::Text("viewer".into()));
        key(&mut rt, Key::Enter);
        key(&mut rt, Key::Text("test-secret".into()));
        assert!(!rt.state.login.password.is_empty());
        assert!(!rt.state.login.password.is_revealed());
        assert!(
            !rt.elements()
                .iter()
                .any(|e| e.text.as_deref() == Some("test-secret"))
        );
        press(&mut rt, "login-eye");
        assert!(rt.state.login.password.is_revealed());
        press(&mut rt, "login-submit");
        let Command::Login(id, name, _) = cmd.try_recv().unwrap() else {
            panic!()
        };
        assert!(rt.state.login.password.is_empty());
        assert_eq!(name, "viewer");
        rt.update(move |s, tx| receive(s, tx, id, Ok(Identity { name, owner: false })));
        settle(&mut rt);
        hidden(&rt);
        assert!(
            rt.elements()
                .iter()
                .any(|e| e.key.as_deref() == Some("member-empty"))
        );
        press(&mut rt, "member-logout");
        hidden(&rt);
        assert!(matches!(cmd.try_recv(), Ok(Command::Logout)));
        assert!(rx.try_recv().is_err());
    }
    #[test]
    fn owner_signout_and_expiration_keep_the_worker_and_draft() {
        let (mut rt, cmd, rx) = start();
        for expire in [false, true] {
            press(&mut rt, "login-name");
            key(&mut rt, Key::Text("demo".into()));
            press(&mut rt, "login-password");
            key(&mut rt, Key::Text("abc".into()));
            key(&mut rt, Key::Enter);
            let Command::Login(id, name, _) = cmd.try_recv().unwrap() else {
                panic!()
            };
            rt.update(move |s, tx| receive(s, tx, id, Ok(Identity { name, owner: true })));
            settle(&mut rt);
            assert!(rt.state.ctl.authorized());
            assert!(matches!(rx.try_recv(), Ok(Action::Unlock)));
            assert!(
                rt.elements()
                    .iter()
                    .any(|e| e.key.as_deref() == Some("main-panel"))
            );
            if expire {
                rt.update(move |s, tx| receive(s, tx, id, Err(Problem::Expired)));
                settle(&mut rt);
                assert_eq!(rt.state.login.problem, Some(Problem::Expired.message()));
            } else {
                press(&mut rt, "menu-view");
                press(&mut rt, "menu-logout");
                assert!(matches!(cmd.try_recv(), Ok(Command::Logout)));
            }
            hidden(&rt);
            assert_eq!(rt.state.draft.text, "PrivateDraft");
        }
    }
    #[test]
    fn wrong_password_notice_survives_focus_until_typing() {
        let (mut rt, cmd, _) = start();
        press(&mut rt, "login-name");
        key(&mut rt, Key::Text("demo".into()));
        press(&mut rt, "login-password");
        key(&mut rt, Key::Text("wrong".into()));
        press(&mut rt, "login-submit");
        let Command::Login(id, _, _) = cmd.try_recv().unwrap() else {
            panic!()
        };
        rt.update(move |s, tx| receive(s, tx, id, Err(Problem::Invalid)));
        settle(&mut rt);
        assert_eq!(rt.state.login.problem, Some(Problem::Invalid.message()));
        hidden(&rt);
        press(&mut rt, "login-password");
        key(&mut rt, Key::Text("a".into()));
        assert_eq!(rt.state.login.problem, None);
    }
    #[test]
    fn close_during_login_ignores_a_late_owner_result() {
        let (mut rt, cmd, _) = start();
        press(&mut rt, "login-name");
        key(&mut rt, Key::Text("demo".into()));
        press(&mut rt, "login-password");
        key(&mut rt, Key::Text("abc".into()));
        press(&mut rt, "login-submit");
        let Command::Login(id, name, _) = cmd.try_recv().unwrap() else {
            panic!()
        };
        rt.update(move |s, tx| {
            s.login.close_window();
            receive(s, tx, id, Ok(Identity { name, owner: true }));
        });
        settle(&mut rt);
        hidden(&rt);
    }
}
