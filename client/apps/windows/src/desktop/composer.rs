//! Rune pill ranges are UTF-8 byte offsets. Build the payload from the live
//! document, never from the order of file dialogs or recording completions.
use super::*;
use crate::wire::{MediaBytes, Outgoing, Part};
use recording::{Capture, FRAME_MS, Meter, Phase, Playback};
use std::{
    io::{Read, Write},
    path::PathBuf,
    sync::mpsc::{self, Receiver, TryRecvError},
    time::{Duration, Instant},
};

const LIMIT: usize = 8 * 1024 * 1024;
const MAX_ATTACHMENTS: usize = 16;
const LIMIT_MESSAGE: &str = "最多 16 个附件，普通文件合计不超过 8 MiB。";
pub(super) fn file_icon(name: &str) -> &'static Icon {
    match name
        .rsplit_once('.')
        .map(|(_, x)| x.to_ascii_lowercase())
        .as_deref()
        .unwrap_or("")
    {
        "pdf" => &PDF,
        "xls" | "xlsx" | "csv" | "ods" | "tsv" => &SHEET,
        "ppt" | "pptx" | "odp" => &SLIDES,
        "zip" | "tar" | "rar" | "7z" | "gz" => &ARCHIVE,
        "jpg" | "jpeg" | "png" | "gif" | "webp" | "bmp" | "svg" | "heic" => &IMAGE,
        "mp3" | "wav" | "m4a" | "flac" | "aac" | "ogg" => &SOUND,
        "mp4" | "avi" | "mov" | "mkv" | "webm" => &MOVIE,
        "json" | "rs" | "go" | "js" | "ts" | "py" | "java" | "xml" | "sql" | "html" | "css" => {
            &CODE
        }
        _ => &FILE,
    }
}
fn time_label(ms: u64) -> String {
    clock_label(ms.div_ceil(1000))
}
fn clock_label(sec: u64) -> String {
    if sec >= 3600 {
        return format!("{:02}:{:02}:{:02}", sec / 3600, sec / 60 % 60, sec % 60);
    }
    format!("{:02}:{:02}", sec / 60, sec % 60)
}
fn compact(name: &str) -> String {
    if name.chars().count() <= 27 {
        return name.into();
    }
    format!(
        "{}…{}",
        name.chars().take(17).collect::<String>(),
        name.chars()
            .skip(name.chars().count() - 8)
            .collect::<String>()
    )
}
// The draft and history use the same visible label and Rune pill metrics.
// A manually selected audio file remains a file, regardless of its extension.
fn media_label(name: &str, millis: Option<u64>) -> String {
    match millis {
        Some(ms) => format!("语音 {}", time_label(ms)),
        None => compact(name),
    }
}
fn media_style(name: &str, voice: bool, playing: bool) -> rune::PillStyle {
    let glyph = if !voice {
        file_icon(name)
    } else if playing {
        &PAUSE
    } else {
        &PLAY
    };
    rune::PillStyle::new().bg(c(TINT)).fg(c(ACTION)).icon(glyph)
}
struct File {
    name: String,
    bytes: Arc<[u8]>,
    voice: bool,
}
struct Recorder {
    input: Capture,
    meter: Meter,
    last_sample: Instant,
    stalled: bool,
    at: usize,
    stopping: bool,
}
impl Recorder {
    fn finish(&mut self) {
        if !self.stopping {
            self.stopping = true;
            self.input.finish();
        }
    }
    fn new(input: Capture, at: usize) -> Self {
        Self {
            input,
            meter: Meter::default(),
            last_sample: Instant::now(),
            stalled: false,
            at,
            stopping: false,
        }
    }
    fn refresh(&mut self, now: Instant) -> bool {
        let meter = self.input.meter();
        let phase_changed = meter.phase != self.meter.phase;
        if phase_changed || meter.ms != self.meter.ms {
            self.last_sample = now;
        }
        // A silent microphone still produces samples. A stalled one does not.
        let stalled = meter.phase == Phase::Active
            && now.saturating_duration_since(self.last_sample) >= Duration::from_millis(1200);
        let changed = phase_changed
            || self.stalled != stalled
            || (self.meter.ms == 0) != (meter.ms == 0)
            || self.meter.ms / 1000 != meter.ms / 1000
            || self.meter.bars != meter.bars;
        self.stalled = stalled;
        self.meter = meter;
        changed
    }
    fn status(&self) -> String {
        let seconds = self.meter.ms / 1000;
        if self.stopping {
            "正在结束录音…".into()
        } else if self.meter.phase == Phase::Paused {
            format!("已暂停  {}", clock_label(seconds))
        } else if self.meter.phase == Phase::ResumeFailed {
            format!("无法继续，可重试或结束  {}", clock_label(seconds))
        } else if self.meter.phase == Phase::Pausing {
            "正在暂停…".into()
        } else if self.meter.phase == Phase::Resuming {
            "正在继续录音…".into()
        } else if self.stalled {
            format!("等待音频  {}", clock_label(seconds))
        } else if self.meter.ms == 0 {
            "正在启动麦克风…".into()
        } else {
            format!("正在录音  {}", clock_label(seconds))
        }
    }
}

#[cfg(test)]
pub(super) fn simulate(s: &mut Desktop) -> recording::SimulatedMic {
    let (input, mic) = recording::SimulatedMic::pair();
    s.media.recording = Some(Recorder::new(input, s.draft.focus));
    mic
}
#[test]
fn paused_time_is_frozen_and_never_looks_stalled() {
    let (input, mut mic) = recording::SimulatedMic::pair();
    let mut r = Recorder::new(input, 0);
    for _ in 0..25 {
        mic.feed(500);
    }
    let start = Instant::now();
    r.refresh(start);
    r.input.toggle_pause();
    r.input.toggle_pause();
    mic.acknowledge();
    assert!(mic.commands.try_recv().is_err());
    assert!(r.refresh(start + Duration::from_secs(1)));
    assert_eq!(r.status(), "已暂停  00:01");
    assert!(!r.refresh(start + Duration::from_secs(19000)));
    assert_eq!(r.status(), "已暂停  00:01");
    r.input.toggle_pause();
    mic.acknowledge();
    assert!(r.refresh(start + Duration::from_secs(19001)));
    assert_eq!(r.status(), "正在录音  00:01");
}
#[test]
fn time_labels_show_hours() {
    assert_eq!(time_label(300_000), "05:00");
    assert_eq!(time_label(3_600_000), "01:00:00");
    assert_eq!(time_label(recording::MAX_MS), "05:00:00");
}
#[test]
fn stalled_input_is_different_from_silence_and_recovers() {
    let (input, mut mic) = recording::SimulatedMic::pair();
    let mut recorder = Recorder::new(input, 0);
    assert!(recorder.status().contains("启动"));
    let start = recorder.last_sample;
    for n in 1..=25 {
        mic.feed(0);
        recorder.refresh(start + Duration::from_millis(FRAME_MS * n));
    }
    assert_eq!(recorder.status(), "正在录音  00:01");
    assert!(!recorder.refresh(start + Duration::from_millis(1100)));
    assert!(recorder.refresh(start + Duration::from_secs(3)));
    assert_eq!(recorder.status(), "等待音频  00:01");
    mic.feed(-8000);
    assert!(recorder.refresh(start + Duration::from_secs(4)));
    assert_eq!(recorder.status(), "正在录音  00:01");
    assert!(recorder.meter.bars[19] > 0);
}
fn volume_strip(meter: &Meter) -> El {
    let mut strip = row()
        .key("voice-meter")
        .role("img")
        .label("麦克风实时音量")
        .help("最近的声音在右侧，竖条越高，音量越大")
        .help_above()
        .h(CONTROL_SMALL)
        .px(SPACE_XS)
        .items_center()
        .gap(2.);
    for (i, level) in meter.bars.iter().enumerate() {
        let height = 3. + (18. * f32::from(*level) / 100.).round();
        let opacity = if *level == 0 {
            0.32
        } else {
            0.48 + i as f32 * 0.026
        };
        strip = strip.child(
            el().size(3., height)
                .radius(1.5)
                .fill(c(DANGER).alpha(opacity)),
        );
    }
    strip
}
enum Response {
    Files(usize, Vec<(String, Vec<u8>)>),
    Audio(String, Vec<u8>),
    Saved,
    Retried,
}
#[derive(Clone, Copy)]
enum Purpose {
    Attach,
    History,
}
struct Transfer {
    purpose: Purpose,
    result: Receiver<Result<Response>>,
}
#[cfg(test)]
pub(super) fn simulate_file(s: &mut Desktop) -> impl FnOnce() + use<> {
    let at = s.draft.focus;
    let (done, result) = mpsc::channel();
    s.media.transfer = Some(Transfer {
        purpose: Purpose::Attach,
        result,
    });
    move || {
        done.send(Ok(Response::Files(
            at,
            vec![("原稿.txt".into(), vec![1, 2, 3])],
        )))
        .unwrap()
    }
}
#[derive(Default)]
pub(super) struct State {
    files: HashMap<String, File>,
    recording: Option<Recorder>,
    playback: Option<Playback>,
    transfer: Option<Transfer>,
    pub(super) status: String,
}
impl State {
    pub fn suspend(&mut self) {
        // Stop the mic now. Its final samples and a file being read belong to
        // this draft. History playback must never restart when we switch back.
        if let Some(r) = self.recording.as_mut() {
            r.finish();
        }
        self.playback = None;
        if let Some(Transfer {
            purpose: Purpose::History,
            ..
        }) = self.transfer
        {
            self.transfer = None;
        }
    }
    pub fn inserting(&self) -> bool {
        self.recording.is_some()
            || matches!(
                self.transfer,
                Some(Transfer {
                    purpose: Purpose::Attach,
                    ..
                })
            )
    }
    pub fn busy(&self) -> bool {
        self.recording.is_some() || self.transfer.is_some()
    }
    fn playing(&self, id: &str) -> bool {
        self.playback
            .as_ref()
            .is_some_and(|p| p.id == id && !p.paused)
    }
    fn toggle(&mut self, id: &str) -> bool {
        if let Some(p) = self.playback.as_mut().filter(|p| p.id == id) {
            p.toggle();
            true
        } else {
            false
        }
    }
    fn play(&mut self, id: String, wave: Arc<[u8]>, tx: &mut Tx) {
        self.playback = None;
        match Playback::start(id, wave) {
            Ok(p) => {
                self.playback = Some(p);
                self.status.clear();
                tx.wake_after(Duration::from_millis(80));
            }
            Err(e) => self.status = e.into(),
        }
    }
}
fn lookup<'a>(s: &'a Desktop, id: &str) -> Option<&'a File> {
    s.media.files.get(id)
}
fn size(s: &Desktop) -> usize {
    s.draft
        .pills()
        .filter_map(|(_, id)| lookup(s, id))
        .filter(|f| !f.voice)
        .map(|f| f.bytes.len())
        .sum()
}
pub(super) fn too_long(s: &Desktop) -> bool {
    let mut pos = 0;
    let mut count = 0;
    for (range, _) in s.draft.pills() {
        count += s.draft.text[pos..range.start].chars().count();
        pos = range.end;
    }
    if pos == 0 {
        return s.draft.text.chars().nth(8000).is_some();
    }
    count + s.draft.text[pos..].chars().count() > 8000
}
pub(super) fn payload(s: &Desktop) -> Result<(String, Vec<Outgoing>)> {
    let mut parts = Vec::new();
    let mut text = String::new();
    let mut pos = 0;
    if s.draft.pills().next().is_none() {
        return Ok((s.draft.text.clone(), parts));
    }
    anyhow::ensure!(
        size(s) <= LIMIT && s.draft.pills().count() <= MAX_ATTACHMENTS,
        LIMIT_MESSAGE
    );
    for (range, id) in s.draft.pills() {
        if pos < range.start {
            let t = &s.draft.text[pos..range.start];
            text.push_str(t);
            parts.push(Outgoing::Text { text: t.into() });
        }
        let f = lookup(s, id).ok_or_else(|| anyhow!("附件已失效，请删除后重新添加。"))?;
        let data = MediaBytes(f.bytes.clone());
        let name = f.name.clone();
        parts.push(if f.voice {
            Outgoing::Voice { name, data }
        } else {
            Outgoing::File { name, data }
        });
        pos = range.end;
    }
    if pos < s.draft.text.len() {
        let t = &s.draft.text[pos..];
        text.push_str(t);
        parts.push(Outgoing::Text { text: t.into() });
    }
    Ok((text, parts))
}
pub(super) fn accepted(s: &mut Desktop, msg: &Message) {
    if payload(s).is_ok_and(|(text, parts)| msg.text == text && msg.parts == parts) {
        s.draft = TextEdit::new("");
        s.media.files.clear();
        s.media.playback = None;
        s.media.status.clear();
    }
}
pub(super) fn insert(
    s: &mut Desktop,
    at: usize,
    name: String,
    data: Vec<u8>,
    voice: bool,
) -> Result<()> {
    anyhow::ensure!(
        (voice || data.len() + size(s) <= LIMIT) && s.draft.pills().count() < MAX_ATTACHMENTS,
        LIMIT_MESSAGE
    );
    anyhow::ensure!(s.draft.text.is_char_boundary(at), "光标已改变，请重试。");
    let id = uuid::Uuid::new_v4().to_string();
    let millis = if voice {
        Some(recording::duration(&data).ok_or_else(|| anyhow!("语音格式无效"))?)
    } else {
        None
    };
    let label = media_label(&name, millis);
    // Keep removed data for undo within this draft, but bound inactive blobs.
    if s.media.files.values().map(|f| f.bytes.len()).sum::<usize>() + data.len() > 2 * LIMIT {
        s.media
            .files
            .retain(|k, _| s.draft.pills().any(|(_, id)| id == k));
    }
    s.draft.replace_with_pill(at..at, id.clone(), &label);
    s.media.files.insert(
        id,
        File {
            name,
            bytes: data.into(),
            voice,
        },
    );
    s.media.status.clear();
    Ok(())
}
fn insert_and_focus(
    s: &mut Desktop,
    tx: &mut Tx,
    at: usize,
    name: String,
    data: Vec<u8>,
    voice: bool,
) {
    match insert(s, at, name, data, voice) {
        Ok(()) => tx.focus(format!("draft-{}", s.selected), true),
        Err(e) => s.media.status = e.to_string(),
    }
}
pub(super) fn field(s: &Desktop, field: El) -> El {
    let selected = s.selected.clone();
    let styles: HashMap<String, rune::PillStyle> = s
        .draft
        .pills()
        .filter_map(|(_, id)| {
            let f = lookup(s, id)?;
            Some((
                id.into(),
                media_style(&f.name, f.voice, s.media.playing(id)),
            ))
        })
        .collect();
    field
        .read_only(s.media.busy())
        .on_input_paste(move |s: &mut Desktop, content, tx| {
            selected != s.selected || paste_attachment(s, content, tx)
        })
        .pill_style(move |id| styles.get(id).copied().unwrap_or_default())
        .on_pill_press(|s: &mut Desktop, id, _, tx| {
            if s.media.recording.is_some() {
                return true;
            }
            let Some(f) = lookup(s, id) else { return false };
            if f.voice {
                let bytes = f.bytes.clone();
                if !s.media.toggle(id) {
                    s.media.play(id.into(), bytes, tx);
                }
                true
            } else {
                false
            }
        })
}

fn run(
    s: &mut Desktop,
    tx: &mut Tx,
    purpose: Purpose,
    work: impl FnOnce() -> Result<Response> + Send + 'static,
) {
    if s.media.busy() {
        return;
    }
    let (done, rx) = mpsc::channel();
    if thread::Builder::new()
        .name("message-attachment".into())
        .spawn(move || {
            let _ = done.send(work());
        })
        .is_err()
    {
        s.media.status = "无法处理附件。".into();
        return;
    }
    s.media.transfer = Some(Transfer {
        purpose,
        result: rx,
    });
    s.media.status.clear();
    tx.wake_after(Duration::from_millis(40));
}
fn can_attach(s: &Desktop) -> bool {
    !s.working && !s.media.busy() && !s.selected.is_empty() && s.editor.is_none()
}

fn paste_attachment(s: &mut Desktop, content: &rune::ClipboardContent, tx: &mut Tx) -> bool {
    // Explorer can offer an image preview and text fallback for the same files.
    // Never infer file paths from text. Rune handles ordinary text and selections.
    if content.files().is_empty() && content.image().is_none() {
        return false;
    }
    if !can_attach(s) {
        return true;
    }
    let at = s.draft.focus;
    if !content.files().is_empty() {
        attach_paths(s, tx, at, content.files());
    } else if let Some(image) = content.image() {
        let png = image.png();
        if s.draft.pills().count() >= MAX_ATTACHMENTS || png.len() > LIMIT.saturating_sub(size(s)) {
            s.media.status = LIMIT_MESSAGE.into();
        } else {
            let name = format!(
                "图片-{}.png",
                chrono::Local::now().format("%Y%m%d-%H%M%S-%3f")
            );
            insert_and_focus(s, tx, at, name, png.to_vec(), false);
        }
    }
    true
}

fn attach_paths(s: &mut Desktop, tx: &mut Tx, at: usize, paths: &[PathBuf]) {
    if s.draft.pills().count() + paths.len() > MAX_ATTACHMENTS {
        s.media.status = LIMIT_MESSAGE.into();
        return;
    }
    let mut remaining = LIMIT.saturating_sub(size(s));
    let paths = paths.to_vec();
    run(s, tx, Purpose::Attach, move || {
        // Read the whole selection before changing the draft. Cap even a file
        // that grows between the metadata check and the end of the read.
        let mut files = Vec::with_capacity(paths.len());
        for path in paths {
            let name = path
                .file_name()
                .and_then(|n| n.to_str())
                .ok_or_else(|| anyhow!("文件名无效。"))?
                .to_owned();
            let unreadable = |_| anyhow!("无法读取附件，请检查文件权限。");
            let file = std::fs::File::open(&path).map_err(|e| {
                if path.is_dir() {
                    anyhow!("请选择普通文件，不能添加文件夹。")
                } else {
                    unreadable(e)
                }
            })?;
            let meta = file.metadata().map_err(unreadable)?;
            anyhow::ensure!(meta.is_file(), "请选择普通文件，不能添加文件夹。");
            anyhow::ensure!(meta.len() <= remaining as u64, LIMIT_MESSAGE);
            let mut data = Vec::with_capacity(meta.len() as usize);
            file.take(remaining as u64 + 1)
                .read_to_end(&mut data)
                .map_err(unreadable)?;
            anyhow::ensure!(data.len() <= remaining, LIMIT_MESSAGE);
            remaining -= data.len();
            files.push((name, data));
        }
        Ok(Response::Files(at, files))
    });
}

fn attach(s: &mut Desktop, tx: &mut Tx) {
    if !can_attach(s) {
        return;
    }
    let selected = s.selected.clone();
    let at = s.draft.focus;
    tx.open_file(
        rune::FileDialogOptions {
            title: "添加附件 · 普通文件合计最多 8 MiB".into(),
            add_to_recent: false,
            ..Default::default()
        },
        move |s: &mut Desktop, result, tx| {
            if selected != s.selected || !can_attach(s) {
                return;
            }
            let path = match result {
                Ok(Some(p)) => p,
                Ok(None) => return,
                Err(_) => {
                    s.media.status = "无法打开文件选择器。".into();
                    return;
                }
            };
            attach_paths(s, tx, at, &[path]);
        },
    );
}
fn toggle_recording(s: &mut Desktop, tx: &mut Tx) {
    if let Some(r) = s.media.recording.as_mut()
        && !r.stopping
    {
        r.input.toggle_pause();
        r.refresh(Instant::now());
        tx.wake_after(Duration::from_millis(FRAME_MS));
    }
}
fn record(s: &mut Desktop, tx: &mut Tx) {
    if let Some(c) = s.media.recording.as_mut() {
        c.finish();
        tx.wake_after(Duration::from_millis(FRAME_MS));
        return;
    }
    if s.working || s.media.busy() {
        return;
    }
    if s.draft.pills().count() >= MAX_ATTACHMENTS {
        s.media.status = "这条消息已放不下录音，请先发送或移除附件。".into();
        return;
    }
    s.media.playback = None;
    s.media.status.clear();
    match Capture::start(recording::MAX_MS) {
        Ok(input) => {
            s.media.recording = Some(Recorder::new(input, s.draft.focus));
            tx.wake_after(Duration::from_millis(FRAME_MS));
        }
        Err(e) => s.media.status = e.into(),
    }
}
pub(super) fn poll(s: &mut Desktop, tx: &mut Tx) -> bool {
    let mut dirty = false;
    if let Some(r) = &mut s.media.recording {
        match r.input.result.try_recv() {
            Err(TryRecvError::Empty) => {
                dirty = !r.stopping && r.refresh(Instant::now());
                let delay = if !r.stopping && r.meter.phase.can_resume() {
                    500
                } else {
                    FRAME_MS
                };
                tx.wake_after(Duration::from_millis(delay));
            }
            value => {
                dirty = true;
                let at = r.at;
                s.media.recording = None;
                match value.unwrap_or(Err("录音意外中断。")) {
                    Ok(data) => insert_and_focus(s, tx, at, "voice.wav".into(), data, true),
                    Err(e) => s.media.status = e.into(),
                }
            }
        }
    }
    if let Some(task) = &s.media.transfer {
        match task.result.try_recv() {
            Err(TryRecvError::Empty) => tx.wake_after(Duration::from_millis(80)),
            value => {
                s.media.transfer = None;
                dirty = true;
                match value.unwrap_or_else(|_| Err(anyhow!("附件任务意外中断。"))) {
                    Ok(Response::Audio(id, bytes)) => s.media.play(id, bytes.into(), tx),
                    Ok(Response::Files(mut at, files)) => {
                        // This draft stays read-only throughout the transfer.
                        for (name, data) in files {
                            if let Err(e) = insert(s, at, name, data, false) {
                                s.media.status = e.to_string();
                                break;
                            }
                            at = s.draft.focus;
                        }
                        tx.focus(format!("draft-{}", s.selected), true);
                    }
                    Ok(Response::Saved) => s.media.status = "附件已保存".into(),
                    Ok(Response::Retried) => s.media.status.clear(),
                    Err(e) => s.media.status = e.to_string(),
                }
            }
        }
    }
    if let Some(p) = &s.media.playback {
        match p.result.try_recv() {
            Err(TryRecvError::Empty) => tx.wake_after(Duration::from_millis(120)),
            value => {
                s.media.playback = None;
                dirty = true;
                if let Err(e) = value.unwrap_or(Err("播放中断。")) {
                    s.media.status = e.into();
                }
            }
        }
    }
    dirty
}

fn tool(
    key: &'static str,
    glyph: &'static Icon,
    name: &'static str,
    enabled: bool,
    color: &str,
    action: impl Fn(&mut Desktop, &mut Tx) + 'static,
) -> El {
    let base = row()
        .key(key)
        .role("button")
        .label(name)
        .help(name)
        .help_above()
        .size(CONTROL_SMALL, CONTROL_SMALL)
        .center()
        .radius(CONTROL_SMALL / 2.)
        .child(icon(glyph, CHAT_TOOL_ICON).color(c(if enabled { color } else { COLOR_SOFT_ICON })));
    if enabled {
        base.cursor(rune::Cursor::Pointer)
            .focusable(true)
            .hover(c(COLOR_HOVER))
            .on_press(action)
    } else {
        base.aria_disabled(true)
    }
}
pub(super) fn tools(s: &Desktop, send: El) -> El {
    let enabled = can_attach(s);
    let mut bar = row()
        .key("composer-tools")
        .w_full()
        .h(CONTROL_SMALL)
        .items_center()
        .gap(SPACE_XS)
        .child(
            tool("attach", &ADD, "添加附件", enabled, SUB, attach)
                .help("添加附件，也可在输入框按 Ctrl+V 粘贴"),
        );
    if let Some(r) = &s.media.recording {
        let phase = r.meter.phase;
        let resume = phase.can_resume() || phase == Phase::Resuming;
        let tone = if phase == Phase::Paused { SUB } else { DANGER };
        bar = bar.child(label(r.status(), TYPE_UI, WEIGHT_CONTROL, tone).key("voice-status"));
        if !r.stopping && !r.stalled && phase == Phase::Active && r.meter.ms != 0 {
            bar = bar.child(volume_strip(&r.meter));
        }
        bar = bar
            .child(space())
            .child(tool(
                "discard-voice",
                &CLOSE,
                "取消录音",
                true,
                SUB,
                |s, _| s.media.recording = None,
            ))
            .child(tool(
                if resume {
                    "resume-voice"
                } else {
                    "pause-voice"
                },
                if resume { &PLAY } else { &PAUSE },
                if resume {
                    "继续录音"
                } else {
                    "暂停录音"
                },
                !r.stopping && (phase == Phase::Active || phase.can_resume()),
                SUB,
                toggle_recording,
            ))
            .child(tool(
                "finish-voice",
                &STOP,
                "结束并插入",
                !r.stopping,
                DANGER,
                record,
            ));
    } else {
        let msg = if s.media.transfer.is_some() {
            "正在处理…"
        } else {
            s.media.status.as_str()
        };
        if !msg.is_empty() {
            bar = bar.child(
                label(
                    msg,
                    TYPE_NOTE,
                    WEIGHT_NOTE,
                    if s.media.status.is_empty() {
                        QUIET
                    } else {
                        SUB
                    },
                )
                .min_w(0.)
                .shrink()
                .max_lines(1)
                .help(msg.to_owned()),
            );
        }
        bar = bar
            .child(space())
            .child(tool("voice", &MIC, "语音输入", enabled, SUB, record));
    }
    bar.child(send.help_above())
}

pub(super) fn open_part(
    s: &mut Desktop,
    tx: &mut Tx,
    id: &str,
    name: &str,
    size: usize,
    voice: bool,
) {
    if s.media.busy() {
        return;
    }
    if voice && s.media.toggle(id) {
        return;
    }
    let Some(client) = s.ctl.media_client() else {
        s.media.status = "暂未连接到服务器。".into();
        return;
    };
    let session = s.selected.clone();
    let id = id.to_string();
    if voice {
        s.media.playback = None;
        run(s, tx, Purpose::History, move || {
            let bytes = client.media(&session, &id, size)?;
            Ok(Response::Audio(id, bytes))
        });
    } else {
        tx.save_file(
            rune::FileDialogOptions {
                title: "另存附件".into(),
                file_name: Some(name.into()),
                add_to_recent: false,
                ..Default::default()
            },
            move |s: &mut Desktop, result, tx| {
                if session != s.selected {
                    return;
                }
                let path = match result {
                    Ok(Some(p)) => p,
                    Ok(None) => return,
                    Err(_) => {
                        s.media.status = "无法选择保存位置。".into();
                        return;
                    }
                };
                run(s, tx, Purpose::History, move || {
                    let bytes = client.media(&session, &id, size)?;
                    let mut output = std::fs::File::create_new(path)
                        .map_err(|_| anyhow!("请选用新文件名，并确认目录可写。"))?;
                    output.write_all(&bytes)?;
                    Ok(Response::Saved)
                })
            },
        );
    }
}
// Rebuild one text run. Each label occupies its real UTF-8 range, so line
// breaks, selection and hit testing use the same layout as the draft.
fn sent_text(parts: &[Part]) -> (String, Vec<(std::ops::Range<usize>, &Part)>) {
    let mut text = String::new();
    let mut media = Vec::new();
    for p in parts {
        if p.kind == "text" {
            text.push_str(&p.text);
        } else {
            let start = text.len();
            text.push_str(&media_label(
                &p.name,
                (p.kind == "voice").then_some(p.millis),
            ));
            media.push((start..text.len(), p));
        }
    }
    (text, media)
}

fn mixed_text(s: &Desktop, i: usize, parts: &[Part]) -> El {
    let (text, media) = sent_text(parts);
    let mut line = message_text(text)
        .key(format!("sent-text-{i}"))
        .pills(media.iter().map(|(range, p)| {
            (
                range.clone(),
                media_style(&p.name, p.kind == "voice", s.media.playing(&p.id)),
            )
        }));
    for (range, p) in media {
        let action = if p.kind == "voice" {
            if s.media.playing(&p.id) {
                "暂停"
            } else {
                "播放原音"
            }
        } else {
            "另存附件"
        };
        let help = if p.kind == "voice" {
            format!("{action} · {}", time_label(p.millis))
        } else {
            format!("{action} · {} · {} KB", p.name, p.size.div_ceil(1024))
        };
        line = line.link(
            rune::Link::new(range, format!("media-{}", p.id))
                .role("button")
                .label(help.clone())
                .help(help)
                .hover(rune::LinkPaint::new().bg(c(COLOR_OUTLINE)))
                .focused(rune::LinkPaint::new().ring(c(ACTION), 1.)),
        );
    }
    line.on_link(move |s: &mut Desktop, key, tx| {
        let Some(id) = key.strip_prefix("media-") else {
            return;
        };
        if let Some(p) = s
            .turns
            .get(i)
            .and_then(|t| t.parts.iter().find(|p| p.id == id))
        {
            let name = p.name.clone();
            let size = p.size;
            let voice = p.kind == "voice";
            open_part(s, tx, id, &name, size, voice);
        }
    })
}

pub(super) fn incoming(s: &Desktop, i: usize, t: &Turn) -> El {
    let key = format!("ask-{i}");
    if t.parts.is_empty() && t.state != "cancelled" {
        return incoming_message(key, &t.question, &t.at);
    }
    let bubble = user_bubble(if t.parts.is_empty() {
        message_text(&t.question)
    } else {
        mixed_text(s, i, &t.parts)
    });
    if t.state == "cancelled" {
        let stamp =
            t.at.label()
                .map_or_else(|| "已取消".into(), |at| format!("{at} · 已取消"));
        return stamped_message(key, bubble, Some(&stamp), true);
    }
    if t.phase != "retry" {
        return dated_message(key, bubble, &t.at, true);
    }
    let body = col().w_full().gap(SPACE_XS).child(bubble);
    let mut status = row()
        .w_full()
        .items_center()
        .gap(SPACE_SM)
        .child(space())
        .child(
            label("语音未处理完成", TYPE_NOTE, WEIGHT_CONTROL, ACTION)
                .wrap()
                .shrink(),
        );
    if !s.archived() && !s.turns[i..].iter().any(|turn| turn.context_after) {
        let turn = t.id.clone();
        let request = t.request.clone();
        status = status.child(button(
            "speech-retry",
            "重试语音转录",
            false,
            move |s, tx| {
                if let (Some(client), Some(binding)) = (s.ctl.media_client(), s.binding.clone()) {
                    let session = s.selected.clone();
                    let turn = turn.clone();
                    let request = request.clone();
                    let ctl = s.ctl.clone();
                    run(s, tx, Purpose::History, move || {
                        client.retry_speech(&session, &binding, &turn)?;
                        if let Some(key) = request {
                            ctl.replies.track(&session, &key, Some(turn));
                        }
                        Ok(Response::Retried)
                    });
                } else {
                    s.media.status = "请先连接到服务器。".into();
                }
            },
        ));
    }
    dated_message(key, body.child(status), &t.at, true)
}
