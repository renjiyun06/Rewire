//! The preview pane owns its receiver. Closing it or losing the original node
//! binding drops even a late read without touching the active conversation.
use super::*;
use crate::wire::projects::Preview;
use rune_kit_core::{CodeView, Kit, syntax::lang_for_path};

pub(in crate::desktop) struct Viewer {
    pub(super) file: Branch,
    folder: String,
    local: bool,
    downloadable: bool,
    body: Body,
    source: bool,
}
enum Body {
    Loading(Receiver<Result<PreviewBody, String>>),
    Ready(PreviewBody),
    Failed(String),
}
enum PreviewBody {
    Text(String),
    Image(rune::Image),
}

impl Viewer {
    pub(super) fn current(&self, groups: &[Group]) -> bool {
        current(groups, &self.file.owner, &self.file.binding).is_some_and(|g| {
            g.local == self.local && g.projects.iter().any(|p| p.id == self.file.project)
        })
    }
}

pub(in crate::desktop) fn open(s: &mut Desktop, tx: &mut Tx, file: Branch) {
    // A settings confirmation may have kept this navigation pending across a reconnect.
    let Some(g) = current(&s.groups, &file.owner, &file.binding) else {
        return;
    };
    let Some(project) = g.projects.iter().find(|p| p.id == file.project) else {
        return;
    };
    let Some((_, parents)) = file.parts.split_last() else {
        return;
    };
    let local = g.local;
    let downloadable = !local && g.project_download;
    let folder = std::iter::once(project.name.as_str())
        .chain(parents.iter().map(String::as_str))
        .collect::<Vec<_>>()
        .join(" / ");
    s.show_transcript(false);
    s.usage_open = false;
    s.media.suspend();
    let body = read(s, tx, &file);
    s.projects.file = Some(Viewer {
        file,
        folder,
        local,
        downloadable,
        body,
        source: false,
    });
}

fn refresh(s: &mut Desktop, tx: &mut Tx) {
    if let Some(v) = &s.projects.file
        && !matches!(v.body, Body::Loading(_))
    {
        let body = read(s, tx, &v.file);
        if let Some(v) = &mut s.projects.file {
            v.body = body;
        }
    }
}

fn read(s: &Desktop, tx: &mut Tx, file: &Branch) -> Body {
    let Some(g) = current(&s.groups, &file.owner, &file.binding) else {
        return Body::Failed("主机连接已变化".into());
    };
    if !g.project_read {
        Body::Failed("请将项目所在主机的代理升级至 v0.36.0 或更高版本。".into())
    } else if let Some(wire) = s.ctl.media_client() {
        let (sender, receiver) = mpsc::sync_channel(1);
        let path = file.clone();
        let _ = thread::Builder::new()
            .name("project-preview".into())
            .spawn(move || {
                let result = wire
                    .read_project_file(&path.owner, &path.binding, &path.project, &path.parts)
                    .map_err(|e| e.to_string())
                    .and_then(|data| match data {
                        Preview::Text(text) => Ok(PreviewBody::Text(text)),
                        Preview::Png(bytes) => reply_files::decode(&bytes, true)
                            .map(PreviewBody::Image)
                            .ok_or_else(|| "图片无法解码".to_string()),
                    });
                let _ = sender.send(result);
            });
        tx.wake_after(Duration::from_millis(30));
        Body::Loading(receiver)
    } else {
        Body::Failed("本机代理正在连接，请稍后重试。".into())
    }
}

pub(super) fn poll(s: &mut Desktop, tx: &mut Tx) -> bool {
    let Some(v) = &mut s.projects.file else {
        return false;
    };
    let Body::Loading(rx) = &v.body else {
        return false;
    };
    v.body = match rx.try_recv() {
        Ok(Ok(content)) => Body::Ready(content),
        Ok(Err(error)) => Body::Failed(error),
        Err(TryRecvError::Empty) => {
            tx.wake_after(Duration::from_millis(30));
            return false;
        }
        Err(TryRecvError::Disconnected) => Body::Failed("文件读取中断，请重试。".into()),
    };
    true
}

fn action(
    key: &'static str,
    glyph: &'static Icon,
    name: &'static str,
    enabled: bool,
    f: impl Fn(&mut Desktop, &mut Tx) + 'static,
) -> El {
    let b = row()
        .key(key)
        .role("button")
        .label(name)
        .help(name)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .radius(RADIUS_ROW)
        .child(icon(glyph, CONTROL_ICON).color(c(if enabled { SUB } else { COLOR_SOFT_ICON })));
    if enabled {
        b.focusable(true)
            .cursor(rune::Cursor::Pointer)
            .hover(c(COLOR_HOVER))
            .on_press(f)
    } else {
        b.aria_disabled(true)
    }
}

fn mode(source: bool, selected: bool) -> El {
    let (id, name) = if source {
        ("file-raw", "原文")
    } else {
        ("file-rendered", "预览")
    };
    let tab = row()
        .key(id)
        .role("tab")
        .a11y_selected(selected)
        .label(name)
        .center()
        .h(CONTROL_SMALL - 4.)
        .px(SPACE_MD)
        .radius(RADIUS_ROW)
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .child(label(
            name,
            TYPE_UI,
            WEIGHT_CONTROL,
            if selected { INK } else { SUB },
        ))
        .on_press(move |s: &mut Desktop| {
            if let Some(viewer) = &mut s.projects.file {
                viewer.source = source;
            }
        });
    if selected {
        tab.fill(c(WHITE))
    } else {
        tab.hover(c(COLOR_HOVER))
    }
}

impl Viewer {
    fn external(&self) -> Option<external::Open> {
        if !self.local {
            return None;
        }
        external::route(self.name()).or_else(|| {
            matches!(self.body, Body::Ready(PreviewBody::Text(_))).then_some(external::Open::Editor)
        })
    }

    fn name(&self) -> &str {
        self.file.parts.last().expect("file path includes a name")
    }
    fn markdown(&self) -> bool {
        lang_for_path(self.name()) == Some("markdown")
            || self.name().to_ascii_lowercase().ends_with(".markdown")
    }

    pub(in crate::desktop) fn header(&self, top: El, width: f32) -> El {
        let name = self.name();
        let path = format!("{} / {name}", self.folder);
        let mut identity = row().grow(1.).min_w(0.).items_center().gap(SPACE_XS);
        if width >= 500. {
            identity = identity
                .child(
                    label(&self.folder, TYPE_UI, WEIGHT_UI, QUIET)
                        .key("file-location")
                        .help_when_truncated(&self.folder)
                        .max_w_frac(0.48)
                        .min_w(0.)
                        .max_lines(1)
                        .elide_middle()
                        .shrink_by(3.),
                )
                .child(label("/", TYPE_UI, WEIGHT_UI, COLOR_SOFT_ICON))
                .child(icon(composer::file_icon(name), CONTROL_ICON).color(c(SUB)));
        }
        identity = identity.child(
            label(name, TYPE_TITLE, WEIGHT_TITLE, INK)
                .key("file-name")
                .help(&path)
                .max_lines(1)
                .min_w(0.)
                .elide_middle()
                .shrink(),
        );
        let mut bar = top.label(path).child(identity);
        if self.markdown()
            && matches!(&self.body, Body::Ready(PreviewBody::Text(text)) if !text.is_empty())
        {
            bar = bar.child(
                row()
                    .key("file-modes")
                    .role("tablist")
                    .label("Markdown 显示方式")
                    .fill(c(COLOR_SUBTLE))
                    .radius(RADIUS_FIELD)
                    .padding(2.)
                    .child(mode(false, !self.source))
                    .child(mode(true, self.source)),
            );
        }
        if let Some(how) = self.external() {
            let file = self.file.clone();
            bar = bar.child(action(
                "file-open-local",
                &MONITOR,
                how.label(),
                true,
                move |s, tx| external::open(s, tx, file.clone(), how),
            ));
        } else if self.downloadable {
            let file = self.file.clone();
            bar = bar.child(action(
                "file-download",
                &DOWNLOAD,
                "下载远程原件",
                true,
                move |s, tx| download::choose(s, tx, file.clone()),
            ));
        }
        bar.child(action(
            "file-refresh",
            &RESET,
            "重新读取文件",
            !matches!(self.body, Body::Loading(_)),
            refresh,
        ))
        .child(action(
            "file-close",
            &CLOSE,
            "关闭文件预览 (Esc)",
            true,
            |s, tx| s.navigate(Destination::Chat, tx),
        ))
    }

    pub(in crate::desktop) fn body(&self, window_height: f32) -> El {
        let stage = col().w_full().grow(1.).min_h(0.).min_w(0.);
        let note = |msg: &str| label(msg, TYPE_UI, WEIGHT_UI, SUB).wrap();
        match &self.body {
            Body::Loading(_) => stage
                .key("file-loading")
                .center()
                .gap(SPACE_SM)
                .child(spinner(18., SUB))
                .child(note("正在读取…")),
            Body::Failed(error) => {
                let mut stage = stage.key("file-error").center().gap(SPACE_MD).px(SPACE_LG);
                if self.downloadable {
                    stage = stage.child(note("可点右上角的下载按钮保存原件。"));
                } else if !self.local
                    && external::route(self.name()) == Some(external::Open::Direct)
                {
                    stage = stage.child(note(
                        "如需下载原件，请更新服务端和项目所在电脑的代理至 v0.39.0 或更高版本。",
                    ));
                }
                stage
                    .child(note(error))
                    .child(button("file-retry", "重试", false, refresh))
            }
            Body::Ready(PreviewBody::Image(image)) => {
                stage.key("file-image").fill(c(SIDEBAR)).child(
                    el().w_full()
                        .h_full()
                        .pixels_fit(image.pixels(), SurfaceFit::Fit),
                )
            }
            Body::Ready(PreviewBody::Text(text)) if text.is_empty() => {
                stage.key("file-empty").center().child(note("空文件"))
            }
            Body::Ready(PreviewBody::Text(text)) if self.markdown() && !self.source => {
                stage.key("file-document").items_center().child(
                    col()
                        .key(format!("document-scroll-{}", self.file.key()))
                        .w_full()
                        .min_h(0.)
                        .grow(1.)
                        .items_center()
                        .scroll(ScrollSpec {
                            stick_bottom: false,
                        })
                        .child(col().w_full().max_w(820.).padding(SPACE_XXL).child(
                            markdown::reply(&format!("document-{}", self.file.key()), text),
                        )),
                )
            }
            Body::Ready(PreviewBody::Text(text)) => {
                let lang = lang_for_path(self.name()).filter(|l| *l != "auto");
                let code = CodeView::new(text)
                    .key(format!("source-{}", self.file.key()))
                    .language_opt(lang.map(String::from))
                    .line_numbers(true)
                    .style(font(TYPE_UI, WEIGHT_UI).mono().lh(21.))
                    .padding(SPACE_LG, SPACE_LG)
                    .height(
                        (window_height - TITLEBAR_HEIGHT - CHAT_HEADER - CONTROL_STROKE).max(1.),
                    )
                    .scroll_bar(true)
                    .plain()
                    .build(&Kit::neutral(false));
                stage.key("file-source").child(code.w_full().min_w(0.))
            }
        }
    }
}

#[cfg(test)]
pub(in crate::desktop) fn provide_text(s: &mut Desktop, text: &str) {
    s.projects.file.as_mut().unwrap().body = Body::Ready(PreviewBody::Text(text.into()));
}

#[cfg(all(test, feature = "ui-preview"))]
pub(super) fn reference(root: &Branch, code: bool) -> Viewer {
    let (file, folder, text) = if code {
        (
            root.child("src").child("index.ts"),
            "工作台 / src",
            r#"// 按项目整理最近更新的文档
type Document = {
  id: string
  title: string
  project: string
  updated: Date
}

export function recentDocuments(
  items: Document[],
  project: string,
  limit = 10,
) {
  return items
    .filter(item => item.project === project)
    .sort((a, b) => b.updated.getTime() - a.updated.getTime())
    .slice(0, limit)
}

export function displayTitle(item: Document) {
  const title = item.title.trim() || "未命名文档"
  return `${item.project} / ${title}`
}"#,
        )
    } else {
        (
            root.child("README.md"),
            "工作台",
            "# 工作台\n\n项目文件和讨论记录都可以从左侧展开。\n\n## 目录结构\n\n- `docs` 使用说明\n- `src` 页面与组件\n- `tests` 自动化测试\n\n## 本地运行\n\n```sh\nnpm run dev\n```",
        )
    };
    Viewer {
        file,
        folder: folder.into(),
        local: false,
        downloadable: false,
        body: Body::Ready(PreviewBody::Text(text.into())),
        source: false,
    }
}

// Include the upstream @pierre/highlights notice and Apache-2.0 license in the EXE.
#[used]
static HIGHLIGHTS_LICENSE: &str = concat!(
    "@pierre/highlights 0.7.0\n",
    include_str!("../../../../../assets/highlights-license.txt")
);
