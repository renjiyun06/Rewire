//! The panel owns a draft until the shared local settings Save succeeds.
//! Never put commands, headers, arguments or URLs in summary rows or errors.
use super::*;
use rewire_core::mcp::{Server, Servers};

#[derive(Default)]
pub(super) struct Panel {
    pub(super) draft: Servers,
    editor: Option<Editor>,
}

#[derive(Default, Copy, Clone, PartialEq)]
enum Kind {
    #[default]
    Http,
    Stdio,
    Import,
}

#[derive(Default)]
struct Editor {
    old: Option<String>,
    kind: Kind,
    name: TextEdit,
    url: TextEdit,
    headers: TextEdit,
    command: TextEdit,
    args: TextEdit,
    env: TextEdit,
    cwd: TextEdit,
    json: TextEdit,
    original: Vec<String>,
    error: Option<String>,
}

impl Editor {
    fn fields(&self) -> [&TextEdit; 8] {
        [
            &self.name,
            &self.url,
            &self.headers,
            &self.command,
            &self.args,
            &self.env,
            &self.cwd,
            &self.json,
        ]
    }
    fn new(service: Option<(&str, &Server)>) -> Self {
        let mut e = Self::default();
        if let Some((name, srv)) = service {
            e.old = Some(name.to_owned());
            e.name = TextEdit::new(name);
            if let Some(url) = &srv.url {
                e.url = TextEdit::new(url);
                if !srv.headers.is_empty() {
                    e.headers = encoded(&srv.headers)
                }
            } else {
                e.kind = Kind::Stdio;
                e.command = TextEdit::new(srv.command.as_deref().unwrap_or_default());
                e.cwd = TextEdit::new(srv.cwd.as_deref().unwrap_or_default());
                if !srv.args.is_empty() {
                    e.args = encoded(&srv.args)
                }
                if !srv.env.is_empty() {
                    e.env = encoded(&srv.env)
                }
            }
        }
        e.original = e.fields().iter().map(|t| t.text.clone()).collect();
        e
    }
    fn dirty(&self) -> bool {
        self.fields()
            .iter()
            .zip(&self.original)
            .any(|(a, b)| a.text != *b)
    }
    fn apply(&self, current: &Servers) -> Result<Servers> {
        let add = match self.kind {
            Kind::Import => Servers::parse(&self.json.text)?,
            Kind::Http => Servers::one(
                self.name.text.trim().to_owned(),
                Server {
                    url: Some(self.url.text.trim().to_owned()),
                    headers: decoded(&self.headers, "请求头需为 JSON 对象，值为字符串")?,
                    ..Default::default()
                },
            ),
            Kind::Stdio => Servers::one(
                self.name.text.trim().to_owned(),
                Server {
                    command: Some(self.command.text.trim().to_owned()),
                    args: decoded(&self.args, "参数需为 JSON 字符串数组")?,
                    env: decoded(&self.env, "环境变量需为 JSON 对象，值为字符串")?,
                    cwd: (!self.cwd.text.trim().is_empty())
                        .then(|| self.cwd.text.trim().to_owned()),
                    ..Default::default()
                },
            ),
        };
        current.edited(self.old.as_deref(), add)
    }
}

fn encoded(value: &impl serde::Serialize) -> TextEdit {
    TextEdit::new(&serde_json::to_string(value).unwrap_or_default())
}
fn decoded<T: serde::de::DeserializeOwned + Default>(v: &TextEdit, msg: &str) -> Result<T> {
    if v.text.trim().is_empty() {
        return Ok(T::default());
    }
    serde_json::from_str(&v.text).map_err(|_| anyhow!("{msg}"))
}

impl Panel {
    pub(super) fn reset(&mut self, cfg: &Config) {
        self.draft = cfg.mcp.clone();
        self.editor = None;
    }
    pub(super) fn dirty(&self, cfg: &Config) -> bool {
        self.draft != cfg.mcp || self.editor.as_ref().is_some_and(Editor::dirty)
    }
    pub(super) fn stage(&mut self, leaving: bool) -> bool {
        if let Some(e) = &mut self.editor
            && (!leaving || e.dirty())
        {
            match e.apply(&self.draft) {
                Ok(next) => self.draft = next,
                Err(err) => {
                    e.error = Some(err.to_string());
                    return false;
                }
            }
        }
        self.editor = None;
        true
    }
}

fn begin(s: &mut Desktop, name: Option<&str>) {
    if s.working {
        return;
    }
    s.guide.notice = None;
    let item = match name {
        Some(k) => {
            let Some((_, v)) = s.mcp.draft.iter().find(|(n, _)| *n == k) else {
                return;
            };
            Some((k, v))
        }
        None => None,
    };
    s.mcp.editor = Some(Editor::new(item));
}

pub(super) fn section(s: &Desktop) -> El {
    let mut list = col()
        .key("mcp-section")
        .w_full()
        .gap(SPACE_SM)
        .child(
            row()
                .w_full()
                .items_center()
                .gap(SPACE_SM)
                .child(label("MCP 服务", TYPE_BODY, WEIGHT_GROUP, INK))
                .child(
                    label("本机所有会话共用", TYPE_NOTE, WEIGHT_NOTE, SUB)
                        .min_w(0.)
                        .shrink()
                        .wrap(),
                )
                .child(space())
                .child(button("mcp-add", "添加服务", false, |s, _| {
                    begin(s, None)
                })),
        );
    for (key, srv) in s.mcp.draft.iter() {
        let edit = key.clone();
        let remove = key.clone();
        let ready = srv.environment_ready();
        list = list.child(
            row()
                .w_full()
                .items_center()
                .gap(SPACE_SM)
                .child(
                    label(key, TYPE_UI, WEIGHT_CONTROL, INK)
                        .max_lines(1)
                        .shrink()
                        .min_w(0.)
                        .help_when_truncated(key),
                )
                .child(label(
                    if !ready {
                        "请检查环境变量"
                    } else if srv.url.is_some() {
                        "HTTP"
                    } else {
                        "stdio"
                    },
                    TYPE_NOTE,
                    WEIGHT_NOTE,
                    if ready { QUIET } else { DANGER },
                ))
                .child(space())
                .child(
                    button("mcp-edit", "编辑", false, move |s, _| {
                        begin(s, Some(&edit))
                    })
                    .key(format!("mcp-edit-{key}")),
                )
                .child(
                    button("mcp-remove", "移除", false, move |s, _| {
                        if !s.working {
                            s.mcp.draft.remove(&remove);
                            s.guide.notice = None;
                        }
                    })
                    .key(format!("mcp-remove-{key}")),
                ),
        );
    }
    list
}

fn field(
    value: &TextEdit,
    key: &'static str,
    title: &'static str,
    hint: &'static str,
    edit: fn(&mut Editor) -> &mut TextEdit,
    multi: bool,
) -> El {
    let input = text_input(value, font(TYPE_UI, WEIGHT_UI))
        .key(key)
        .label(title)
        .color(c(INK))
        .w_full()
        .selection_color(c(COLOR_SELECTION))
        .caret_color(c(INK))
        .placeholder(hint, c(QUIET))
        .on_edit_opt(move |s: &mut Desktop| {
            let e = s.mcp.editor.as_mut()?;
            e.error = None;
            Some(edit(e))
        });
    col()
        .w_full()
        .gap(SPACE_XS)
        .child(label(title, TYPE_UI, WEIGHT_CONTROL, SUB))
        .child(
            col()
                .w_full()
                .px(SPACE_MD)
                .py(SPACE_SM)
                .radius(RADIUS_FIELD)
                .border(CONTROL_STROKE, c(COLOR_OUTLINE))
                .child(if multi {
                    input
                        .wrap()
                        .min_h(if key == "mcp-json" { 138. } else { 40. })
                } else {
                    input.single_line()
                }),
        )
}
pub(super) fn editor(s: &Desktop) -> Option<El> {
    let e = s.mcp.editor.as_ref()?;
    let mut tabs = row().gap(SPACE_SM).items_center().w_full();
    for (kind, key, title) in [
        (Kind::Http, "mcp-http", "HTTP 地址"),
        (Kind::Stdio, "mcp-stdio", "本地命令"),
        (Kind::Import, "mcp-import", "粘贴 JSON"),
    ] {
        if kind == Kind::Import && e.old.is_some() {
            continue;
        }
        tabs = tabs.child(button(key, title, e.kind == kind, move |s, _| {
            if let Some(e) = &mut s.mcp.editor {
                e.kind = kind;
                e.error = None;
            }
        }));
    }
    let mut form = col()
        .w_full()
        .gap(SPACE_MD)
        .px(CHAT_GUTTER)
        .py(SPACE_MD)
        .child(label(
            if e.old.is_none() {
                "添加 MCP 服务"
            } else {
                "编辑 MCP 服务"
            },
            TYPE_BODY,
            WEIGHT_GROUP,
            INK,
        ))
        .child(tabs)
        .child(
            label(
                "本机所有会话都能使用这些工具。请只添加可信服务，配置以明文保存在本机。",
                TYPE_UI,
                WEIGHT_UI,
                SUB,
            )
            .wrap()
            .w_full(),
        );
    if e.kind != Kind::Import {
        form = form.child(field(
            &e.name,
            "mcp-name",
            "服务名",
            "英文字母、数字、短横线或下划线",
            |e| &mut e.name,
            false,
        ));
    }
    form = match e.kind {
        Kind::Http => form
            .child(field(
                &e.url,
                "mcp-url",
                "服务地址",
                "https://example.com/mcp",
                |e| &mut e.url,
                false,
            ))
            .child(field(
                &e.headers,
                "mcp-headers",
                "请求头（可选，JSON 对象）",
                r#"{"Authorization":"Bearer ${MY_TOKEN}"}"#,
                |e| &mut e.headers,
                true,
            )),
        Kind::Stdio => form
            .child(field(
                &e.command,
                "mcp-command",
                "启动命令",
                "可执行文件名或完整路径，例如 node",
                |e| &mut e.command,
                false,
            ))
            .child(field(
                &e.args,
                "mcp-args",
                "参数（可选，JSON 数组）",
                r#"["C:/tools/server.js"]"#,
                |e| &mut e.args,
                true,
            ))
            .child(field(
                &e.env,
                "mcp-env",
                "环境变量（可选，JSON 对象）",
                r#"{"API_KEY":"${MY_TOKEN}"}"#,
                |e| &mut e.env,
                true,
            ))
            .child(field(
                &e.cwd,
                "mcp-cwd",
                "工作目录（可选）",
                "默认使用本机代理的工作目录",
                |e| &mut e.cwd,
                false,
            )),
        Kind::Import => form.child(field(
            &e.json,
            "mcp-json",
            "粘贴包含 mcpServers 的 JSON 配置",
            r#"{"mcpServers":{"docs":{"url":"https://example.com/mcp"}}}"#,
            |e| &mut e.json,
            true,
        )),
    };
    let mut footer = col().gap(SPACE_SM).w_full();
    if let Some(err) = &e.error {
        footer = footer.child(
            label(err, TYPE_UI, WEIGHT_UI, DANGER)
                .key("mcp-error")
                .w_full()
                .wrap(),
        );
    }
    footer = footer.child(
        row()
            .w_full()
            .items_center()
            .gap(SPACE_SM)
            .child(
                label("完成后在本机设置中保存", TYPE_NOTE, WEIGHT_NOTE, SUB)
                    .min_w(0.)
                    .shrink()
                    .wrap(),
            )
            .child(space())
            .child(button("mcp-cancel", "取消", false, |s, _| {
                s.mcp.editor = None
            }))
            .child(button("mcp-stage", "完成", true, |s, _| {
                s.mcp.stage(false);
            })),
    );
    Some(local_ui::page(
        "mcp-page",
        "mcp-scroll",
        "mcp-footer",
        form,
        footer,
    ))
}

#[cfg(all(test, feature = "ui-preview"))]
pub(super) fn preview(s: &mut Desktop, edit: bool) {
    s.cfg.mcp=Servers::parse(r#"{"mcpServers":{"browser":{"command":"node","args":["C:/tools/browser.js"]},"docs":{"url":"https://example.org/mcp","headers":{"Authorization":"Bearer ${DOCS_TOKEN}"}}}}"#).unwrap();
    s.mcp.reset(&s.cfg);
    if edit {
        begin(s, Some("docs"));
    }
}
