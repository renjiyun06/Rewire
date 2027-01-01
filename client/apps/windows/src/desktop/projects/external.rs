//! Local gestures only. A remote project may have an identical drive/path.
//! Keep its names out of both the local filesystem and the Windows shell.
use super::*;
use std::{
    ffi::OsString,
    os::windows::ffi::OsStringExt,
    path::{Path, PathBuf},
};

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub(super) enum Open {
    Direct,
    Image,
    Table,
    Editor,
}

// This is deliberately independent of the much larger *icon* catalogue.
// Unknown extensions, macros, installers, links and scripts never dispatch
// through Windows file associations. Scripts go to an explicit text editor.
pub(super) fn route(name: &str) -> Option<Open> {
    if name
        .chars()
        .any(|c| matches!(c, '\u{202a}'..='\u{202e}' | '\u{2066}'..='\u{2069}'))
    {
        return None;
    }
    let ext = Path::new(name).extension()?.to_str()?.to_ascii_lowercase();
    match ext.as_str() {
        "pdf" | "ofd" | "epub" | "caj" | "rtf" | "doc" | "docx" | "wps" | "odt" | "xls"
        | "xlsx" | "et" | "ods" | "ppt" | "pptx" | "pps" | "ppsx" | "dps" | "odp" | "gif"
        | "bmp" | "tif" | "tiff" | "heic" | "heif" | "avif" | "ico" | "dng" | "cr3" | "nef"
        | "mp3" | "wav" | "m4a" | "aac" | "flac" | "ogg" | "opus" | "mp4" | "mov" | "mkv"
        | "avi" | "webm" | "wmv" | "m4v" | "zip" | "7z" | "rar" | "tar" | "gz" | "tgz" | "bz2"
        | "xz" | "zst" | "vsdx" | "drawio" | "xmind" | "mpp" | "psd" | "ai" | "cdr" | "dwg"
        | "dxf" | "step" | "stp" | "stl" | "obj" => Some(Open::Direct),
        "png" | "jpg" | "jpeg" | "webp" => Some(Open::Image),
        "csv" | "tsv" => Some(Open::Table),
        "md" | "markdown" | "txt" | "log" | "st" | "rs" | "c" | "cpp" | "h" | "hpp" | "cs"
        | "java" | "go" | "js" | "jsx" | "ts" | "tsx" | "py" | "sql" | "sh" | "ps1" | "bat"
        | "cmd" | "json" | "jsonl" | "yaml" | "yml" | "toml" | "xml" | "ini" | "html" | "htm"
        | "css" | "svg" | "mmd" | "mermaid" => Some(Open::Editor),
        _ => None,
    }
}

impl Open {
    pub(super) fn label(self) -> &'static str {
        match self {
            Self::Direct => "用本机默认应用打开只读副本",
            Self::Image => "用本机应用打开原图的只读副本",
            Self::Table => "用本机默认表格应用打开只读副本",
            Self::Editor => "用记事本打开只读副本",
        }
    }
}

struct Source {
    file: Branch,
    root: String,
}
impl Source {
    fn project<'a>(&self, groups: &'a [Group]) -> Option<&'a Project> {
        let g = current(groups, &self.file.owner, &self.file.binding).filter(|g| g.local)?;
        g.projects
            .iter()
            .find(|p| p.id == self.file.project && p.path == self.root)
    }
}

enum Phase {
    Copying(Receiver<Result<PathBuf, String>>, Option<Open>),
    Ready(PathBuf, &'static str),
    Failed(String),
}

pub(super) struct Job {
    source: Source,
    phase: Phase,
}

impl Job {
    pub(super) fn current(&self, groups: &[Group]) -> bool {
        self.source.project(groups).is_some()
    }
    fn name(&self) -> &str {
        self.source.file.parts.last().unwrap()
    }
}

pub(super) fn open(s: &mut Desktop, tx: &mut Tx, file: Branch, how: Open) {
    let Some(g) = current(&s.groups, &file.owner, &file.binding).filter(|g| g.local) else {
        return;
    };
    let Some(project) = g.projects.iter().find(|p| p.id == file.project) else {
        return;
    };
    let Some(name) = file.parts.last() else {
        return;
    };
    if how != Open::Editor && route(name) != Some(how) {
        return;
    }
    let source = Source {
        file,
        root: project.path.clone(),
    };
    start(s, tx, source, Some(how), None)
}

fn start(
    s: &mut Desktop,
    tx: &mut Tx,
    source: Source,
    how: Option<Open>,
    save_as: Option<PathBuf>,
) {
    if !s.ctl.authorized()
        || s.projects
            .external
            .as_ref()
            .is_some_and(|j| j.source.file == source.file && matches!(j.phase, Phase::Copying(..)))
    {
        return;
    }
    let Some(project) = source.project(&s.groups).cloned() else {
        return;
    };
    let parts = source.file.parts.clone();
    let workspace = s.cfg.workspace.clone();
    let (sender, result) = mpsc::sync_channel(1);
    let _ = thread::Builder::new()
        .name("project-copy".into())
        .spawn(move || {
            let copy = project
                .copy_local_file(&workspace, &parts, save_as.as_deref())
                .map_err(|e| e.to_string());
            let _ = sender.send(copy);
        });
    s.projects.external = Some(Job {
        source,
        phase: Phase::Copying(result, how),
    });
    tx.wake_after(Duration::from_millis(30));
}

fn save(s: &mut Desktop, tx: &mut Tx) {
    let Some(job) = &s.projects.external else {
        return;
    };
    let file = job.source.file.clone();
    let root = job.source.root.clone();
    tx.save_file(
        rune::FileDialogOptions {
            title: "另存项目原件".into(),
            file_name: Some(job.name().into()),
            add_to_recent: false,
            ..Default::default()
        },
        move |s: &mut Desktop, result, tx| {
            let Some(job) = &mut s.projects.external else {
                return;
            };
            if file != job.source.file || root != job.source.root {
                return;
            }
            match result {
                Ok(Some(path)) => start(s, tx, Source { file, root }, None, Some(path)),
                Ok(None) => (),
                Err(_) => job.phase = Phase::Failed("无法选择保存位置。".into()),
            }
        },
    );
}

fn notepad() -> Option<PathBuf> {
    use windows_sys::Win32::System::SystemInformation::GetSystemDirectoryW;
    let mut buffer = [0u16; 260];
    // SAFETY: the length is the number of writable wide characters.
    let n = unsafe { GetSystemDirectoryW(buffer.as_mut_ptr(), buffer.len() as u32) } as usize;
    (n > 0 && n < buffer.len())
        .then(|| PathBuf::from(OsString::from_wide(&buffer[..n])).join("notepad.exe"))
}

// Queue the operating system action only here on the UI thread. Discard a
// late copy if the viewer was locked or its original registration changed.
pub(super) fn poll(s: &mut Desktop, tx: &mut Tx) -> bool {
    let Some(job) = &mut s.projects.external else {
        return false;
    };
    if !s.ctl.authorized() || !job.current(&s.groups) {
        s.projects.external = None;
        return true;
    }
    let Phase::Copying(rx, how) = &job.phase else {
        return false;
    };
    let path = match rx.try_recv() {
        Ok(Ok(path)) => path,
        Err(TryRecvError::Empty) => {
            tx.wake_after(Duration::from_millis(30));
            return false;
        }
        error => {
            job.phase = Phase::Failed(match error {
                Ok(Err(e)) => e,
                _ => "文件复制中断，请重试。".into(),
            });
            return true;
        }
    };
    let note = match how {
        None => "已另存",
        Some(Open::Editor) => {
            let key = path.clone();
            let queued = notepad().is_some_and(|app| {
                tx.open_paths_with_then(app, [&path], move |s: &mut Desktop, res, _| {
                    if res.is_err()
                        && let Some(Job {
                            phase: Phase::Ready(p, text),
                            ..
                        }) = &mut s.projects.external
                        && p == &key
                    {
                        *text = "记事本启动失败";
                    }
                })
                .is_ok()
            });
            if queued {
                "只读副本"
            } else {
                "记事本启动失败"
            }
        }
        Some(_) => {
            // Rune queues ShellExecuteEx on a worker. It doesn't report
            // missing associations back to Tx, so always offer the folder.
            if tx.open_path(&path).is_ok() {
                "只读副本。若未打开，可在文件夹中选择应用。"
            } else {
                "无法打开副本"
            }
        }
    };
    job.phase = Phase::Ready(path, note);
    true
}

pub(in crate::desktop) fn status(s: &Desktop) -> Option<El> {
    let job = s.projects.external.as_ref()?;
    let mut title = row().w_full().items_center().gap(SPACE_XS);
    let mut actions = row().w_full().items_center().gap(SPACE_SM);
    let (note, color) = match &job.phase {
        Phase::Copying(_, how) => {
            title = title.child(spinner(12., SUB));
            (
                if how.is_some() {
                    "准备只读副本"
                } else {
                    "正在另存"
                },
                SUB,
            )
        }
        Phase::Ready(path, note) => {
            let path = path.clone();
            actions = actions.child(link("project-reveal", "打开文件夹", move |_, tx| {
                let _ = tx.reveal_path(&path);
            }));
            (*note, SUB)
        }
        Phase::Failed(msg) => (msg.as_str(), DANGER),
    };
    if !matches!(job.phase, Phase::Copying(..)) {
        actions = actions.child(link("project-save-copy", "另存为", save));
    }
    let close = row()
        .key("project-copy-close")
        .role("button")
        .label("关闭文件提示并取消待打开操作")
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
        .child(icon(&CLOSE, CONTROL_ICON).color(c(SUB)))
        .on_press(|s: &mut Desktop| s.projects.external = None);
    title = title
        .child(
            label(job.name(), TYPE_UI, WEIGHT_CONTROL, INK)
                .min_w(0.)
                .grow(1.)
                .max_lines(1)
                .elide_middle()
                .help(job.name()),
        )
        .child(close);
    Some(
        col()
            .key("project-copy-status")
            .w_full()
            .padding(SPACE_SM)
            .radius(RADIUS_ROW)
            .fill(c(WHITE))
            .child(title)
            .child(label(note, TYPE_NOTE, WEIGHT_NOTE, color).wrap())
            .child(actions),
    )
}

pub(super) fn link(
    id: &'static str,
    caption: &'static str,
    action: impl Fn(&mut Desktop, &mut Tx) + 'static,
) -> El {
    row()
        .key(id)
        .role("button")
        .label(caption)
        .h(CONTROL_SMALL)
        .center()
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .radius(RADIUS_ROW)
        .hover(c(COLOR_HOVER))
        .child(label(caption, TYPE_NOTE, WEIGHT_CONTROL, ACTION))
        .on_press(action)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn stale_copy_cannot_launch_after_reconnect_root_change_or_logout() {
        use crate::desktop::tests::{fixture, update};
        for change in ["binding", "root", "remote", "logout"] {
            let (mut s, _rx) = fixture();
            s.receive(update(Some("a"), true));
            let g = &mut s.groups[0];
            g.project_binding = Some("original".into());
            g.projects.push(Project {
                id: "p".into(),
                name: "资料".into(),
                icon: "book".into(),
                icon_version: 0,
                path: r"C:\work".into(),
            });
            let (tx, rx) = mpsc::sync_channel(1);
            let job = Job {
                source: Source {
                    root: g.projects[0].path.clone(),
                    file: Branch {
                        owner: agent_id(g).into(),
                        binding: "original".into(),
                        project: "p".into(),
                        parts: vec!["demo.pdf".into()],
                    },
                },
                phase: Phase::Copying(rx, Some(Open::Direct)),
            };
            assert!(job.current(&s.groups));
            s.projects.external = Some(job);
            tx.send(Ok(PathBuf::from(r"C:\temp\demo.pdf"))).unwrap();
            match change {
                "binding" => s.groups[0].project_binding = Some("new".into()),
                "root" => s.groups[0].projects[0].path = r"C:\elsewhere".into(),
                "remote" => s.groups[0].local = false,
                _ => s.ctl.panel_access(false),
            }
            let mut rt = rune::Runtime::new(s, view, (740., 535.), rune::Env::new(true, 1.));
            rt.update(|s, tx| assert!(poll(s, tx)));
            assert!(rt.state.projects.external.is_none());
            assert!(rt.take_path_requests().is_empty());
        }
    }

    #[test]
    fn only_known_types_use_default_apps() {
        for name in [
            "合同.PDF",
            "报告.wps",
            "表格.XlsX",
            "规划.ppt",
            "展示.pptx",
            "讲稿.PPSX",
            "相片.heic",
            "视频.mp4",
            "会议.wav",
            "包.tar.gz",
            "notes.7z",
            "图.dwg",
        ] {
            assert_eq!(route(name), Some(Open::Direct), "{name}");
        }
        for name in ["a.png", "a.JPG", "a.Jpeg", "a.WebP"] {
            assert_eq!(route(name), Some(Open::Image));
        }
        for name in ["a.CSV", "表.tsv"] {
            assert_eq!(route(name), Some(Open::Table));
        }
        for name in [
            "a.ps1",
            "run.BAT",
            "script.cmd",
            "view.js",
            "a.st",
            "a.html",
            "art.svg",
        ] {
            assert_eq!(route(name), Some(Open::Editor));
        }
        for name in [
            "test",
            "a.Pdf.Exe",
            "b.LNK",
            "c.url",
            "d.reg",
            "e.COm",
            "x.xlsm",
            "a.pptm",
            "b.docm",
            "c.jar",
            "d.msi",
            "a.dll",
            "x.scr",
            "a.pdf.",
            "name\u{202e}a.pdf",
            "test.image",
        ] {
            assert_eq!(route(name), None, "{name}");
        }
    }
}
