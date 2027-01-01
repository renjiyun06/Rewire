use crate::config::{ENDPOINT, VERSION};
use crate::execution::{Executor, Model, Profile, Settings};
use anyhow::{Context, Result, bail, ensure};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};
use std::sync::{
    Arc,
    atomic::{AtomicBool, Ordering},
};
use std::time::Duration;

#[cfg(any(feature = "desktop", test))]
pub mod history;
mod outline;
pub mod projects;
pub use outline::{Change, Edge, Folder, FolderTarget, LayoutRequest, Outline};

pub(crate) const REQUEST_TIMEOUT: Duration = Duration::from_secs(8);

// A negative application reply (especially Revoked), invalid JSON, or an
// HTTP rejection must never be mistaken for a missed heartbeat.
pub(crate) fn transport_lost(error: &anyhow::Error) -> bool {
    use std::io::ErrorKind::*;
    match error.downcast_ref::<ureq::Error>() {
        Some(ureq::Error::Timeout(_) | ureq::Error::ConnectionFailed) => true,
        Some(ureq::Error::Io(e)) => matches!(
            e.kind(),
            TimedOut
                | ConnectionRefused
                | ConnectionReset
                | ConnectionAborted
                | HostUnreachable
                | NetworkUnreachable
                | NetworkDown
                | NotConnected
                | BrokenPipe
                | UnexpectedEof
                | Interrupted
                | WouldBlock
        ),
        _ => false,
    }
}

#[derive(Clone)]
pub struct Wire {
    pub name: String,
    pub instance: String,
    base: String,
    http: ureq::Agent,
    multi: Arc<AtomicBool>,
    open_code: Arc<AtomicBool>,
    journal: Arc<AtomicBool>,
}
#[derive(Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Call {
    pub id: String,
    pub agent: String,
    pub protocol: String,
    pub thread: Option<String>,
}
const PROTOCOL: &str = "object-v1";

impl Call {
    /// The only per-invocation input exposed to any harness.
    pub fn notification(&self) -> String {
        format!("Rewire call: {}", self.id)
    }
}
#[derive(Deserialize, Debug, Clone)]
pub struct Lease {
    #[serde(default)]
    pub journal: Option<String>,
    #[serde(default)]
    pub resume: bool,
    // Optional routing metadata, never part of the Codex notification or a receipt.
    #[serde(default, rename = "sessionId")]
    pub session_id: Option<String>,
    pub call: Call,
    pub lease: String,
    pub execution: Settings,
}
#[derive(Deserialize, Clone, Debug)]
pub struct Turn {
    #[cfg(feature = "desktop")]
    #[serde(default)]
    pub request: Option<String>,
    #[cfg(feature = "desktop")]
    #[serde(default)]
    pub at: crate::message_time::MessageTime,
    #[cfg(feature = "desktop")]
    #[serde(default, rename = "answeredAt")]
    pub answered_at: crate::message_time::MessageTime,
    #[serde(default)]
    pub id: String,
    #[serde(default, rename = "contextAfter")]
    pub context_after: bool,
    #[serde(default)]
    pub parts: Vec<Part>,
    #[serde(default)]
    pub phase: String,
    pub question: String,
    pub answer: String,
    #[cfg(feature = "desktop")]
    #[serde(default, rename = "replyFiles")]
    pub reply_files: Vec<ReplyFile>,
    pub state: String,
}
#[cfg(feature = "desktop")]
#[derive(Deserialize, Clone, Debug, PartialEq, Eq)]
pub struct ReplyFile {
    pub id: String,
    pub name: String,
    pub size: usize,
    pub mime: String,
    #[serde(default, rename = "previewSize")]
    pub preview_size: usize,
}
#[derive(Deserialize, Clone, Debug, PartialEq)]
pub struct Session {
    #[serde(default, rename = "archivedAt")]
    pub archived_at: Option<u64>,
    #[serde(default, rename = "archiveBinding")]
    pub archive_binding: String,
    #[serde(default, rename = "pinOrder")]
    pub pin_order: u64,
    #[serde(default, rename = "pinBinding")]
    pub pin_binding: String,
    // A creation key is stable even after editing the display name.
    #[serde(default)]
    pub key: Option<String>,
    #[serde(default)]
    pub icon: String,
    #[serde(default, rename = "appearanceVersion")]
    pub appearance_version: Option<u64>,
    #[serde(default)]
    pub paused: bool,
    #[serde(default)]
    pub busy: bool,
    #[serde(default)]
    pub waiting: usize,
    pub id: String,
    pub name: String,
    pub main: bool,
    pub pending: bool,
}
#[derive(Deserialize, Clone, Debug, PartialEq)]
pub struct Group {
    pub agent: String,
    #[serde(default)]
    pub projects: Vec<projects::Project>,
    #[serde(default, rename = "projectBinding")]
    pub project_binding: Option<String>,
    #[serde(default, rename = "projectRead")]
    pub project_read: bool,
    #[serde(default, rename = "projectDownload")]
    pub project_download: bool,
    #[serde(default)]
    pub outline: Option<Outline>,
    #[serde(default, rename = "agentVersion")]
    pub agent_version: Option<String>,
    pub local: bool,
    pub ready: bool,
    #[serde(default, rename = "createBinding")]
    pub create_binding: Option<String>,
    pub sessions: Vec<Session>,
    #[serde(default, rename = "archivedSessions")]
    pub archived_sessions: Vec<Session>,
}

// A row menu stays bound to the version seen when it was opened, even if
// another session is selected or another client moves this one in the meantime.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ArchiveRequest {
    pub id: String,
    pub binding: String,
    pub archive: bool,
}

#[derive(Clone, Debug, PartialEq, Eq)]
pub struct PinRequest {
    pub id: String,
    pub binding: String,
    pub pin: bool,
}

impl Session {
    pub fn pin_request(&self) -> Option<PinRequest> {
        if self.archived_at.is_some() || self.pin_binding.is_empty() || self.id.is_empty() {
            return None;
        }
        Some(PinRequest {
            id: self.id.clone(),
            binding: self.pin_binding.clone(),
            pin: self.pin_order == 0,
        })
    }

    pub fn archive_request(&self) -> Option<ArchiveRequest> {
        (!self.main && !self.archive_binding.is_empty() && !self.id.is_empty()).then(|| {
            ArchiveRequest {
                id: self.id.clone(),
                binding: self.archive_binding.clone(),
                archive: self.archived_at.is_none(),
            }
        })
    }
}

impl PinRequest {
    pub fn check(&self, groups: &[Group]) -> Result<()> {
        let (_, row) = locate(groups, &self.id).context("找不到这个会话，请重新选择")?;
        ensure!(
            row.pin_request().as_ref() == Some(self),
            "置顶状态已变化，请重新选择"
        );
        Ok(())
    }
}

impl ArchiveRequest {
    pub fn check(&self, groups: &[Group]) -> Result<()> {
        let (_, row) = locate(groups, &self.id).context("找不到这个会话，请重新选择")?;
        ensure!(
            row.archive_request().as_ref() == Some(self),
            "会话已变化，请重新选择"
        );
        ensure!(
            !row.busy && !row.pending && row.waiting == 0,
            "请等任务结束后再归档"
        );
        Ok(())
    }
}
// Keep the selected registration through the dialog, including directory refreshes.
// The original local request is independent of whether its executor is ready.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct CreateTarget {
    pub owner: String,
    pub remote_binding: Option<String>,
    pub folder: Option<FolderTarget>,
}
impl Group {
    pub fn directory(&self) -> impl Iterator<Item = &Session> {
        self.sessions.iter().chain(&self.archived_sessions)
    }

    pub fn create_target(&self) -> Option<CreateTarget> {
        let main = self.sessions.iter().find(|s| s.main && !s.id.is_empty())?;
        let remote_binding = if self.local {
            None
        } else {
            Some(
                self.create_binding
                    .as_ref()
                    .filter(|b| self.ready && !b.is_empty())?
                    .clone(),
            )
        };
        Some(CreateTarget {
            owner: main.id.clone(),
            remote_binding,
            folder: None,
        })
    }
}
pub fn locate<'a>(groups: &'a [Group], id: &str) -> Option<(&'a Group, &'a Session)> {
    groups
        .iter()
        .find_map(|g| g.directory().find(|s| s.id == id).map(|s| (g, s)))
}
#[derive(Deserialize, Clone, Debug, PartialEq)]
pub struct CallInfo {
    pub id: String,
    #[serde(default, rename = "canCancel")]
    pub can_cancel: bool,
    pub source: String,
    pub state: String,
    pub summary: String,
    pub selector: String,
    pub at: u64,
    #[serde(rename = "async")]
    pub asynchronous: bool,
}
#[derive(Deserialize, Clone, Debug, PartialEq)]
#[serde(rename_all = "camelCase")]
pub struct SessionControl {
    pub online: bool,
    pub paused: bool,
    pub busy: bool,
    pub supported: bool,
    pub version: String,
    pub current_call: Option<CallInfo>,
    pub waiting_calls: Vec<CallInfo>,
}

impl SessionControl {
    pub fn cancellable(&self) -> Option<&CallInfo> {
        self.current_call.as_ref().filter(|call| {
            self.online
                && self.busy
                && self.supported
                && call.can_cancel
                && !call.id.is_empty()
                && matches!(
                    call.state.as_str(),
                    "connecting" | "running" | "pausing" | "suspended"
                )
        })
    }
}

// Only counts from a single event, never cumulative billing totals.
#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub struct Usage {
    pub used: u64,
    pub window: u64,
}
impl Usage {
    pub fn new(used: u64, window: u64) -> Option<Self> {
        (window > 0 && used <= u32::MAX as u64 && window <= u32::MAX as u64)
            .then_some(Self { used, window })
    }
    pub fn packet(sample: Option<Self>) -> Value {
        sample.map_or_else(|| json!({}), |u| json!({"contextUsage":u}))
    }
}

#[derive(Deserialize, Clone, Debug)]
pub struct View {
    #[serde(default, rename = "activityStream")]
    pub activity_stream: Option<String>,
    #[serde(default, rename = "contextUsage")]
    pub usage: Option<Usage>,
    #[serde(default, rename = "localThreadId")]
    pub local_thread_id: Option<String>,
    pub control: Option<SessionControl>,
    pub id: String,
    pub binding: String,
    pub revision: String,
    pub turns: Option<Vec<Turn>>,
    pub pending: bool,
    pub stored: bool,
    #[serde(default, rename = "canStartContext")]
    pub can_start_context: bool,
    pub execution: Option<Profile>,
}
#[derive(Deserialize, Clone, Debug)]
pub struct Page {
    pub groups: Vec<Group>,
    pub view: Option<View>,
}
pub enum Target<'a> {
    LocalMain,
    // Legacy key-only open remains available to older consumers.
    #[allow(dead_code)]
    CreateLocal(&'a str),
    NewSession {
        target: &'a CreateTarget,
        name: &'a str,
        icon: &'a str,
    },
    Session(&'a str),
}
#[derive(Deserialize, Default, Debug, Clone)]
#[serde(default)]
pub struct Part {
    pub kind: String,
    pub text: String,
    pub name: String,
    pub size: usize,
    pub id: String,
    pub millis: u64,
}

#[cfg(feature = "desktop")]
#[derive(Clone, PartialEq)]
pub struct MediaBytes(pub std::sync::Arc<[u8]>);
#[cfg(feature = "desktop")]
impl std::fmt::Debug for MediaBytes {
    fn fmt(&self, fmt: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(fmt, "{} bytes", self.0.len())
    }
}
#[cfg(feature = "desktop")]
impl Serialize for MediaBytes {
    fn serialize<S: serde::Serializer>(&self, s: S) -> std::result::Result<S::Ok, S::Error> {
        s.serialize_str(&rune_base64::STANDARD.encode(&self.0))
    }
}

#[cfg(feature = "desktop")]
#[derive(Serialize, Debug, Clone, PartialEq)]
#[serde(tag = "kind", rename_all = "lowercase")]
pub enum Outgoing {
    Text { text: String },
    File { name: String, data: MediaBytes },
    Voice { name: String, data: MediaBytes },
}
#[derive(Serialize, Debug, Clone)]
pub struct Message {
    #[cfg(feature = "desktop")]
    #[serde(skip_serializing_if = "Vec::is_empty")]
    pub parts: Vec<Outgoing>,
    pub request: String,
    pub text: String,
    pub binding: String,
}
#[derive(Debug)]
pub struct Revoked;
impl std::fmt::Display for Revoked {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        write!(f, "调用已撤销或过期")
    }
}
impl std::error::Error for Revoked {}

// Only the final browse commits a turn. Percentages reflect server-acknowledged
// bytes, never the number of bytes merely buffered by the sender's OS.
#[cfg(feature = "desktop")]
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Delivery {
    Sending,
    Uploading(Option<u8>),
    Confirming,
}
#[cfg(feature = "desktop")]
pub const VOICE_BYTES: usize = 500_000_000;
#[cfg(feature = "desktop")]
const INLINE_BYTES: usize = 8 * 1024 * 1024;
#[cfg(feature = "desktop")]
const BLOCK_BYTES: usize = 768 * 1024;
#[cfg(feature = "desktop")]
fn packet(
    id: &str,
    msg: &Message,
    mut upload: impl FnMut(Value) -> Result<Value>,
    mut progress: impl FnMut(Delivery),
) -> Result<Value> {
    let mut total = 0usize;
    for part in &msg.parts {
        match part {
            Outgoing::Voice { data, .. } | Outgoing::File { data, .. } => total += data.0.len(),
            _ => (),
        }
    }
    // The old 8 MiB cutoff left recordings of up to 4m22s in one HTTP
    // request. Keep tiny messages inline, stage voice above one block.
    if total <= BLOCK_BYTES
        || !msg
            .parts
            .iter()
            .any(|p| matches!(p, Outgoing::Voice { .. }))
    {
        return Ok(json!(msg));
    }
    let mut acknowledged = 0usize;
    let mut previous = None;
    let mut parts = Vec::new();
    for (index, part) in msg.parts.iter().enumerate() {
        if let Outgoing::Voice { name, data } = part {
            let size = data.0.len();
            ensure!((1644..=VOICE_BYTES).contains(&size), "录音文件大小无效");
            for (block, bytes) in data.0.chunks(BLOCK_BYTES).enumerate() {
                let offset = block * BLOCK_BYTES;
                let ack = upload(
                    json!({"id":id, "request":msg.request, "binding":msg.binding,
                    "position":index+1, "size":size,"offset":offset,"data":rune_base64::STANDARD.encode(bytes)}),
                )?;
                ensure!(
                    ack["next"] == offset + bytes.len(),
                    "录音上传不完整，草稿已保留"
                );
                acknowledged += bytes.len();
                let stage = if acknowledged == total {
                    Delivery::Confirming
                } else {
                    Delivery::Uploading(Some((acknowledged as u64 * 100 / total as u64) as u8))
                };
                if previous != Some(stage) {
                    progress(stage);
                    previous = Some(stage);
                }
            }
            parts.push(json!({"kind":"voice", "name":name, "upload":true, "size":size}));
        } else {
            parts.push(serde_json::to_value(part)?);
        }
    }
    Ok(json!({"request":msg.request,"binding":msg.binding,"text":msg.text,"parts":parts}))
}
#[cfg(feature = "desktop")]
fn fetch_media(
    size: usize,
    mut get: impl FnMut(Option<usize>) -> Result<Value>,
) -> Result<Vec<u8>> {
    ensure!(size <= VOICE_BYTES, "附件超出大小限制");
    let split = size > INLINE_BYTES;
    let mut bytes = Vec::new();
    bytes
        .try_reserve_exact(size)
        .context("内存不足，无法接收附件")?;
    loop {
        let offset = bytes.len();
        let r = get(split.then_some(offset))?;
        let piece = rune_base64::STANDARD
            .decode(r["data"].as_str().context("附件不可用")?)
            .map_err(|_| anyhow::anyhow!("附件格式异常"))?;
        if split {
            ensure!(
                r["size"] == size
                    && r["offset"] == offset
                    && piece.len() == (size - offset).min(BLOCK_BYTES),
                "录音分段不完整，请重试"
            );
        } else {
            ensure!(piece.len() == size, "未能接收完整附件");
            return Ok(piece);
        }
        bytes.extend_from_slice(&piece);
        if bytes.len() == size {
            return Ok(bytes);
        }
    }
}
#[cfg(all(test, feature = "desktop"))]
mod long_voice_tests {
    use super::*;
    #[test]
    fn stages_in_place_then_fetches_exact_bytes_in_order() {
        let audio: Vec<u8> = (0..9_600_044usize).map(|i| (i % 251) as u8).collect();
        let msg = Message {
            request: "test-request-long".into(),
            binding: "binding/a".into(),
            text: "前".into(),
            parts: vec![
                Outgoing::Text { text: "前".into() },
                Outgoing::Voice {
                    name: "voice.wav".into(),
                    data: MediaBytes(audio.clone().into()),
                },
                Outgoing::File {
                    name: "note.txt".into(),
                    data: MediaBytes(vec![1, 2].into()),
                },
            ],
        };
        let mut joined = Vec::new();
        let value = packet(
            "a",
            &msg,
            |b| {
                assert_eq!(b["offset"], joined.len());
                assert_eq!(b["position"], 2);
                assert_eq!(b["request"], msg.request);
                assert_eq!(b["binding"], msg.binding);
                assert_eq!(b["size"], audio.len());
                let piece = rune_base64::STANDARD
                    .decode(b["data"].as_str().unwrap())
                    .unwrap();
                assert!(piece.len() <= BLOCK_BYTES);
                joined.extend_from_slice(&piece);
                Ok(json!({"next":joined.len()}))
            },
            |_| {},
        )
        .unwrap();
        assert_eq!(joined, audio);
        assert_eq!(value["parts"][1]["upload"], true);
        assert!(value["parts"][1].get("data").is_none());
        assert_eq!(value["parts"][2]["data"], "AQI=");
        let received=fetch_media(joined.len(),|offset|{
            let pos=offset.unwrap();
            Ok(json!({"offset":pos,"size":joined.len(),"data":rune_base64::STANDARD.encode(&joined[pos..(pos+BLOCK_BYTES).min(joined.len())])}))
        }).unwrap();
        assert_eq!(received, audio);
        assert!(
            packet(
                "a",
                &msg,
                |_| Ok(json!({"next":1})),
                |_| panic!("invalid ack")
            )
            .is_err()
        );
        assert!(
            fetch_media(audio.len(), |_| Ok(
                json!({"size":audio.len(),"offset":0,"data":""})
            ))
            .is_err()
        );
        assert!(fetch_media(VOICE_BYTES + 1, |_| unreachable!()).is_err());
        assert_eq!(
            fetch_media(2, |o| {
                assert_eq!(o, None);
                Ok(json!({"data":"AQI="}))
            })
            .unwrap(),
            vec![1, 2]
        );
    }
}
impl Wire {
    pub fn new(name: &str) -> Self {
        Self::at(name, ENDPOINT)
    }
    pub fn mcp_url(&self) -> String {
        format!("{}/mcp", self.base)
    }
    pub fn at(name: &str, endpoint: &str) -> Self {
        let http = ureq::Agent::config_builder()
            .proxy(None)
            .max_redirects(0)
            .timeout_connect(Some(Duration::from_secs(3)))
            .timeout_global(Some(REQUEST_TIMEOUT))
            .build()
            .new_agent();
        Self {
            name: name.to_owned(),
            instance: uuid::Uuid::new_v4().simple().to_string(),
            base: format!("http://{endpoint}"),
            http,
            multi: Arc::new(AtomicBool::new(false)),
            open_code: Arc::new(AtomicBool::new(false)),
            journal: Arc::new(AtomicBool::new(false)),
        }
    }
    fn post(&self, path: &str, data: Value, timeout: Duration) -> Result<Value> {
        let block = path == "/agent" && data["op"] == "voice-block";
        let submit = path == "/agent" && data["op"] == "browse" && data["message"].is_object();
        let mut req = self
            .http
            .post(format!("{}{path}", self.base))
            .header("Content-Type", "application/json");
        // A heartbeat near its deadline may have less than eight seconds left.
        // A block is at most 768 KiB raw. Ordinary files still travel inline.
        if block || (submit && data["message"]["parts"].is_array()) {
            let seconds = if block { 60 } else { 120 };
            req = req
                .config()
                .timeout_global(Some(Duration::from_secs(seconds)))
                .build();
        } else if timeout < REQUEST_TIMEOUT {
            req = req.config().timeout_global(Some(timeout)).build();
        }
        let mut response = req
            .send(serde_json::to_vec(&data)?.as_slice())
            .map_err(|e| {
                let reason = match &e {
                    ureq::Error::StatusCode(code) => format!("服务器返回 HTTP {code}"),
                    ureq::Error::Timeout(_) if block => "语音上传超时".to_owned(),
                    ureq::Error::Timeout(_) if submit => "发送确认超时".to_owned(),
                    ureq::Error::Timeout(_) => "连接超时".to_owned(),
                    _ if block => "语音上传中断".to_owned(),
                    _ if submit => "未收到发送确认".to_owned(),
                    _ => "连接暂时不可用".to_owned(),
                };
                anyhow::Error::new(e).context(reason)
            })?;
        ensure!(
            response.status().as_u16() == 200,
            "服务器返回 HTTP {}",
            response.status().as_u16()
        );
        let bytes = response
            .body_mut()
            .with_config()
            .limit(16 * 1024 * 1024)
            .read_to_vec()
            .context("未能接收完整内容")?;
        serde_json::from_slice(&bytes).context("无法读取响应")
    }
    #[cfg(feature = "desktop")]
    pub fn media(&self, session: &str, asset: &str, size: usize) -> Result<Vec<u8>> {
        fetch_media(size, |offset| {
            let mut data = json!({"id":session,"asset":asset});
            if let Some(pos) = offset {
                data["offset"] = json!(pos);
            }
            self.op("media", data)
        })
    }
    #[cfg(feature = "desktop")]
    pub fn retry_speech(&self, session: &str, binding: &str, turn: &str) -> Result<()> {
        self.op(
            "retry-speech",
            json!({"id": session, "turn":turn,"binding":binding}),
        )?;
        Ok(())
    }
    pub fn check_evaluator(&self) -> Result<()> {
        let reply = self.post(
            "/mcp",
            json!({"jsonrpc":"2.0","id":1,"method":"tools/call",
            "params":{"name":"rewire_eval","arguments":{"code":"1 + 1"}}}),
            REQUEST_TIMEOUT,
        )?;
        ensure!(
            reply["result"]["isError"] == false && reply["result"]["content"][0]["text"] == "2",
            "连接校验失败，已停止接单"
        );
        Ok(())
    }
    pub(crate) fn op(&self, op: &str, data: Value) -> Result<Value> {
        self.op_with_timeout(op, data, REQUEST_TIMEOUT)
    }
    fn op_with_timeout(&self, op: &str, mut data: Value, timeout: Duration) -> Result<Value> {
        data["op"] = json!(op);
        data["agent"] = json!(self.name);
        data["instance"] = json!(self.instance);
        let r = self.post("/agent", data, timeout)?;
        if r["ok"] != true {
            if matches!(op, "beat" | "started" | "done" | "fail" | "paused" | "held") {
                return Err(Revoked.into());
            }
            bail!(
                "{}",
                match r["reason"].as_str().unwrap_or_default() {
                    "already-connected" => "该设备、网络地址或代理实例已有连接",
                    "not-ready" => "执行器尚未就绪",
                    "register" => "本机连接已变更，正在重新连接",
                    "reconnected" => "目标连接或上下文已变化，请重新核对会话",
                    "stale-context" if op == "retry-speech" => "消息已变化，请核对最新状态",
                    "stale-context" => "会话已变化，请核对最新消息后再开启",
                    "no-context" => "当前会话已经是新上下文",
                    "storage" if op == "new-context" => "无法保存上下文分隔，请检查服务端存储",
                    "host-offline" => "主机离线",
                    "project-legacy" => "请将目标代理升级至 v0.30.0 或更高版本",
                    "preview-legacy" => "请将项目所在主机的代理升级至 v0.36.0 或更高版本",
                    "file-size" => "文件太大。文本限 256 KiB，图片限 8 MiB",
                    "file-unsupported" => "仅支持 UTF-8 文本、PNG、JPEG 和 WebP 图片",
                    "project-denied" => "目录不在允许范围内，或代理没有读取权限",
                    "project-missing" => "目录不存在，或已移到其他位置",
                    "project-exists" => "这台主机已有同名项目，请换个名称",
                    "project-timeout" => "目录请求超时，请重试",
                    "project-full" => "这台主机的项目数已达上限",
                    "busy" if op.starts_with("project-") => "主机繁忙，请稍后重试",
                    "stale-host" => "主机未及时响应，正在重试",
                    "host-legacy" => "这台主机的代理暂不支持状态查看，需 0.23.0 或更高版本",
                    "invalid-op" if op == "host-watch" => "服务端尚未启用主机状态",
                    "invalid-op" if op == "voice-block" =>
                        "发送长录音需要 Rewire 服务端 v0.20.0 或更高版本",
                    "invalid-op" if op == "new-context" =>
                        "请升级 Rewire 服务端至 v0.9.7 或更高版本",
                    "busy" => "会话还有调用未结束",
                    "archived" => "会话已归档，移回列表后可以继续",
                    "main-session" if matches!(op, "pin" | "unpin") => "服务端尚未启用主会话置顶",
                    "main-session" => "主会话不能归档",
                    "stale-pin" => "置顶状态已变化，请重新选择",
                    "stale-group" => "分组或顺序已变化，请重新选择",
                    "stale-project" => "项目图标已在别处更新，请重新打开",
                    "invalid-group-name" => "分组名请使用 1–64 个字符的单行文字",
                    "group-cycle" => "无法移入自身或子分组",
                    "group-exists" => "同一层已有同名分组，请换个名称",
                    "invalid-op" if matches!(op, "pin" | "unpin") => "服务端尚未启用会话置顶",
                    "stale-archive" => "会话已变化，请重新选择",
                    "invalid-op" if matches!(op, "archive" | "unarchive") =>
                        "服务端尚未启用桌面归档",
                    "queue-full" => "等待的调用过多，请稍后发送",
                    "stale-control" => "会话暂停状态已变化，请刷新后重试",
                    "stale-call" => "本次调用已结束或已切换，请核对最新状态",
                    "invalid-op" if op == "cancel-call" => "服务端尚未启用取消本次调用",
                    "invalid-name" => "会话名限 1–64 个字母、数字、下划线或短横线",
                    "session-exists" => "目标主机已存在同名会话，请核对后打开或换个名称。",
                    "invalid-op" if op == "create-session" =>
                        "新建会话需要 0.15.0 或更高版本的服务端。",
                    "invalid-op" | "upgrade-required" =>
                        "请将 Rewire 服务端和目标代理升级到 v0.9.0 或更高版本",
                    "invalid-appearance" => "请使用 1–64 个字符的单行名称和有效的预设或上传图标",
                    "stale-appearance" => "名称或图标已被修改，请重新打开核对",
                    "stale-profile" => "会话设置已变化，请重新打开后核对",
                    "invalid-profile" => "目标代理不支持所选执行器或模型设置",
                    "storage" => "会话设置保存失败，请检查服务端存储",
                    "invalid-session" | "missing" => "目标会话已离线，草稿已保留",
                    "invalid-attachment" => "录音或附件无效，普通文件合计最多 8 MiB",
                    "invalid-message" => "消息无效或超过 8000 字",
                    _ => "未能完成请求",
                }
            );
        }
        Ok(r)
    }
    pub fn has_journal(&self) -> bool {
        self.journal.load(Ordering::Acquire)
    }
    pub(crate) fn journal_origin(&self) -> &str {
        &self.base
    }
    pub fn multi_executor(&self) -> bool {
        self.multi.load(Ordering::Acquire)
    }
    pub(crate) fn open_code(&self) -> bool {
        self.open_code.load(Ordering::Acquire)
    }
    pub fn register(&self, machine: &str, models: Option<&[Model]>) -> Result<()> {
        // Keep the original catalogue and lease envelope usable by v1 peers.
        let mut codex = Vec::new();
        let mut pi = Vec::new();
        let mut open_code = Vec::new();
        for model in models.unwrap_or_default() {
            match model.executor {
                Executor::Codex => codex.push(model),
                Executor::Pi => pi.push(model),
                Executor::OpenCode => open_code.push(model),
            }
        }
        ensure!(
            open_code.is_empty() || self.open_code(),
            "服务端尚未启用 OpenCode"
        );
        ensure!(pi.is_empty() || self.multi_executor(), "服务端尚未启用 Pi");

        let response = self.op(
            "hello",
            json!({"version":VERSION,"machine":machine,"ready":models.is_some(),"protocol":PROTOCOL,
                "executionVersion":1,"executorVersion":1,"sessionControl":1,
                "sessionPin":u8::from(cfg!(feature = "desktop")),
                "sessionGroups":u8::from(cfg!(feature = "desktop")),"activityVersion":1,"journalVersion":1,"hostVersion":1,
                "replyFilesVersion":1,"publicationRoot":crate::publication::base(),
                "projectVersion":1,"projectReadVersion":1,"projectDownloadVersion":1,
                "projectGroups":u8::from(cfg!(feature = "desktop")),
                "models":codex,"piModels":pi,"openCodeVersion":1,"openCodeModels":open_code}),
        )?;
        if response["protocol"] != PROTOCOL || response["executionVersion"] != 1 {
            self.leave();
            bail!("请将 Rewire 服务端升级到 v0.9.0 或更高版本");
        }
        self.journal
            .store(response["journalVersion"] == 1, Ordering::Release);
        let multi = response["executorVersion"] == 1;
        self.multi.store(multi, Ordering::Release);
        self.open_code
            .store(multi && response["openCodeVersion"] == 1, Ordering::Release);
        ensure!(
            open_code.is_empty() || self.open_code(),
            "服务端 OpenCode 协议已变化"
        );
        ensure!(pi.is_empty() || multi, "服务端执行器协议已变化");
        Ok(())
    }
    pub fn leave(&self) {
        let _ = self.op("leave", json!({}));
    }
    pub fn take(&self) -> Result<Option<Lease>> {
        self.take_with_host(|| {}, |_| {})
    }
    pub(crate) fn take_with_host(
        &self,
        report: impl FnOnce(),
        project: impl FnOnce(Value),
    ) -> Result<Option<Lease>> {
        let r = self.op("take", json!({}))?;
        if let Some(request) = r.get("projectRequest") {
            project(request.clone());
        }
        if r["hostSample"] == true {
            report();
        }
        if r["call"].is_null() {
            return Ok(None);
        }
        let l: Lease = serde_json::from_value(r).context("无法读取调用")?;
        ensure!(
            l.call.agent == self.name
                && l.call.protocol == PROTOCOL
                && uuid::Uuid::parse_str(&l.call.id).is_ok_and(|id| id.to_string() == l.call.id)
                && !l.lease.is_empty()
                && (!l.resume || l.call.thread.as_deref().is_some_and(|id| !id.is_empty())),
            "调用不属于当前节点或格式无效"
        );
        Ok(Some(l))
    }
    /// Close transport only. The object was already delivered by rewire_eval.
    pub fn finish(&self, l: &Lease, usage: Option<Usage>) -> Result<()> {
        self.report(l, "done", Usage::packet(usage))
    }
    pub fn checkpoint(&self, l: &Lease, op: &str, data: Value) -> Result<bool> {
        Ok(self.lease_op(l, op, data, REQUEST_TIMEOUT)?["pause"] == true)
    }
    pub(crate) fn lease_op(
        &self,
        l: &Lease,
        op: &str,
        mut data: Value,
        timeout: Duration,
    ) -> Result<Value> {
        data["id"] = json!(l.call.id);
        data["lease"] = json!(l.lease);
        self.op_with_timeout(op, data, timeout)
    }
    pub fn report(&self, l: &Lease, op: &str, data: Value) -> Result<()> {
        self.checkpoint(l, op, data).map(|_| ())
    }
    pub fn set_pinned(&self, request: &PinRequest) -> Result<()> {
        let receipt = self.op(
            if request.pin { "pin" } else { "unpin" },
            json!({"id": request.id, "binding": request.binding}),
        )?;
        ensure!(
            receipt["id"] == request.id
                && receipt["pinBinding"]
                    .as_str()
                    .is_some_and(|v| !v.is_empty() && v != request.binding)
                && receipt["pinOrder"]
                    .as_u64()
                    .is_some_and(|order| (order > 0) == request.pin),
            "置顶状态未确认，请核对列表"
        );
        Ok(())
    }

    pub fn set_archived(&self, request: &ArchiveRequest) -> Result<()> {
        let receipt = self.op(
            if request.archive {
                "archive"
            } else {
                "unarchive"
            },
            json!({"id": request.id, "binding": request.binding}),
        )?;
        ensure!(
            receipt["id"] == request.id
                && receipt["archiveBinding"]
                    .as_str()
                    .is_some_and(|v| !v.is_empty() && v != request.binding)
                && if request.archive {
                    receipt["archivedAt"].is_u64()
                } else {
                    receipt.get("archivedAt").is_some_and(Value::is_null)
                },
            "归档状态未确认，请核对列表"
        );
        Ok(())
    }

    pub fn set_paused(&self, id: &str, binding: &str, version: &str, pause: bool) -> Result<Page> {
        ensure!(
            !id.is_empty() && !binding.is_empty() && !version.is_empty(),
            "请重新选择会话"
        );
        let page: Page = serde_json::from_value(self.op(
            if pause { "pause" } else { "resume" },
            json!({"id":id, "binding":binding, "controlVersion":version}),
        )?)?;
        let view = page.view.as_ref().context("未找到会话")?;
        ensure!(
            view.id == id
                && view.binding == binding
                && view.turns.is_some()
                && locate(&page.groups, id).is_some()
                && view
                    .control
                    .as_ref()
                    .is_some_and(|c| c.paused == pause && c.version != version),
            "请核对会话当前状态"
        );
        Ok(page)
    }
    pub fn cancel_call(
        &self,
        id: &str,
        binding: &str,
        version: &str,
        call_id: &str,
    ) -> Result<Page> {
        ensure!(
            !id.is_empty() && !binding.is_empty() && !version.is_empty() && !call_id.is_empty(),
            "请重新核对当前调用"
        );
        let page: Page = serde_json::from_value(self.op(
            "cancel-call",
            json!({"id":id, "binding":binding, "controlVersion":version, "callId":call_id}),
        )?)?;
        let view = page.view.as_ref().context("未找到会话")?;
        // A program call has no chat row. A worker can still be shutting down.
        ensure!(
            view.id == id
                && view.binding == binding
                && locate(&page.groups, id).is_some()
                && view.turns.as_ref().is_some_and(|turns| turns
                    .iter()
                    .all(|t| t.id != call_id || t.state == "cancelled"))
                && view.control.as_ref().is_some_and(|c| {
                    c.version == version
                        && c.current_call
                            .as_ref()
                            .is_none_or(|call| call.id != call_id || call.state == "finishing")
                        && c.waiting_calls.iter().all(|call| call.id != call_id)
                }),
            "请核对本次调用的最新状态"
        );
        Ok(page)
    }
    /// Only a full, durable reply for the captured session may replace the transcript.
    pub fn new_context(&self, id: &str, binding: &str, revision: &str) -> Result<Page> {
        ensure!(
            !id.is_empty() && !binding.is_empty() && !revision.is_empty(),
            "请重新选择会话"
        );
        let data = json!({"id":id,"binding":binding,"revision":revision});
        let page: Page = serde_json::from_value(self.op("new-context", data)?)
            .context("无法确认开启结果，请核对会话分隔提示")?;
        let view = page.view.as_ref().context("目标会话已离线")?;
        ensure!(
            view.id == id
                && locate(&page.groups, id).is_some()
                && !view.binding.is_empty()
                && view.binding != binding
                && !view.revision.is_empty()
                && view.revision != revision
                && view.stored
                && !view.pending
                && !view.can_start_context
                && view
                    .turns
                    .as_ref()
                    .and_then(|ts| ts.last())
                    .is_some_and(|t| t.context_after),
            "无法确认开启结果，请核对会话分隔提示"
        );
        Ok(page)
    }
    pub fn set_appearance(
        &self,
        id: &str,
        binding: &str,
        version: u64,
        name: &str,
        icon: &str,
    ) -> Result<Page> {
        ensure!(!id.is_empty() && !binding.is_empty(), "请重新选择会话");
        let data =
            json!({"id":id,"binding":binding,"appearanceVersion":version,"name":name,"icon":icon});
        let page: Page = serde_json::from_value(self.op("appearance", data)?)
            .context("无法读取会话名称和图标")?;
        let view = page.view.as_ref().context("会话已变化，请重新选择")?;
        let (_, entry) = locate(&page.groups, id).context("未找到原会话")?;
        ensure!(
            view.id == id
                && view.binding == binding
                && entry.name == name
                && entry.icon == icon
                && entry.appearance_version.is_some_and(|v| v > version),
            "未能确认名称和图标，请刷新后核对"
        );
        Ok(page)
    }
    pub fn configure(
        &self,
        id: &str,
        binding: &str,
        serial: u64,
        settings: &Settings,
    ) -> Result<Page> {
        ensure!(!id.is_empty() && !binding.is_empty(), "请重新选择会话");
        let data = json!({"id":id,"binding":binding,"serial":serial,"settings":settings});
        let page: Page =
            serde_json::from_value(self.op("configure", data)?).context("会话设置回执无效")?;
        let view = page.view.as_ref().context("目标会话已离线")?;
        // An executor switch changes the context epoch, never the host or session.
        let next = serial.checked_add(1).context("会话设置版本无效")?;
        let switched = binding.split_once('/').is_some_and(|(host, rest)| {
            let prefix = format!("{host}/{id}/e{next}");
            rest.split('/').next() == Some(id)
                && (view.binding == prefix
                    || view
                        .binding
                        .strip_prefix(&prefix)
                        .is_some_and(|tail| tail.starts_with('/')))
        });
        ensure!(
            view.id == id
                && (view.binding == binding || switched)
                && locate(&page.groups, id).is_some()
                && view
                    .execution
                    .as_ref()
                    .is_some_and(|p| p.current == *settings && p.serial == next),
            "会话设置发生变化，请刷新"
        );
        Ok(page)
    }
    // The caller always uses this Wire's registration. Only a stable session ID
    // plus the binding displayed when the user pressed Send may route a message.
    pub fn page(
        &self,
        target: Target<'_>,
        revision: &str,
        message: Option<&Message>,
        sample: Option<(&str, &str, Usage)>,
        #[cfg(feature = "desktop")] progress: impl FnMut(Delivery),
    ) -> Result<Page> {
        let mut data = json!({"revision":revision, "includeLocalThread":true});
        if let Some((id, thread, usage)) = sample
            && matches!(target, Target::Session(key) if key == id)
        {
            data["usageThread"] = json!(thread);
            data["contextUsage"] = json!(usage);
        }
        match target {
            Target::LocalMain => (),
            Target::CreateLocal(key) => data["create"] = json!(key),
            Target::NewSession { target, name, icon } => {
                ensure!(
                    revision.is_empty() && !target.owner.is_empty(),
                    "新建会话缺少目标主机信息"
                );
                data = json!({"owner":target.owner,"name":name,"icon":icon});
                if let Some(binding) = target.remote_binding.as_ref() {
                    ensure!(!binding.is_empty(), "请重新选择目标主机");
                    data["binding"] = json!(binding);
                }
                if let Some(folder) = &target.folder {
                    ensure!(
                        !folder.id.is_empty() && !folder.binding.is_empty(),
                        "请重新选择分组"
                    );
                    data["folder"] = json!(folder.id);
                    data["outlineBinding"] = json!(folder.binding);
                }
            }
            Target::Session(id) => data["id"] = json!(id),
        }
        if let Some(msg) = message {
            ensure!(
                matches!(target, Target::Session(_)) && !msg.binding.is_empty(),
                "请选择在线会话"
            );
            #[cfg(feature = "desktop")]
            if let Target::Session(id) = target {
                data["message"] = packet(id, msg, |b| self.op("voice-block", b), progress)?;
            }
            #[cfg(not(feature = "desktop"))]
            {
                data["message"] = json!(msg);
            }
        }
        let page: Page = serde_json::from_value(self.op(
            if matches!(target, Target::NewSession { .. }) {
                "create-session"
            } else {
                "browse"
            },
            data,
        )?)
        .context("无法读取会话")?;
        if let Some(view) = &page.view {
            let (group, session) = locate(&page.groups, &view.id).context("目标会话已离线")?;
            let matches = match target {
                Target::LocalMain => group.local && session.main,
                Target::CreateLocal(key) => {
                    group.local
                        && if key == "main" {
                            session.main
                        } else {
                            !session.main && session.key.as_deref().unwrap_or(&session.name) == key
                        }
                }
                Target::NewSession { target, name, icon } => {
                    target.confirmed(group, &session.id)
                        && (group.local || view.local_thread_id.is_none())
                        && !session.main
                        && session.id != target.owner
                        && session.name == name
                        && session.icon == icon
                        && session.appearance_version.is_some()
                        && session
                            .key
                            .as_deref()
                            .is_some_and(|k| !k.is_empty() && k != "main")
                }
                Target::Session(id) => view.id == id,
            };
            ensure!(
                matches
                    && !view.id.is_empty()
                    && !view.binding.is_empty()
                    && message.is_none_or(|msg| msg.binding == view.binding),
                "会话标识不匹配"
            );
            ensure!(
                view.turns.is_some() || (!revision.is_empty() && revision == view.revision),
                "会话记录不完整"
            );
        } else {
            ensure!(
                message.is_none() && matches!(target, Target::Session(_)),
                "目标会话不可用"
            );
        }
        Ok(page)
    }
}
