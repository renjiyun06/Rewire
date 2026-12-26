//! One stdio reader and writer per App Server. The routing lock is never held
//! while waiting for a pipe, an RPC, a lease heartbeat or the UI.
use super::*;
use std::{
    collections::{HashMap, HashSet},
    io::{BufRead, BufReader, Write},
    sync::{Arc, Mutex},
    thread,
};

#[path = "quota.rs"]
mod quota;

pub(super) struct Server {
    pub(super) child: Child,
    pub(super) client: Client,
}

#[derive(Clone)]
pub struct Client(Arc<Mutex<Routes>>);

struct Pending {
    tx: mpsc::Sender<Value>,
    // If the caller is revoked before turn/start replies, the reader must
    // still interrupt the exact turn when its authoritative id arrives.
    start: Option<String>,
}
struct Slot {
    events: Option<mpsc::SyncSender<Value>>,
    attached: bool,
    starting: bool,
    running: Option<String>,
    early_ends: HashSet<String>,
    cancelled_at: Option<Instant>,
}
#[derive(Default)]
struct Routes {
    quota: quota::Cache,
    out: Option<mpsc::Sender<Value>>,
    seq: u64,
    pending: HashMap<u64, Pending>,
    loaded: HashSet<String>,
    slots: HashMap<String, Slot>,
    retire: bool,
}
impl Routes {
    fn send(&self, msg: Value) -> Result<()> {
        self.out
            .as_ref()
            .context("App Server 已断开")?
            .send(msg)
            .map_err(|_| anyhow::anyhow!("App Server 写入失败"))
    }
    fn disconnect(&mut self) {
        self.out.take();
        self.pending.clear();
        self.slots.clear();
        self.loaded.clear();
    }
    fn interrupt(&mut self, id: &str) {
        let Some(slot) = self.slots.get_mut(id) else {
            return;
        };
        let Some(turn) = slot.running.clone() else {
            return;
        };
        if slot.cancelled_at.is_some() {
            return;
        }
        slot.cancelled_at = Some(Instant::now());
        self.seq += 1;
        // Fire and forget. Only turn/completed or thread/closed releases the
        // thread. An acknowledgement alone is not proof of termination.
        let _ = self.send(json!({"id":self.seq,"method":"turn/interrupt",
            "params":{"threadId":id,"turnId":turn}}));
    }
    fn reply(&mut self, n: u64, msg: Value) {
        let Some(waiter) = self.pending.remove(&n) else {
            return;
        };
        if let Some(id) = &waiter.start
            && let Some(slot) = self.slots.get_mut(id)
        {
            slot.starting = false;
            slot.cancelled_at = None;
            let turn = msg["result"]["turn"]["id"]
                .as_str()
                .filter(|s| !s.is_empty());
            if turn.is_none() {
                // Explicit rejection: revalidate the binding on the NEXT
                // lease, never replay a possibly started user request.
                self.loaded.remove(id);
                if msg["error"].is_null() {
                    self.retire = true;
                }
            }
            slot.running = turn
                .filter(|t| !slot.early_ends.contains(*t))
                .map(String::from);
            slot.early_ends.clear();
            if !slot.attached {
                if slot.running.is_some() {
                    self.interrupt(id);
                } else {
                    self.slots.remove(id);
                }
            }
        }
        let _ = waiter.tx.send(msg);
    }
    fn route(&mut self, msg: Value) -> Result<()> {
        let Some(method) = msg["method"].as_str() else {
            if let Some(n) = msg["id"].as_u64() {
                self.reply(n, msg)
            }
            return Ok(());
        };
        if let Some(id) = msg.get("id") {
            return self.send(
                json!({"id":id,"error":{"code":-32601,"message":"Client request not supported"}}),
            );
        }
        let p = &msg["params"];
        // Account notifications have no thread and are shared by all sessions.
        if self.quota.observe(method, p) {
            return Ok(());
        }
        let Some(id) = p["threadId"].as_str() else {
            return Ok(());
        };
        if method == "thread/closed" {
            self.loaded.remove(id);
            // A delayed reply or a retiring guard must never touch the next
            // reservation. Keep the closed slot until its observer drops it.
            self.pending.retain(|_, p| p.start.as_deref() != Some(id));
            if let Some(slot) = self.slots.get_mut(id) {
                if slot.attached {
                    slot.events = None;
                    slot.starting = false;
                    slot.running = None;
                    slot.cancelled_at = None;
                } else {
                    self.slots.remove(id);
                }
            }
            return Ok(());
        }
        // Drop deltas, telemetry and unrelated events before queuing anything.
        if !matches!(
            method,
            "turn/completed"
                | "turn/plan/updated"
                | "item/started"
                | "item/completed"
                | "thread/tokenUsage/updated"
        ) {
            return Ok(());
        }
        let Some(slot) = self.slots.get_mut(id) else {
            return Ok(());
        };
        if !slot.starting && slot.running.is_none() {
            return Ok(());
        }
        let end = method == "turn/completed";
        let turn = if end {
            p["turn"]["id"].as_str()
        } else {
            p["turnId"].as_str()
        };
        let Some(turn) = turn else { return Ok(()) };
        if !slot.starting && slot.running.as_deref() != Some(turn) {
            return Ok(());
        }
        if end {
            if slot.starting {
                if slot.early_ends.len() < 1024 {
                    slot.early_ends.insert(turn.to_owned());
                }
            } else {
                slot.running = None
            }
            if !slot.attached && !slot.starting {
                self.slots.remove(id);
                return Ok(());
            }
        }
        // A slow consumer must not stall the other sessions or grow without
        // bound. Disconnect just this receiver on overflow so its guard cancels.
        if let Some(tx) = &slot.events
            && tx.try_send(msg).is_err()
        {
            slot.events = None;
        }
        Ok(())
    }
}

impl Server {
    pub(super) fn launch(exe: &Path, cwd: &Path) -> Result<Self> {
        let mut child = Child::launch(exe, &["app-server", "--listen", "stdio://"], cwd)?;
        let mut input = child.input.take().unwrap();
        let output = child.output.take().unwrap();
        let (tx, rx) = mpsc::channel::<Value>();
        let client = Client(Arc::new(Mutex::new(Routes {
            out: Some(tx),
            ..Routes::default()
        })));
        let server = Self { child, client };
        let monitor = server.client.clone();
        server.child.on_exit(move || monitor.disconnect())?;
        let writer = server.client.clone();
        thread::Builder::new()
            .name("codex-writer".into())
            .spawn(move || {
                for packet in rx {
                    let mut line = packet.to_string().into_bytes();
                    line.push(b'\n');
                    if input.write_all(&line).and_then(|_| input.flush()).is_err() {
                        writer.disconnect();
                        break;
                    }
                }
            })?;
        let reader = server.client.clone();
        thread::Builder::new()
            .name("codex-reader".into())
            .spawn(move || {
                for line in BufReader::new(output).lines() {
                    let Ok(line) = line else { break };
                    if line.trim().is_empty() {
                        continue;
                    }
                    let Ok(msg) = serde_json::from_str(&line) else {
                        break;
                    };
                    if reader.0.lock().unwrap().route(msg).is_err() {
                        break;
                    }
                }
                reader.disconnect();
            })?;
        Ok(server)
    }
    pub(super) fn close(&mut self) -> Result<()> {
        self.client.disconnect();
        self.child.shutdown(2500)
    }
}
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.close();
    }
}

impl Client {
    fn disconnect(&self) {
        self.0.lock().unwrap().disconnect()
    }
    pub fn alive(&self) -> bool {
        let r = self.0.lock().unwrap();
        if r.out.is_none() {
            return false;
        }
        let overdue = r.slots.values().any(|s| {
            s.cancelled_at
                .is_some_and(|t| t.elapsed() >= Duration::from_secs(12))
        });
        // Recycle a stalled server only after its other workers have drained.
        !(r.retire || overdue) || r.slots.values().any(|s| s.attached)
    }
    pub(super) fn send(&self, msg: Value) -> Result<()> {
        self.0.lock().unwrap().send(msg)
    }
    pub(super) fn rpc(
        &self,
        method: &str,
        params: Value,
        check: &mut impl FnMut() -> Result<()>,
    ) -> Result<Value> {
        check()?;
        let (tx, rx) = mpsc::channel();
        let id = {
            let mut r = self.0.lock().unwrap();
            r.seq += 1;
            let id = r.seq;
            let start = if method == "turn/start" {
                let key = field(&params, "threadId")?;
                let slot = r.slots.get_mut(&key).context("会话已卸载")?;
                ensure!(
                    slot.events.is_some() && !slot.starting && slot.running.is_none(),
                    "会话正在执行"
                );
                slot.starting = true;
                Some(key)
            } else {
                None
            };
            r.send(json!({"id":id,"method":method,"params":params}))?;
            r.pending.insert(id, Pending { tx, start });
            id
        };
        let sent = Instant::now();
        loop {
            match rx.recv_timeout(Duration::from_millis(150)) {
                Ok(msg) => {
                    ensure!(
                        msg["error"].is_null(),
                        "App Server {method} 失败 ({})",
                        msg["error"]["code"]
                    );
                    return Ok(msg["result"].clone());
                }
                Err(mpsc::RecvTimeoutError::Disconnected) => bail!("App Server 已断开"),
                Err(mpsc::RecvTimeoutError::Timeout) => {}
            }
            let timed_out = sent.elapsed() >= Duration::from_secs(90);
            let checked = if timed_out {
                Err(anyhow::anyhow!("App Server {method} 超时"))
            } else {
                check()
            };
            if let Err(err) = checked {
                let mut r = self.0.lock().unwrap();
                if method != "turn/start" {
                    r.pending.remove(&id);
                }
                if timed_out {
                    r.retire = true;
                }
                return Err(err);
            }
        }
    }

    pub(super) fn reserve(&self, id: String) -> Result<Subscription> {
        let (tx, rx) = mpsc::sync_channel(1024);
        let mut r = self.0.lock().unwrap();
        ensure!(r.out.is_some(), "App Server 已断开");
        ensure!(!r.slots.contains_key(&id), "上一轮仍在结束，未重复启动");
        let loaded = r.loaded.contains(&id);
        r.slots.insert(
            id.clone(),
            Slot {
                events: Some(tx),
                attached: true,
                starting: false,
                running: None,
                early_ends: HashSet::new(),
                cancelled_at: None,
            },
        );
        Ok(Subscription {
            client: self.clone(),
            thread: id,
            loaded,
            events: rx,
        })
    }
}

pub(super) struct Subscription {
    client: Client,
    pub(super) thread: String,
    pub(super) loaded: bool,
    pub(super) events: mpsc::Receiver<Value>,
}
impl Subscription {
    pub(super) fn mark_loaded(&self) -> Result<()> {
        let mut r = self.client.0.lock().unwrap();
        ensure!(
            r.slots
                .get(&self.thread)
                .is_some_and(|s| s.events.is_some()),
            "会话已卸载"
        );
        r.loaded.insert(self.thread.clone());
        Ok(())
    }
    pub(super) fn cancel(&self) {
        self.client.0.lock().unwrap().interrupt(&self.thread);
    }
}
impl Drop for Subscription {
    fn drop(&mut self) {
        let mut r = self.client.0.lock().unwrap();
        let Some(slot) = r.slots.get_mut(&self.thread) else {
            return;
        };
        slot.attached = false;
        slot.events = None;
        if slot.starting {
            // Cancellation raced a delayed turn/start acknowledgement.
            slot.cancelled_at = Some(Instant::now());
        } else if slot.running.is_some() {
            r.interrupt(&self.thread);
        } else {
            r.slots.remove(&self.thread);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn closed_thread_cannot_deliver_a_late_reply_to_its_next_observer() -> Result<()> {
        let (tx, rx) = mpsc::channel();
        let client = Client(Arc::new(Mutex::new(Routes {
            out: Some(tx),
            ..Routes::default()
        })));
        let old = client.reserve("same".into())?;
        old.mark_loaded()?;
        let packet = |method: &str| json!({"method":method,"params":{"threadId":"same"}});
        let start = || client.rpc("turn/start", json!({"threadId":"same"}), &mut || Ok(()));
        thread::scope(|s| -> Result<()> {
            let pending = s.spawn(start);
            let first = rx.recv_timeout(Duration::from_secs(2))?;
            client.0.lock().unwrap().route(packet("thread/closed"))?;
            assert!(pending.join().unwrap().is_err());
            assert!(client.reserve("same".into()).is_err());
            drop(old);
            let new = client.reserve("same".into())?;
            assert!(!new.loaded);
            new.mark_loaded()?;
            let pending = s.spawn(start);
            let second = rx.recv_timeout(Duration::from_secs(2))?;
            let reply = |id: &Value, t: &str| json!({"id":id,"result":{"turn":{"id":t}}});
            let mut r = client.0.lock().unwrap();
            r.route(reply(&first["id"], "old"))?;
            r.route(reply(&second["id"], "new"))?;
            drop(r);
            assert_eq!(pending.join().unwrap()?["turn"]["id"], "new");
            new.cancel();
            assert_eq!(
                rx.recv_timeout(Duration::from_secs(2))?["params"]["turnId"],
                "new"
            );
            Ok(())
        })
    }
}
