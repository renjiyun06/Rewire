//! The server owns the label and symbol. No edits to the session key or the local profile.
use super::*;
use std::sync::mpsc::{self, Receiver, TryRecvError};
use std::time::Duration;
mod create;
mod dialog;
mod photo;
pub(super) use create::new_session;
pub(super) use dialog::{library_toggle, panel};
include!("../../../../../design/generated/session-icons.rs");

pub(super) fn pin_icon() -> &'static Icon {
    &SESSION_PIN
}

pub(super) fn folder_icon() -> &'static Icon {
    &SESSION_FOLDER
}

enum Mode {
    Existing {
        id: String,
        binding: String,
        version: u64,
    },
    New {
        target: CreateTarget,
    },
}
pub(super) struct Editor {
    mode: Mode,
    device: String,
    pub(super) name: TextEdit,
    icons: IconPicker,
}

// A modal owns its selection and pending decode. The session and project forms
// use the same library, native file chooser, preview and thumbnail format.
pub(super) struct IconPicker {
    pub(super) expanded: bool,
    pub(super) icon: String,
    category: usize,
    upload: Option<(String, Pixels)>,
    token: uuid::Uuid,
    loading: Option<Receiver<photo::Selection>>,
    pub(super) feedback: Option<&'static str>,
}

impl IconPicker {
    pub(super) fn new(key: &str, expanded: bool, image: Option<&Pixels>) -> Self {
        Self {
            expanded,
            icon: key.into(),
            category: ICONS.iter().position(|i| i.0 == key).unwrap_or(0) / PAGE_SIZE,
            upload: image.map(|p| (key.into(), p.clone())),
            token: uuid::Uuid::new_v4(),
            loading: None,
            feedback: None,
        }
    }
    pub(super) fn loading(&self) -> bool {
        self.loading.is_some()
    }
}

fn active(s: &mut Desktop) -> Option<&mut IconPicker> {
    match &mut s.appearance {
        Some(e) => Some(&mut e.icons),
        None => s.projects.icons_mut(),
    }
}
pub(super) fn choice(key: &str) -> (&'static str, &'static str, &'static Icon) {
    ICONS
        .iter()
        .find(|i| i.0 == key)
        .copied()
        .unwrap_or(ICONS[0])
}
// Keep one pixel handle per photo while a session or project still references it.
pub(super) fn refresh_images(s: &mut Desktop) {
    let mut previous = std::mem::take(&mut s.session_images);
    for key in s.groups.iter().flat_map(|g| {
        g.directory()
            .map(|s| &s.icon)
            .chain(g.projects.iter().map(|p| &p.icon))
    }) {
        if key.starts_with(photo::PREFIX)
            && !s.session_images.contains_key(key)
            && let Some(image) = previous.remove(key).or_else(|| photo::pixels(key))
        {
            s.session_images.insert(key.clone(), image);
        }
    }
}
fn picture(p: &Pixels, size: f32) -> El {
    el().size(size, size)
        .clip_rounded(size * 0.2)
        .pixels_fit(p, SurfaceFit::Fit)
}
pub(super) fn glyph(s: &Desktop, key: &str, color: &str) -> El {
    if let Some(p) = s.session_images.get(key) {
        return picture(p, CONTROL_ICON);
    }
    icon(choice(key).2, CONTROL_ICON).color(c(color))
}
pub(super) fn upload(s: &mut Desktop, tx: &mut Tx) {
    if s.working {
        return;
    }
    let title = if s.appearance.is_some() {
        "选择会话图标"
    } else {
        "选择项目图标"
    };
    let Some(edit) = active(s) else { return };
    if edit.loading.is_some() {
        return;
    }
    let token = edit.token;
    tx.open_file(
        rune::FileDialogOptions {
            title: title.into(),
            add_to_recent: false,
            ..Default::default()
        }
        .filter("PNG、JPG、WebP", &["png", "jpg", "jpeg", "webp"]),
        move |s: &mut Desktop, result, tx| {
            if s.working {
                return;
            }
            let Some(e) = active(s).filter(|e| e.token == token) else {
                return;
            };
            if e.loading.is_some() {
                return;
            }
            let path = match result {
                Ok(Some(path)) => path,
                Ok(None) => return,
                Err(_) => {
                    e.feedback = Some("无法打开文件选择器，请重试。");
                    return;
                }
            };
            let (sender, receiver) = mpsc::channel();
            // Each picker owns its receiver. Cancelling the editor discards any late image.
            if thread::Builder::new()
                .name("icon-thumbnail".into())
                .spawn(move || {
                    let _ = sender.send(photo::read(&path));
                })
                .is_err()
            {
                e.feedback = Some("暂时无法处理图片，请重试。");
                return;
            }
            e.feedback = None;
            e.loading = Some(receiver);
            tx.wake_after(Duration::from_millis(30));
        },
    );
}
pub(super) fn poll(s: &mut Desktop, tx: &mut Tx) -> bool {
    let Some(e) = active(s) else {
        return false;
    };
    let Some(rx) = &e.loading else { return false };
    let result = match rx.try_recv() {
        Err(TryRecvError::Empty) => {
            tx.wake_after(Duration::from_millis(30));
            return false;
        }
        Err(TryRecvError::Disconnected) => Err("图片处理失败，请重试。"),
        Ok(value) => value,
    };
    e.loading = None;
    match result {
        Ok(key) => {
            if let Some(p) = photo::pixels(&key) {
                e.icon = key.clone();
                e.upload = Some((key, p));
                e.feedback = None;
            } else {
                e.feedback = Some("无法预览图标，请换一张图片。")
            }
        }
        Err(reason) => e.feedback = Some(reason),
    }
    true
}
pub(super) fn available(s: &Desktop) -> bool {
    s.in_chat()
        && !s.archived()
        && !s.working
        && s.binding.is_some()
        && locate(&s.groups, &s.selected).is_some_and(|(_, t)| t.appearance_version.is_some())
}
pub(super) fn trigger() -> El {
    row()
        .key("edit-appearance")
        .role("button")
        .label("名称和图标")
        .help("修改会话名称和图标")
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .has_popup(rune::HasPopup::Dialog)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
        .child(icon(&EDIT, CONTROL_ICON).color(c(SUB)))
        .on_press(open)
}
pub(super) fn open(s: &mut Desktop, tx: &mut Tx) {
    if !available(s) || s.appearance.is_some() {
        return;
    }
    let (group, t) = locate(&s.groups, &s.selected).unwrap();
    let editor = Editor {
        device: if group.local {
            format!("本机 · {}", group.agent)
        } else {
            format!("远程 · {}", agent_title(&s.groups, group))
        },
        mode: Mode::Existing {
            id: t.id.clone(),
            binding: s.binding.clone().unwrap(),
            version: t.appearance_version.unwrap(),
        },
        name: TextEdit::new(&t.name),
        icons: IconPicker::new(&t.icon, false, s.session_images.get(&t.icon)),
    };
    show(s, tx, editor);
}

impl Editor {
    fn is_new(&self) -> bool {
        matches!(self.mode, Mode::New { .. })
    }

    fn name_key(&self) -> &'static str {
        if self.is_new() {
            "session-name"
        } else {
            "appearance-name"
        }
    }

    fn key(&self, part: &str) -> String {
        let prefix = if self.is_new() {
            "create"
        } else {
            "appearance"
        };
        format!("{prefix}-{part}")
    }
}

fn show(s: &mut Desktop, tx: &mut Tx, editor: Editor) {
    s.error.clear();
    s.menu = None;
    s.usage_open = false;
    // Keep focus inside the dialog without starting a text edit or selecting the name.
    tx.focus(editor.key("title"), false);
    s.appearance = Some(editor);
}

pub(super) fn valid_title(title: &str) -> bool {
    (1..=64).contains(&title.chars().count())
        && !title
            .chars()
            .any(|c| c.is_control() || matches!(c, '\u{2028}'..='\u{202e}'|'\u{2066}'..='\u{2069}'))
}
fn title_problem(title: &str) -> Option<&'static str> {
    if title.is_empty() {
        Some("请输入会话名称。")
    } else if !valid_title(title) {
        Some("请使用不超过 64 个字符的单行名称。")
    } else {
        None
    }
}

// The field, picker and submit gesture are shared. Only creation can resolve
// a name to another session. Editing always targets the captured session ID.
enum Intent<'a> {
    Create(&'a CreateTarget),
    Open(&'a crate::wire::Session),
    Save {
        id: &'a str,
        binding: &'a str,
        version: u64,
    },
    Unchanged,
    Problem(&'static str),
}

fn intent<'a>(s: &'a Desktop, edit: &'a Editor) -> Intent<'a> {
    let title = edit.name.text.trim();
    match &edit.mode {
        Mode::New { target } => create::intent(s, target, title),
        Mode::Existing {
            id,
            binding,
            version,
        } => {
            let entry = locate(&s.groups, id).map(|(_, t)| t);
            if id != &s.selected
                || s.archived()
                || s.binding.as_ref() != Some(binding)
                || entry.and_then(|t| t.appearance_version) != Some(*version)
            {
                return Intent::Problem("会话已变化，请取消后重新打开。");
            }
            if let Some(error) = title_problem(title) {
                return Intent::Problem(error);
            }
            if entry.is_some_and(|t| t.name == title && t.icon == edit.icons.icon) {
                return Intent::Unchanged;
            }
            Intent::Save {
                id,
                binding,
                version: *version,
            }
        }
    }
}

fn submit(s: &mut Desktop) {
    let Some(edit) = &s.appearance else { return };
    if s.working || edit.icons.loading() {
        return;
    }
    let title = edit.name.text.trim();
    let action = match intent(s, edit) {
        Intent::Create(target) => Action::CreateSession {
            target: target.clone(),
            name: title.into(),
            icon: edit.icons.icon.clone(),
        },
        Intent::Open(t) => Action::Open(t.id.clone()),
        Intent::Save {
            id,
            binding,
            version,
        } => Action::Appearance {
            id: id.into(),
            binding: binding.into(),
            version,
            name: title.into(),
            icon: edit.icons.icon.clone(),
        },
        Intent::Problem(_) | Intent::Unchanged => return,
    };
    s.error.clear();
    s.working = true;
    s.ctl.request(action);
}

pub(super) fn preview(edit: &IconPicker) -> El {
    match &edit.upload {
        Some((key, p)) if *key == edit.icon => picture(p, CONTROL_LARGE),
        _ => row()
            .size(CONTROL_LARGE, CONTROL_LARGE)
            .center()
            .radius(RADIUS_FIELD)
            .fill(c(TINT))
            .child(icon(choice(&edit.icon).2, 21.).color(c(INK))),
    }
}
// Keep the thumbnail borderless and the surrounding hit area the size of a preset.
fn uploaded_icon(edit: &IconPicker, busy: bool) -> Option<El> {
    let (key, pixels) = edit.upload.as_ref()?;
    let item = row()
        .key("appearance-custom")
        .role("button")
        .label(if key == &edit.icon {
            "使用这张图片，已选中"
        } else {
            "使用这张图片"
        })
        .help("使用这张图片")
        .size(CONTROL_LARGE, CONTROL_LARGE)
        .center()
        .radius(RADIUS_FIELD)
        .child(picture(pixels, CONTROL_SMALL).key("appearance-thumbnail"));
    if busy {
        return Some(item.aria_disabled(true));
    }
    Some(
        item.focusable(true)
            .cursor(rune::Cursor::Pointer)
            .on_press(|s: &mut Desktop| {
                if !s.working
                    && let Some(e) = active(s)
                    && e.loading.is_none()
                    && let Some((key, _)) = &e.upload
                {
                    e.icon = key.clone();
                    e.feedback = None;
                }
            }),
    )
}
pub(super) fn library(edit: &IconPicker, busy: bool) -> El {
    let mut tabs = row()
        .w_full()
        .gap(SPACE_XS)
        .padding(SPACE_XS)
        .fill(c(SIDEBAR))
        .radius(RADIUS_ROW);
    for (index, &title) in CATEGORIES.iter().enumerate() {
        let selected = index == edit.category;
        let tab = row()
            .key(format!("appearance-group-{index}"))
            .role("button")
            .label(format!(
                "{title}{}",
                if selected { "，当前分类" } else { "" }
            ))
            .w(0.)
            .grow(1.)
            .h(CONTROL_SMALL)
            .center()
            .radius(RADIUS_ROW)
            .fill(c(if selected { WHITE } else { SIDEBAR }))
            .child(label(
                title,
                TYPE_UI,
                if selected { WEIGHT_SELECTED } else { WEIGHT_UI },
                if selected { INK } else { SUB },
            ));
        tabs = tabs.child(if busy {
            tab.aria_disabled(true)
        } else {
            tab.focusable(true)
                .cursor(rune::Cursor::Pointer)
                .hover(c(if selected { WHITE } else { COLOR_HOVER }))
                .on_press(move |s: &mut Desktop| {
                    if !s.working
                        && let Some(e) = active(s)
                        && e.loading.is_none()
                    {
                        e.category = index;
                    }
                })
        });
    }
    let start = edit.category * PAGE_SIZE;
    let mut choices = col().w_full().gap(SPACE_SM);
    for lane in ICONS[start..start + PAGE_SIZE].chunks(8) {
        let mut line = row().w_full().gap(SPACE_SM);
        for &(key, title, mark) in lane {
            line = line.child(preset(edit, busy, (key, title, mark)).grow(1.));
        }
        choices = choices.child(line);
    }
    let mut files = row().w_full().items_center().gap(SPACE_SM);
    if let Some(thumbnail) = uploaded_icon(edit, busy) {
        files = files.child(thumbnail);
    }
    let action = if edit.loading.is_some() {
        "处理中…"
    } else if edit.upload.is_some() {
        "更换图片"
    } else {
        "上传图标"
    };
    files = files
        .child(if busy {
            button_face("appearance-upload", action, false).aria_disabled(true)
        } else {
            button("appearance-upload", action, false, upload)
        })
        .child(
            label("PNG、JPG 或 WebP，最大 5 MB", TYPE_NOTE, WEIGHT_UI, SUB)
                .shrink()
                .wrap(),
        );
    col()
        .w_full()
        .gap(SPACE_MD)
        .child(tabs)
        .child(choices)
        .child(files)
}
fn preset(
    edit: &IconPicker,
    busy: bool,
    (key, title, mark): (&'static str, &'static str, &'static Icon),
) -> El {
    let selected = key == edit.icon;
    let item = row()
        .key(format!("appearance-icon-{key}"))
        .role("button")
        .label(format!("{title}{}", if selected { "，已选中" } else { "" }))
        .help(title)
        .size(CONTROL_LARGE, CONTROL_LARGE)
        .center()
        .radius(RADIUS_FIELD)
        .fill(c(if selected { ACTION } else { SIDEBAR }))
        .child(icon(mark, 18.).color(c(if selected { WHITE } else { SUB })));
    if busy {
        item
    } else {
        item.focusable(true)
            .cursor(rune::Cursor::Pointer)
            .hover(c(if selected { ACTION } else { COLOR_HOVER }))
            .on_press(move |s: &mut Desktop| {
                if !s.working
                    && let Some(e) = active(s)
                    && e.loading.is_none()
                {
                    e.icon = key.into();
                    e.feedback = None;
                }
            })
    }
}
