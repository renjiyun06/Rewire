//! Account-wide windows are unrelated to context tokens. Read the active
//! environment only. Never log, serialize or keep the raw account response.
use super::*;
use crate::host::{Quota, Source};
use sha2::{Digest, Sha256};
use std::time::{SystemTime, UNIX_EPOCH};

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_secs() as i64
}
fn weekly(response: &Value) -> Option<(u8, Option<i64>)> {
    let bucket = response["rateLimitsByLimitId"]
        .get("codex")
        .unwrap_or(&response["rateLimits"]);
    if bucket["limitId"].as_str().is_some_and(|id| id != "codex") {
        return None;
    }
    for name in ["primary", "secondary"] {
        let window = &bucket[name];
        if window["windowDurationMins"] == 10080 {
            let used = window["usedPercent"].as_f64()?;
            if used < 0. {
                return None;
            }
            return Some((
                (100. - used).clamp(0., 100.).round() as u8,
                window["resetsAt"].as_i64().filter(|&v| v > 0),
            ));
        }
    }
    None
}
fn summary(account: &Value, response: &Value) -> Quota {
    let mut q = Quota::empty(Source::Chatgpt);
    let email = account["email"]
        .as_str()
        .unwrap_or("")
        .trim()
        .to_lowercase();
    let scope = response["accountId"]
        .as_str()
        .or_else(|| account["workspaceName"].as_str())
        .unwrap_or("");
    if !email.is_empty() || !scope.is_empty() {
        let digest = Sha256::digest(format!("rewire-codex-v1\0{email}\0{scope}"));
        q.tag = Some(format!(
            "{:02X}{:02X}{:02X}{:02X}",
            digest[0], digest[1], digest[2], digest[3]
        ));
    }
    q.updated = Some(now());
    if let Some((remaining, reset)) = weekly(response) {
        q.remaining = Some(remaining);
        q.reset = reset;
    }
    q
}
#[derive(Default)]
pub(super) struct Cache {
    generation: u64,
    in_flight: bool,
    refresh: Option<Instant>,
    current: Option<Quota>,
}
impl Cache {
    pub(super) fn observe(&mut self, method: &str, params: &Value) -> bool {
        match method {
            "account/updated" | "account/login/completed" => {
                self.generation = self.generation.wrapping_add(1);
                self.current = None;
                self.refresh = None;
            }
            "account/rateLimits/updated" => {
                if let Some((remaining, reset)) = weekly(params)
                    && reset.is_none_or(|ts| ts > now())
                    && let Some(q) = &mut self.current
                    && matches!(q.state, Source::Chatgpt | Source::Stale)
                    && q.tag.is_some()
                {
                    q.state = Source::Chatgpt;
                    q.remaining = Some(remaining);
                    q.reset = reset;
                    q.updated = Some(now());
                    self.generation = self.generation.wrapping_add(1);
                    self.refresh = Some(Instant::now() + Duration::from_secs(300));
                }
            }
            _ => return false,
        }
        true
    }
    fn finish(&mut self, generation: u64, value: Option<Quota>) {
        self.in_flight = false;
        if generation != self.generation {
            return;
        }
        // A late response from the previous window must not trigger another
        // lookup at every 2-second chart tick while the provider catches up.
        let value = value.filter(|q| q.reset.is_none_or(|ts| ts > now()));
        let retry = value.is_none();
        if let Some(q) = value {
            self.current = Some(q);
        } else if let Some(q) = self.current.as_mut().filter(|q| q.remaining.is_some()) {
            q.state = Source::Stale;
        } else {
            self.current = Some(Quota::empty(Source::Unavailable));
        }
        self.refresh = Some(Instant::now() + Duration::from_secs(if retry { 30 } else { 300 }));
    }
}
impl Client {
    // Start at most one asynchronous lookup per App Server. Even a stalled
    // rate-limit endpoint must not delay the CPU graph or retire a healthy server.
    pub(crate) fn quota(&self) -> Quota {
        let mut r = self.0.lock().unwrap();
        let cache = &mut r.quota;
        if let Some(q) = &mut cache.current
            && q.reset.is_some_and(|ts| ts <= now())
            && q.remaining.is_some()
        {
            q.remaining = None;
            q.reset = None;
            q.state = Source::Loading;
            cache.refresh = None;
        }
        if !cache.in_flight && cache.refresh.is_none_or(|t| Instant::now() >= t) {
            cache.in_flight = true;
            let generation = cache.generation;
            let client = self.clone();
            if thread::Builder::new()
                .name("rewire-quota".into())
                .spawn(move || {
                    let result = client.read_quota().ok();
                    client.0.lock().unwrap().quota.finish(generation, result);
                })
                .is_err()
            {
                cache.finish(generation, None);
            }
        }
        cache
            .current
            .clone()
            .unwrap_or_else(|| Quota::empty(Source::Loading))
    }
    fn read_quota(&self) -> Result<Quota> {
        let started = Instant::now();
        let mut check = || {
            ensure!(started.elapsed() < Duration::from_secs(8), "额度读取超时");
            Ok(())
        };
        let reply = self.rpc("account/read", json!({"refreshToken":false}), &mut check)?;
        let account = reply.get("account").context("账号信息不可用")?;
        if account.is_null() {
            return Ok(Quota::empty(Source::LoggedOut));
        }
        if account["type"] != "chatgpt" {
            return Ok(Quota::empty(Source::Other));
        }
        let limits = self.rpc("account/rateLimits/read", Value::Null, &mut check)?;
        Ok(summary(account, &limits))
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn expired_reply_backs_off_without_showing_a_spent_previous_week() {
        let mut cache = Cache::default();
        let mut expired = Quota::empty(Source::Chatgpt);
        expired.remaining = Some(0);
        expired.reset = Some(now() - 1);
        cache.finish(0, Some(expired));
        assert_eq!(cache.current.unwrap().state, Source::Unavailable);
        assert!(cache.refresh.unwrap() > Instant::now());
    }
    #[test]
    fn identifies_week_by_duration_not_position_or_another_bucket() {
        let week = json!({"windowDurationMins":10080,"usedPercent":32,"resetsAt":1999999999});
        let short = json!({"windowDurationMins":300,"usedPercent":10});
        assert_eq!(
            weekly(&json!({"rateLimits":{"primary":week}})),
            Some((68, Some(1999999999)))
        );
        assert_eq!(
            weekly(&json!({"rateLimits":{"limitId":"other","primary":week}})),
            None
        );
        assert_eq!(weekly(&json!({"rateLimits":{"primary":short}})), None);
        let limits = json!({"accountId":"secret-workspace","rateLimitsByLimitId":{"codex":{"primary":short,"secondary":week}}});
        let q = summary(&json!({"email":"private@domain"}), &limits);
        assert_eq!(q.remaining, Some(68));
        assert_eq!(q.tag.as_ref().unwrap().len(), 8);
        let wire = serde_json::to_string(&q).unwrap();
        assert!(!wire.contains("private") && !wire.contains("secret"));
        let mut cache = Cache::default();
        cache.finish(0, Some(q.clone()));
        cache.observe(
            "account/rateLimits/updated",
            &json!({"rateLimits":{"primary":{"windowDurationMins":10080,"usedPercent":99}}}),
        );
        assert_eq!(cache.current.as_ref().unwrap().remaining, Some(1));
        cache.observe("account/updated", &json!({}));
        cache.finish(0, Some(q));
        assert!(cache.current.is_none());
    }
}
