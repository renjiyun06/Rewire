//! Recovery belongs to one existing lease. Never replay a start, a turn or a receipt.
use crate::wire::{self, Lease, Usage, Wire};
use anyhow::{Result, ensure};
use serde_json::Value;
use std::{
    sync::{
        atomic::{AtomicBool, Ordering},
        mpsc,
    },
    time::{Duration, Instant},
};

const INTERVAL: Duration = Duration::from_millis(900);
// The relay expires a busy lease after 45 s. Count requests and backoff together.
pub(crate) const GRACE: Duration = Duration::from_secs(40);

struct Schedule {
    deadline: Instant,
    next: Instant,
    delay: Duration,
}

impl Schedule {
    fn new(now: Instant) -> Self {
        Self {
            deadline: now + GRACE,
            next: now,
            delay: Duration::ZERO,
        }
    }

    fn confirmed(&mut self, now: Instant) {
        self.deadline = now + GRACE;
        self.next = now + INTERVAL;
        self.delay = Duration::ZERO;
    }

    fn missed(&mut self, now: Instant) {
        self.delay = (self.delay * 2).clamp(Duration::from_secs(1), Duration::from_secs(4));
        self.next = now + self.delay;
    }

    fn remaining(&self, now: Instant) -> Result<Duration> {
        ensure!(now < self.deadline, "心跳失联已达 40 秒，请核对调用状态");
        Ok(self.deadline - now)
    }

    fn timeout(&self, now: Instant) -> Result<Option<Duration>> {
        let left = self.remaining(now)?;
        Ok((now >= self.next).then(|| left.min(wire::REQUEST_TIMEOUT)))
    }
}

pub(crate) struct Heartbeat<'a> {
    wire: &'a Wire,
    lease: &'a Lease,
    stop: &'a AtomicBool,
    report: &'a mut dyn FnMut(bool),
    schedule: Schedule,
    uploads: crate::publication::Uploads,
}

impl<'a> Heartbeat<'a> {
    pub(crate) fn new(
        wire: &'a Wire,
        lease: &'a Lease,
        stop: &'a AtomicBool,
        report: &'a mut dyn FnMut(bool),
    ) -> Self {
        Self {
            wire,
            lease,
            stop,
            report,
            schedule: Schedule::new(Instant::now()),
            uploads: Default::default(),
        }
    }

    pub(crate) fn retrying(&self) -> bool {
        !self.schedule.delay.is_zero()
    }

    pub(crate) fn wait_time(&self, max: Duration) -> Duration {
        let wake = self.schedule.next.min(self.schedule.deadline);
        max.min(wake.saturating_duration_since(Instant::now()))
    }

    pub(crate) fn confirmed(&mut self) {
        self.schedule.confirmed(Instant::now());
        (self.report)(true);
    }

    fn request(&self, usage: Option<Usage>, timeout: Duration) -> Result<Value> {
        let body = Usage::packet(usage);
        if !self.retrying() && timeout == wire::REQUEST_TIMEOUT {
            return self.wire.lease_op(self.lease, "beat", body, timeout);
        }

        // Socket timeouts can round up by hundreds of milliseconds. Bound the
        // wait for a retry independently. Only this turn can act on the reply,
        // and dropping the receiver discards any reply after stop or expiry.
        let (tx, rx) = mpsc::sync_channel(1);
        let wire = self.wire.clone();
        let lease = self.lease.clone();
        let deadline = self.schedule.deadline;
        std::thread::Builder::new()
            .name("rewire-heartbeat".into())
            .spawn(move || {
                let left = deadline.saturating_duration_since(Instant::now());
                if !left.is_zero() {
                    let _ = tx.send(wire.lease_op(&lease, "beat", body, timeout.min(left)));
                }
            })?;
        loop {
            ensure!(!self.stop.load(Ordering::Acquire), "代理正在退出");
            let left = self.schedule.remaining(Instant::now())?;
            match rx.recv_timeout(left.min(Duration::from_millis(100))) {
                Ok(reply) => return reply,
                Err(mpsc::RecvTimeoutError::Timeout) => continue,
                Err(mpsc::RecvTimeoutError::Disconnected) => {
                    self.schedule.remaining(Instant::now())?;
                    anyhow::bail!("心跳请求意外中止");
                }
            }
        }
    }

    // Each poll performs at most one HTTP request. Keep reading executor events
    // during backoff, including turns that complete while the link is down.
    pub(crate) fn poll(&mut self, usage: Option<Usage>) -> Result<Option<Value>> {
        ensure!(!self.stop.load(Ordering::Acquire), "代理正在退出");
        let Some(timeout) = self.schedule.timeout(Instant::now())? else {
            return Ok(None);
        };
        let reply = self.request(usage, timeout);
        ensure!(!self.stop.load(Ordering::Acquire), "代理正在退出");
        let now = Instant::now();
        match reply {
            Ok(value) => {
                self.schedule.remaining(now)?;
                if self.retrying() {
                    crate::journal::event("transport", "done", "心跳已恢复", 0, None);
                }
                self.confirmed();
                self.uploads.observe(&value, self.wire, self.lease);
                Ok(Some(value))
            }
            Err(e) if wire::transport_lost(&e) => {
                self.schedule.remaining(now)?;
                if !self.retrying() {
                    crate::journal::event("transport", "running", "心跳断开，正在重连", 0, None);
                    (self.report)(false);
                }
                self.schedule.missed(now);
                Ok(None)
            }
            Err(e) => {
                let reason = if e.to_string().contains("HTTP 503") {
                    "心跳被拒 · HTTP 503"
                } else {
                    "心跳未获确认"
                };
                crate::journal::event("transport", "failed", reason, 0, None);
                Err(e)
            }
        }
    }

    // Before a turn exists, keep it on hold until the relay confirms ownership.
    pub(crate) fn before_start(&mut self) -> Result<bool> {
        loop {
            if let Some(reply) = self.poll(None)? {
                return Ok(reply["pause"] == true);
            }
            if !self.retrying() {
                return Ok(false);
            }
            std::thread::sleep(self.wait_time(Duration::from_millis(100)));
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn attempts_share_one_deadline_and_success_resets_the_backoff() -> Result<()> {
        let start = Instant::now();
        let at = |seconds| start + Duration::from_secs(seconds);
        let mut s = Schedule::new(start);
        assert_eq!(s.timeout(start)?, Some(Duration::from_secs(8)));
        s.confirmed(start);
        assert_eq!(s.timeout(start + Duration::from_millis(899))?, None);
        for (missed, next) in [(9, 10), (18, 20), (28, 32), (33, 37)] {
            s.missed(at(missed));
            assert_eq!(s.timeout(at(next) - Duration::from_millis(1))?, None);
            assert_eq!(
                s.timeout(at(next))?,
                Some(Duration::from_secs((40 - next).min(8)))
            );
        }
        s.missed(at(39));
        assert!(s.timeout(at(40)).is_err());
        s.confirmed(at(39));
        assert_eq!(s.timeout(at(40))?, Some(wire::REQUEST_TIMEOUT));
        s.missed(at(41));
        assert_eq!(s.next, at(42));
        assert_eq!(s.timeout(at(78))?, Some(Duration::from_secs(1)));
        assert!(s.timeout(at(79)).is_err());
        Ok(())
    }

    #[test]
    fn retry_only_transport_errors() {
        use std::io::ErrorKind;
        let lost = ureq::Error::Io(ErrorKind::TimedOut.into());
        assert!(wire::transport_lost(
            &anyhow::Error::new(lost).context("timeout")
        ));
        assert!(!wire::transport_lost(&wire::Revoked.into()));
        assert!(!wire::transport_lost(&ureq::Error::StatusCode(403).into()));
        assert!(!wire::transport_lost(&anyhow::anyhow!("连接超时")));
    }
}
