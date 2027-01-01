//! An explicit Save As is the only destination. No remote request can
//! select a path, run the Windows shell or overwrite an existing file.
use super::*;
use crate::{
    account::{Command, download::Request},
    wire::projects::{DownloadFile, suggested_name},
};
use std::path::PathBuf;

const STALE: &str = "主机连接已变化，请刷新后重新下载。";
const INTERRUPTED: &str = "下载中断，请重试。";

enum Event {
    Progress(u64, u64),
    Complete(Result<DownloadFile, String>),
}

enum Phase {
    Saving(Receiver<Event>, String),
    Done(PathBuf),
    Failed(String),
}

pub(super) struct Job {
    file: Branch,
    root: String,
    attempt: u64,
    phase: Phase,
}

fn source<'a>(groups: &'a [Group], file: &Branch) -> Option<&'a Project> {
    let group = current(groups, &file.owner, &file.binding)?;
    if group.local || !group.project_download {
        return None;
    }
    group.projects.iter().find(|p| p.id == file.project)
}

impl Job {
    pub(super) fn refresh(&mut self, groups: &[Group]) {
        if matches!(self.phase, Phase::Saving(..))
            && source(groups, &self.file).is_none_or(|p| p.path != self.root)
        {
            self.phase = Phase::Failed(STALE.into());
        }
    }
}

pub(super) fn choose(s: &mut Desktop, tx: &mut Tx, file: Branch) {
    let Some(p) = source(&s.groups, &file) else {
        return;
    };
    let root = p.path.clone();
    let Some(name) = file.parts.last() else {
        return;
    };
    if !s.ctl.authorized() {
        return;
    }
    if let Some(Job {
        phase: Phase::Saving(_, note),
        ..
    }) = &mut s.projects.download
    {
        *note = "请等当前下载完成，或先取消下载。".into();
        return;
    }
    let attempt = s.login.attempt;
    tx.save_file(
        rune::FileDialogOptions {
            title: "下载远程项目文件".into(),
            file_name: Some(suggested_name(name).into()),
            add_to_recent: false,
            ..Default::default()
        },
        move |s: &mut Desktop, selection, tx| {
            if !s.ctl.authorized()
                || s.login.attempt != attempt
                || matches!(
                    s.projects.download,
                    Some(Job {
                        phase: Phase::Saving(..),
                        ..
                    })
                )
            {
                return;
            }
            let phase = match selection {
                Ok(None) => return,
                Err(_) => Phase::Failed("无法选择保存位置。".into()),
                Ok(_) if source(&s.groups, &file).is_none_or(|p| p.path != root) => {
                    Phase::Failed(STALE.into())
                }
                Ok(Some(dest)) => {
                    let sender = s.login.sender.clone();
                    let q = Request {
                        owner: file.owner.clone(),
                        binding: file.binding.clone(),
                        project: file.project.clone(),
                        parts: file.parts.clone(),
                        offset: 0,
                    };
                    let (send, rx) = mpsc::sync_channel(1);
                    let _ = thread::Builder::new()
                        .name("project-download".into())
                        .spawn(move || {
                            let result = transfer(dest, q, attempt, sender, &send)
                                .map_err(|e| e.to_string());
                            let _ = send.send(Event::Complete(result));
                        });
                    tx.wake_after(Duration::from_millis(40));
                    Phase::Saving(rx, "正在下载…".into())
                }
            };
            s.projects.download = Some(Job {
                file,
                root,
                attempt,
                phase,
            });
        },
    );
}

// Each new request goes through the login worker. Dropping the receiver
// cancels the transfer, including a completed file awaiting publication.
fn transfer(
    dest: PathBuf,
    mut q: Request,
    attempt: u64,
    sender: Option<mpsc::Sender<Command>>,
    send: &mpsc::SyncSender<Event>,
) -> Result<DownloadFile> {
    let sender = sender.ok_or_else(|| anyhow!(INTERRUPTED))?;
    let mut out = DownloadFile::create(dest)?;
    let mut expected = None;
    let mut written = 0;
    loop {
        let (reply, rx) = mpsc::sync_channel(1);
        sender
            .send(Command::Download(attempt, q.clone(), reply))
            .map_err(|_| anyhow!(INTERRUPTED))?;
        let part = rx
            .recv()
            .map_err(|_| anyhow!(INTERRUPTED))?
            .map_err(|e| anyhow!(e))?;
        let version = (part.size, part.version);
        if expected.as_ref().is_some_and(|first| first != &version) {
            anyhow::bail!("远程文件已变化，请重新下载。");
        }
        expected = Some(version);
        out.append(&part.bytes)?;
        written += part.bytes.len() as u64;
        if written == part.size {
            out.finish()?;
            return Ok(out);
        }
        send.send(Event::Progress(written, part.size))
            .map_err(|_| anyhow!(INTERRUPTED))?;
        q.offset += 1;
    }
}

pub(super) fn poll(s: &mut Desktop, tx: &mut Tx) -> bool {
    let Some(job) = &mut s.projects.download else {
        return false;
    };
    if !s.ctl.authorized() || job.attempt != s.login.attempt {
        s.projects.download = None;
        return true;
    }
    job.refresh(&s.groups);
    let Phase::Saving(rx, note) = &mut job.phase else {
        return false;
    };
    match rx.try_recv() {
        Ok(Event::Progress(n, size)) => {
            *note = format!(
                "正在下载 {}% · {:.1} MiB",
                n * 100 / size,
                size as f64 / 1048576.
            );
            tx.wake_after(Duration::from_millis(40));
        }
        Ok(Event::Complete(result)) => {
            job.phase = match result.and_then(|file| file.publish().map_err(|e| e.to_string())) {
                Ok(path) => Phase::Done(path),
                Err(msg) => Phase::Failed(msg),
            };
        }
        Err(TryRecvError::Empty) => {
            tx.wake_after(Duration::from_millis(40));
            return false;
        }
        Err(TryRecvError::Disconnected) => job.phase = Phase::Failed(INTERRUPTED.into()),
    }
    true
}

pub(super) fn status(s: &Desktop) -> Option<El> {
    let job = s.projects.download.as_ref()?;
    let name = job.file.parts.last()?;
    let mut bar = row().w_full().gap(SPACE_XS).items_center();
    let (note, color) = match &job.phase {
        Phase::Saving(_, text) => {
            bar = bar.child(spinner(12., SUB));
            (text.as_str(), SUB)
        }
        Phase::Done(_) => ("已下载到本机", SUB),
        Phase::Failed(msg) => (msg.as_str(), DANGER),
    };
    let mut actions = row().w_full().gap(SPACE_SM).items_center();
    if let Phase::Done(path) = &job.phase {
        let path = path.clone();
        actions = actions.child(external::link(
            "download-reveal",
            "打开文件夹",
            move |_, tx| {
                let _ = tx.reveal_path(&path);
            },
        ));
    } else if matches!(job.phase, Phase::Failed(_)) && source(&s.groups, &job.file).is_some() {
        let file = job.file.clone();
        actions = actions.child(external::link(
            "download-retry",
            "重新下载",
            move |s, tx| choose(s, tx, file.clone()),
        ));
    }
    let close = if matches!(job.phase, Phase::Saving(..)) {
        "取消下载"
    } else {
        "关闭"
    };
    actions = actions.child(external::link("download-close", close, |s, _| {
        s.projects.download = None
    }));
    Some(
        col()
            .key("project-download-status")
            .w_full()
            .padding(SPACE_SM)
            .radius(RADIUS_ROW)
            .fill(c(WHITE))
            .child(
                bar.child(
                    label(name, TYPE_UI, WEIGHT_CONTROL, INK)
                        .min_w(0.)
                        .grow(1.)
                        .max_lines(1)
                        .elide_middle()
                        .help(name),
                ),
            )
            .child(label(note, TYPE_NOTE, WEIGHT_NOTE, color).wrap())
            .child(actions),
    )
}
