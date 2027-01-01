//! One JSONL stream per active Rewire session. Unsolicited events have no
//! request identifier, so never multiplex two turns on one Pi subprocess.
use crate::process::Child;
use anyhow::{Context, Result, bail, ensure};
use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Read, Write},
    sync::mpsc,
    thread,
    time::{Duration, Instant},
};

pub(super) struct Rpc {
    child: Child,
    events: mpsc::Receiver<Value>,
    seq: u64,
}
impl Rpc {
    pub(super) fn start(mut child: Child) -> Result<Self> {
        let output = child.output.take().context("Pi 输出不可用")?;
        let (send, events) = mpsc::sync_channel(128);
        thread::Builder::new().name("pi-rpc".into()).spawn(move||{
            let mut input=BufReader::new(output);
            loop {
                let mut buf=Vec::new();
                if Read::by_ref(&mut input).take(32*1024*1024).read_until(b'\n',&mut buf).is_err() || !buf.ends_with(b"\n"){break}
                let Ok(v)=serde_json::from_slice::<Value>(&buf) else { break };
                // Never buffer growing token streams, tool inputs or results.
                let event=match v["type"].as_str(){
                    Some("extension_ui_request") if matches!(v["method"].as_str(),
                        Some("notify"|"setStatus"|"setWidget"|"setTitle"|"set_editor_text")) => continue,
                    Some("response"|"agent_settled"|"extension_ui_request")=>v,
                    Some("tool_execution_start"|"tool_execution_end")=>json!({"type":v["type"],"toolCallId":v["toolCallId"],"toolName":v["toolName"],"isError":v["isError"]}),
                    Some("message_end") if v["message"]["role"]=="assistant"=>{
                    let text=v["message"]["content"].as_array().into_iter().flatten()
                        .filter(|part|part["type"]=="text").filter_map(|p|p["text"].as_str())
                        .collect::<Vec<_>>().join("\n");
                    json!({"type":"message_end","stop":v["message"]["stopReason"],"visible":text})
                },
                    _=>continue,
                };
                if send.send(event).is_err(){break}
            }
        })?;
        Ok(Self {
            child,
            events,
            seq: 0,
        })
    }
    pub(super) fn alive(&self) -> bool {
        matches!(self.child.wait(0), Ok(None))
    }
    pub(super) fn send(&mut self, mut data: Value) -> Result<String> {
        self.seq += 1;
        let id = self.seq.to_string();
        data["id"] = json!(id);
        let mut line = serde_json::to_vec(&data)?;
        line.push(b'\n');
        self.child
            .input
            .as_mut()
            .context("Pi 进程已关闭")?
            .write_all(&line)
            .context("无法向 Pi 发送命令")?;
        Ok(id)
    }
    pub(super) fn read(&self, wait: Duration) -> Result<Option<Value>> {
        match self.events.recv_timeout(wait) {
            Ok(v) if v["type"] == "extension_ui_request" => bail!("Pi 请求交互操作，节点无法处理"),
            Ok(v) => Ok(Some(v)),
            Err(mpsc::RecvTimeoutError::Timeout) if self.alive() => Ok(None),
            Err(_) => bail!("Pi 进程已退出或 RPC 连接中断，未重放调用"),
        }
    }
    pub(super) fn request(
        &mut self,
        data: Value,
        mut check: impl FnMut() -> Result<()>,
    ) -> Result<Value> {
        let id = self.send(data)?;
        let deadline = Instant::now() + Duration::from_secs(12);
        loop {
            check()?;
            ensure!(Instant::now() < deadline, "Pi 命令超时");
            let Some(mut v) = self.read(Duration::from_millis(100))? else {
                continue;
            };
            ensure!(
                v["type"] == "response" && v["id"] == id,
                "Pi 命令响应不匹配"
            );
            ensure!(
                v["success"] == true,
                "Pi 未接受命令，请核对模型、登录或会话记录"
            );
            return Ok(v["data"].take());
        }
    }
}
impl Drop for Rpc {
    fn drop(&mut self) {
        let _ = self.child.shutdown(650);
    }
}
