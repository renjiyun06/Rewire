//! Whole-machine samples live only in the node process. A viewer reads the last
//! minute, even when this machine has had no turns. Only explicitly requested
//! frames travel through the relay. Never put paths or Codex payloads on the wire.
use crate::{codex::Client, wire::Wire};
use anyhow::{Result, ensure};
use serde::{Deserialize, Serialize};
use serde_json::json;
use std::{
    collections::VecDeque,
    path::PathBuf,
    sync::mpsc,
    thread,
    time::{Duration, Instant},
};

#[cfg(target_os = "linux")]
#[path = "host/linux.rs"]
mod platform;
#[cfg(windows)]
#[path = "host/windows.rs"]
mod platform;

const PERIOD: Duration = Duration::from_secs(2);
pub const POINTS: usize = 31;

#[derive(Serialize, Deserialize, Debug, Clone, Copy, PartialEq)]
pub struct Space(pub u64, pub u64); // used and total bytes
impl Space {
    fn from_free(total: u64, free: u64) -> Option<Self> {
        Some(Self(total.checked_sub(free)?, total))
    }
    pub fn percent(self) -> Option<u8> {
        (self.1 > 0).then(|| (100. * self.0 as f64 / self.1 as f64).round() as u8)
    }
}
#[derive(Serialize, Deserialize, Debug, Clone, Copy, PartialEq)]
#[serde(rename_all = "lowercase")]
pub enum System {
    Linux,
    Windows,
}

#[derive(Serialize, Deserialize, Debug, Clone, Copy, PartialEq)]
#[serde(rename_all = "lowercase")]
pub enum Source {
    Loading,
    Chatgpt,
    LoggedOut,
    Other,
    Unavailable,
    Stale,
}

#[derive(Serialize, Deserialize, Debug, Clone, PartialEq)]
#[serde(deny_unknown_fields)]
pub struct Quota {
    pub state: Source,
    pub tag: Option<String>,
    pub remaining: Option<u8>,
    pub reset: Option<i64>,
    pub updated: Option<i64>,
}
impl Quota {
    pub(crate) fn empty(state: Source) -> Self {
        Self {
            state,
            tag: None,
            remaining: None,
            reset: None,
            updated: None,
        }
    }
}

pub type Point = (Option<u8>, Option<u8>);

#[derive(Serialize, Deserialize, Debug, Clone)]
#[serde(deny_unknown_fields)]
pub struct Frame {
    pub os: System,
    pub history: VecDeque<Point>,
    pub memory: Option<Space>,
    pub swap: Option<Space>,
    // Fixed roles only. Never send mount paths, drive names or device IDs.
    pub volumes: Vec<(String, Space)>,
    pub quota: Quota,
}
impl Frame {
    pub fn read(wire: &Wire, id: &str) -> Result<Self> {
        let mut reply = wire.op("host-watch", json!({"id":id}))?;
        ensure!(reply["id"] == id, "主机连接已变化");
        let frame: Self = serde_json::from_value(reply["frame"].take())?;
        ensure!(frame.valid(), "主机数据无效");
        Ok(frame)
    }
    fn valid(&self) -> bool {
        let q = &self.quota;
        !self.history.is_empty()
            && self.history.len() <= POINTS
            && self
                .history
                .iter()
                .all(|(a, b)| a.unwrap_or(0) <= 100 && b.unwrap_or(0) <= 100)
            && self.volumes.len() <= 10
            && self
                .volumes
                .iter()
                .all(|(key, _)| matches!(key.as_str(), "system" | "work" | "data"))
            && self
                .memory
                .iter()
                .chain(self.swap.iter())
                .chain(self.volumes.iter().map(|v| &v.1))
                .all(|s| s.0 <= s.1)
            && q.remaining.unwrap_or(0) <= 100
            && q.tag
                .as_ref()
                .is_none_or(|t| t.len() == 8 && t.bytes().all(|b| b.is_ascii_hexdigit()))
    }
}

#[derive(Clone, Copy)]
struct Ticks {
    total: u64,
    idle: u64,
}
impl Ticks {
    fn load(self, previous: Self) -> Option<u8> {
        let total = self.total.checked_sub(previous.total)?;
        let idle = self.idle.checked_sub(previous.idle)?;
        Space::from_free(total, idle)?.percent()
    }
}

#[derive(Default)]
struct Samples {
    cpu: Option<Ticks>,
    memory: Option<Space>,
    swap: Option<Space>,
    history: VecDeque<Point>,
    disks: Option<(Instant, Vec<(String, Space)>)>,
}
impl Samples {
    fn sample(&mut self) {
        let ticks = platform::cpu();
        let busy = ticks.zip(self.cpu).and_then(|(now, prev)| now.load(prev));
        self.cpu = ticks;
        (self.memory, self.swap) = platform::memory();
        if self.history.len() >= POINTS {
            self.history.pop_front();
        }
        self.history
            .push_back((busy, self.memory.and_then(Space::percent)));
    }
    fn frame(&mut self, workspace: &std::path::Path, client: Option<Client>) -> Frame {
        let quota = client.map_or_else(|| Quota::empty(Source::Unavailable), |c| c.quota());
        if self
            .disks
            .as_ref()
            .is_none_or(|(at, _)| at.elapsed() >= Duration::from_secs(30))
        {
            self.disks = Some((Instant::now(), platform::volumes(workspace)));
        }
        Frame {
            os: platform::SYSTEM,
            history: self.history.clone(),
            memory: self.memory,
            swap: self.swap,
            volumes: self.disks.as_ref().unwrap().1.clone(),
            quota,
        }
    }
}

// Bounded handoff. A slow filesystem or a timed-out status delivery can never
// hold a turn, its heartbeat, or the long poll that admits the next lease.
pub(crate) struct Monitor(mpsc::SyncSender<Option<Client>>);
impl Monitor {
    pub(crate) fn start(wire: Wire, workspace: PathBuf) -> Self {
        let (tx, rx) = mpsc::sync_channel(1);
        let _ = thread::Builder::new()
            .name("rewire-host".into())
            .spawn(move || {
                let mut samples = Samples::default();
                let mut next = Instant::now();
                loop {
                    let now = Instant::now();
                    if now >= next {
                        if now.duration_since(next) >= PERIOD {
                            // Suspend/resume or a long sampling interruption. Don't
                            // join two unrelated periods with an invented line.
                            samples = Samples::default();
                        }
                        samples.sample();
                        next = now + PERIOD;
                    }
                    match rx.recv_timeout(next.saturating_duration_since(Instant::now())) {
                        Ok(client) => {
                            let frame = samples.frame(&workspace, client);
                            let _ = wire.op("host-send", json!({"frame":frame}));
                        }
                        Err(mpsc::RecvTimeoutError::Timeout) => continue,
                        Err(mpsc::RecvTimeoutError::Disconnected) => return,
                    }
                }
            });
        Self(tx)
    }
    pub(crate) fn request(&self, client: Option<Client>) {
        let _ = self.0.try_send(client);
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn ticks_and_memory_have_a_fixed_scale() {
        let prev = Ticks { total: 50, idle: 8 };
        assert_eq!(
            Ticks {
                total: 150,
                idle: 83
            }
            .load(prev),
            Some(25)
        );
        assert_eq!(prev.load(prev), None);
        assert_eq!(Space(0, 0).percent(), None);
        assert_eq!(Space::from_free(25, 8), Some(Space(17, 25)));
    }
    #[test]
    fn native_readings_are_bounded_and_contain_no_paths() {
        let mut s = Samples::default();
        for _ in 0..POINTS + 1 {
            s.sample();
        }
        thread::sleep(Duration::from_millis(150));
        s.sample();
        let frame = s.frame(&std::env::current_dir().unwrap(), None);
        assert_eq!(frame.history.len(), POINTS);
        assert!(frame.history.back().unwrap().0.is_some());
        assert!(frame.memory.unwrap().1 > 0);
        assert!(frame.volumes.iter().any(|v| v.0 == "system" && v.1.1 > 0));
        assert!(frame.valid());
        let serialized = serde_json::to_string(&frame).unwrap();
        assert!(!serialized.contains('/') && !serialized.contains('\\'));
        assert!(serde_json::from_str::<Frame>(&serialized).unwrap().valid());
    }
}
