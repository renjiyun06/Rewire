//! The active document belongs to this Windows profile. Only the desktop
//! confirmation handler can commit a replacement. Chat can suggest a patch.
use crate::process::wide;
use anyhow::{Context, Result, ensure};
use serde::Deserialize;
use std::{
    fs,
    io::{self, Write},
    os::windows::fs::MetadataExt,
    path::Path,
};
use windows_sys::Win32::Storage::FileSystem::{FILE_ATTRIBUTE_REPARSE_POINT, MoveFileW};

pub const DEFAULT: &[u8] = crate::DEFAULT_GUIDE;
const NAME: &str = "AGENTS.md";
const MARKER: &str = "REWIRE_AGENTS_EDIT ";

fn regular(meta: &fs::Metadata) -> bool {
    meta.file_attributes() & FILE_ATTRIBUTE_REPARSE_POINT == 0
}

fn check_directory(workspace: &Path) -> Result<()> {
    for dir in [workspace, workspace.parent().context("工作目录无效")?] {
        let m = fs::symlink_metadata(dir)?;
        ensure!(
            m.is_dir() && regular(&m),
            "工作目录或应用目录是链接，无法安全修改。"
        );
    }
    Ok(())
}

fn read_file(path: &Path) -> Result<Option<Vec<u8>>> {
    match fs::symlink_metadata(path) {
        Ok(m) => {
            ensure!(m.is_file() && regular(&m), "目标不是普通文件，未作更改。");
            Ok(Some(fs::read(path)?))
        }
        Err(e) if e.kind() == io::ErrorKind::NotFound => Ok(None),
        Err(e) => Err(e.into()),
    }
}

pub fn current(workspace: &Path) -> Result<Option<Vec<u8>>> {
    check_directory(workspace)?;
    read_file(&workspace.join(NAME))
}

// Fully stage content before publication. MoveFileW without replace prevents a
// first launch from clobbering a file created concurrently.
fn publish(path: &Path, bytes: &[u8], replace: bool) -> io::Result<()> {
    let tmp = path.with_file_name(format!(".rewire-{}.tmp", uuid::Uuid::new_v4()));
    let mut file = fs::File::create_new(&tmp)?;
    let result = (move || {
        file.write_all(bytes)?;
        file.sync_all()?;
        Ok::<_, io::Error>(())
    })()
    .and_then(|_| {
        if replace {
            fs::rename(&tmp, path)
        } else if unsafe { MoveFileW(wide(&tmp).as_ptr(), wide(path).as_ptr()) } != 0 {
            Ok(())
        } else {
            Err(io::Error::last_os_error())
        }
    });
    if result.is_err() {
        let _ = fs::remove_file(&tmp);
    }
    result
}

pub fn install_first(workspace: &Path) -> Result<()> {
    check_directory(workspace)?;
    let path = workspace.join(NAME);
    if path.try_exists()? {
        return Ok(());
    }
    match publish(&path, DEFAULT, false) {
        Err(e) if e.kind() == io::ErrorKind::AlreadyExists && path.is_file() => Ok(()),
        result => result.context("无法准备工作目录中的 AGENTS.md"),
    }
}

#[derive(Clone, Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Edit {
    pub before: String,
    pub after: String,
}

#[derive(Clone, Debug)]
pub enum Source {
    Default,
    Chat(Edit),
}

#[derive(Clone, Debug)]
pub struct Change {
    pub source: Source,
    original: Option<Vec<u8>>,
    pub next: Vec<u8>,
}

impl Change {
    pub fn prepare(workspace: &Path, source: Source) -> Result<Self> {
        let original = current(workspace)?;
        let next = match &source {
            Source::Default => DEFAULT.to_vec(),
            Source::Chat(edit) => {
                let old = std::str::from_utf8(
                    original
                        .as_deref()
                        .context("本机缺少 AGENTS.md，请先恢复默认版。")?,
                )
                .context("本机文件需使用 UTF-8 编码。")?;
                ensure!(
                    !edit.after.contains('\0') && !edit.before.contains('\0'),
                    "修改内容无效。"
                );
                let nl = if old.contains("\r\n") { "\r\n" } else { "\n" };
                let normalize = |s: &str| s.replace("\r\n", "\n").replace('\n', nl);
                let (before, after) = (normalize(&edit.before), normalize(&edit.after));
                let new = if before.is_empty() {
                    ensure!(!after.trim().is_empty(), "没有可追加的内容。");
                    let sep = if old.is_empty() || old.ends_with('\n') {
                        ""
                    } else {
                        nl
                    };
                    format!("{old}{sep}{}{nl}", after.trim_end_matches(['\r', '\n']))
                } else {
                    ensure!(
                        old.find(&before).is_some() && old.find(&before) == old.rfind(&before),
                        "原文无法唯一定位，请根据当前文件重新提出修改。"
                    );
                    old.replacen(&before, &after, 1)
                };
                ensure!(!new.trim().is_empty(), "会话修改不能清空整份文件。");
                new.into_bytes()
            }
        };
        ensure!(
            original.as_deref() != Some(next.as_slice()),
            "内容已一致，无需覆盖。"
        );
        Ok(Self {
            source,
            original,
            next,
        })
    }

    pub fn check(&self, workspace: &Path) -> Result<()> {
        ensure!(
            current(workspace)? == self.original,
            "文件已在其他位置修改，请撤销待保存的文件改动并重新查看。"
        );
        Ok(())
    }

    pub fn confirm(&self, workspace: &Path) -> Result<()> {
        self.check(workspace)?;
        publish(&workspace.join(NAME), &self.next, self.original.is_some())
            .context("保存失败，请检查本机文件是否可写。")?;
        Ok(())
    }
}

// The proposed patch never goes into the shared service's chat history.
// A malformed or ambiguous patch cannot produce a desktop write.
pub fn split_answer(workspace: &Path, answer: String) -> (String, Option<Change>) {
    let Some(at) = answer
        .find(MARKER)
        .filter(|i| *i == 0 || answer[..*i].ends_with('\n'))
    else {
        return (answer, None);
    };
    let payload = &answer[at + MARKER.len()..];
    let change = serde_json::from_str::<Edit>(payload.trim())
        .context("建议的格式无效。")
        .and_then(|edit| Change::prepare(workspace, Source::Chat(edit)));
    let summary = answer[..at].trim_end();
    match change {
        Ok(change) => {
            let note = "请在「本机设置」中查看 AGENTS.md 建议，选用后点底部「保存」。";
            let reply = if summary.is_empty() {
                note.into()
            } else {
                format!("{summary}\n\n{note}")
            };
            (reply, Some(change))
        }
        Err(e) => (format!("未生成 AGENTS.md 修改建议。{e}"), None),
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;
    struct Trial(PathBuf);
    impl Trial {
        fn new() -> Result<Self> {
            let ws = std::env::temp_dir()
                .join(format!("Rewire-Guide-{}", uuid::Uuid::new_v4()))
                .join("workspace");
            fs::create_dir_all(&ws)?;
            Ok(Self(ws))
        }
    }
    impl Drop for Trial {
        fn drop(&mut self) {
            let _ = fs::remove_file(self.0.join(NAME));
            let _ = fs::remove_dir(&self.0);
            let _ = fs::remove_dir(self.0.parent().unwrap());
        }
    }

    #[test]
    fn first_install_exposes_call_and_image_rules_in_the_editable_guide() -> Result<()> {
        let trial = Trial::new()?;
        install_first(&trial.0)?;
        let visible = fs::read_to_string(trial.0.join(NAME))?;
        assert_eq!(visible.as_bytes(), DEFAULT);
        for term in [
            "object-v1",
            "Rewire call: '<请求编号>'",
            "继续",
            "call cancelRequested",
            "call isDone",
            "call textExpected",
            "replyTo:",
            "answerMixed:using:",
            "attachmentAt:",
            "return:",
            "failWith:",
            "用户明确授权保存共享镜像",
            "单独命名的 Pharo 进程",
            MARKER,
        ] {
            assert!(visible.contains(term), "Missing in AGENTS.md: {term}");
        }
        Ok(())
    }

    #[test]
    fn reset_requires_confirmation_and_never_copies_or_rotates_files() -> Result<()> {
        let trial = Trial::new()?;
        let ws = &trial.0;
        let old = b"\xef\xbb\xbf# My local file\r\n\r\n";
        fs::write(ws.join(NAME), old)?;
        install_first(ws)?;
        drop(Change::prepare(ws, Source::Default)?);
        assert_eq!(fs::read(ws.join(NAME))?, old);
        Change::prepare(ws, Source::Default)?.confirm(ws)?;
        assert_eq!(fs::read(ws.join(NAME))?, DEFAULT);
        assert_eq!(fs::read_dir(ws.parent().unwrap())?.count(), 1);
        assert_eq!(fs::read_dir(ws)?.count(), 1);
        assert!(Change::prepare(ws, Source::Default).is_err());
        Ok(())
    }
    #[test]
    fn stale_edits_refused_and_existing_user_files_untouched() -> Result<()> {
        let trial = Trial::new()?;
        let ws = &trial.0;
        let path = ws.join(NAME);
        let change = Change::prepare(ws, Source::Default)?;
        fs::write(&path, "")?;
        assert!(change.confirm(ws).is_err());
        let change = Change::prepare(ws, Source::Default)?;
        fs::write(&path, "newer")?;
        assert!(change.confirm(ws).is_err());
        assert_eq!(fs::read(&path)?, b"newer");
        let user_file = ws.with_file_name("AGENTS.previous.md");
        fs::write(&user_file, "user-owned")?;
        Change::prepare(ws, Source::Default)?.confirm(ws)?;
        assert_eq!(fs::read(&user_file)?, b"user-owned");
        fs::remove_file(&user_file)?;
        Ok(())
    }
    #[test]
    fn proposal_is_local_literal_and_never_automatic() -> Result<()> {
        let trial = Trial::new()?;
        let ws = &trial.0;
        let path = ws.join(NAME);
        fs::write(&path, "正文\r\n约定\r\n简短\r\n")?;
        let (reply, draft) = split_answer(
            ws,
            "已准备\nREWIRE_AGENTS_EDIT {\"before\":\"约定\\n简短\",\"after\":\"约定\\n明确\"}"
                .into(),
        );
        assert!(!reply.contains("简短") && !reply.contains(MARKER));
        assert_eq!(fs::read_to_string(&path)?, "正文\r\n约定\r\n简短\r\n");
        draft.unwrap().confirm(ws)?;
        assert_eq!(fs::read_to_string(&path)?, "正文\r\n约定\r\n明确\r\n");
        let (_, append) = split_answer(
            ws,
            "REWIRE_AGENTS_EDIT {\"before\":\"\",\"after\":\"补充\"}".into(),
        );
        append.unwrap().confirm(ws)?;
        assert_eq!(
            fs::read_to_string(&path)?,
            "正文\r\n约定\r\n明确\r\n补充\r\n"
        );
        for data in [
            r#"{"before":"missing","after":"x"}"#,
            r#"{"before":"\n","after":"x"}"#,
            r#"{"before":"","after":"x","path":"elsewhere"}"#,
            "not json",
        ] {
            let (answer, change) = split_answer(ws, format!("note\n{MARKER}{data}"));
            assert!(change.is_none());
            assert!(!answer.contains(data));
        }
        let (plain, none) = split_answer(ws, "普通回复".into());
        assert!(none.is_none());
        assert_eq!(plain, "普通回复");
        Ok(())
    }
}
