//! The panel authenticates over the existing HTTPS entry point. The node's
//! registration and work lease do not depend on this thread or its cookie.
use rune::SecretString;
use serde::{Deserialize, Serialize};
use std::{
    sync::mpsc::{Receiver, RecvTimeoutError},
    time::{Duration, Instant},
};
use ureq::tls::{Certificate, RootCerts, TlsConfig, TlsProvider};
use zeroize::Zeroizing;

const CA: &[u8] = include_bytes!("../../../../server/nginx/public/rewire-ca.pem");
const CHECK: Duration = Duration::from_secs(30);
const LIFETIME: Duration = Duration::from_secs(12 * 3600);

#[derive(Deserialize, Debug, PartialEq, Eq)]
pub struct Identity {
    pub name: String,
    pub owner: bool,
}
pub enum Command {
    Login(u64, String, SecretString),
    Logout,
}
#[derive(Debug, PartialEq, Eq, Clone, Copy)]
pub enum Problem {
    Invalid,
    TooMany,
    Unavailable,
    Expired,
}
impl Problem {
    pub fn message(self) -> &'static str {
        match self {
            Self::Invalid => "用户名或密码不正确，请重试。",
            Self::TooMany => "尝试次数过多，请一分钟后再试。",
            Self::Unavailable => "无法连接登录服务，请检查网络后重试。",
            Self::Expired => "登录已失效，请重新登录。",
        }
    }
}
type Result<T> = std::result::Result<T, Problem>;
struct Web {
    client: ureq::Agent,
    origin: String,
}
struct Session {
    cookie: Zeroizing<String>,
    user: Identity,
    started: Instant,
}

impl Web {
    fn new(origin: String, pem: &[u8]) -> Result<Self> {
        let ca = Certificate::from_pem(pem).map_err(|_| Problem::Unavailable)?;
        let tls = TlsConfig::builder()
            .provider(TlsProvider::Rustls)
            .unversioned_rustls_crypto_provider(rustls::crypto::ring::default_provider().into())
            .root_certs(RootCerts::new_with_certs(&[ca]))
            .build();
        let client = ureq::Agent::config_builder()
            .tls_config(tls)
            .https_only(true)
            .proxy(None)
            .max_redirects(0)
            .http_status_as_error(false)
            .timeout_connect(Some(Duration::from_secs(3)))
            .timeout_global(Some(Duration::from_secs(8)))
            .build()
            .new_agent();
        Ok(Self { client, origin })
    }

    fn post(&self, body: &[u8], cookie: Option<&str>) -> Result<ureq::http::Response<ureq::Body>> {
        let mut req = self
            .client
            .post(format!("{}/", self.origin))
            .header("Content-Type", "application/json")
            .header("X-Rewire", "web-account")
            .header("Origin", &self.origin);
        if let Some(cookie) = cookie {
            req = req.header("Cookie", cookie);
        }
        req.send(body).map_err(|_| Problem::Unavailable)
    }

    fn login(&self, name: &str, secret: SecretString) -> Result<Session> {
        #[derive(Serialize)]
        struct Credentials<'a> {
            op: &'static str,
            name: &'a str,
            password: &'a str,
        }
        let mut body = Zeroizing::new(Vec::with_capacity(4096));
        secret
            .expose_secret(|password| {
                serde_json::to_writer(
                    &mut *body,
                    &Credentials {
                        op: "login",
                        name,
                        password,
                    },
                )
            })
            .map_err(|_| Problem::Invalid)?;
        drop(secret);
        let started = Instant::now();
        let response = self.post(&body, None)?;
        drop(body);
        match response.status().as_u16() {
            204 => (),
            400 | 401 => return Err(Problem::Invalid),
            429 => return Err(Problem::TooMany),
            _ => return Err(Problem::Unavailable),
        }
        let cookie = response
            .headers()
            .get("Set-Cookie")
            .and_then(|h| h.to_str().ok())
            .and_then(|s| s.split(';').next())
            .filter(|s| {
                s.strip_prefix("__Host-Rewire=")
                    .is_some_and(|v| v.len() == 64 && v.bytes().all(|b| b.is_ascii_hexdigit()))
            })
            .map(|s| Zeroizing::new(s.to_owned()))
            .ok_or(Problem::Unavailable)?;
        match self.identity(&cookie) {
            Ok(user) if user.name == name => Ok(Session {
                cookie,
                user,
                started,
            }),
            _ => {
                self.logout(&cookie);
                Err(Problem::Unavailable)
            }
        }
    }

    fn identity(&self, cookie: &str) -> Result<Identity> {
        let mut r = self.post(br#"{"op":"identity"}"#, Some(cookie))?;
        match r.status().as_u16() {
            200 => {
                let bytes = r
                    .body_mut()
                    .with_config()
                    .limit(2048)
                    .read_to_vec()
                    .map_err(|_| Problem::Unavailable)?;
                serde_json::from_slice(&bytes).map_err(|_| Problem::Unavailable)
            }
            401 | 403 => Err(Problem::Expired),
            _ => Err(Problem::Unavailable),
        }
    }
    fn logout(&self, cookie: &str) {
        let _ = self.post(br#"{"op":"logout"}"#, Some(cookie));
    }
}

// Only this worker owns the cookie. Replies carry an attempt number so closing a
// pending sign-in or signing out cannot let a delayed response reopen the panel.
pub fn run(rx: Receiver<Command>, notify: impl Fn(u64, Result<Identity>)) {
    let host = crate::config::ENDPOINT.split_once(':').unwrap().0;
    let web = Web::new(format!("https://{host}:47664"), CA);
    let mut session: Option<(u64, Session)> = None;
    loop {
        let cmd = if let Some((id, active)) = &session {
            match rx.recv_timeout(CHECK) {
                Ok(cmd) => cmd,
                Err(RecvTimeoutError::Disconnected) => break,
                Err(RecvTimeoutError::Timeout) => {
                    let current = web
                        .as_ref()
                        .map_err(|e| *e)
                        .and_then(|w| w.identity(&active.cookie));
                    if active.started.elapsed() >= LIFETIME
                        || current.as_ref().ok() != Some(&active.user)
                    {
                        notify(*id, Err(current.err().unwrap_or(Problem::Expired)));
                        if let Ok(web) = &web {
                            web.logout(&active.cookie)
                        }
                        session = None;
                    }
                    continue;
                }
            }
        } else {
            let Ok(cmd) = rx.recv() else { break };
            cmd
        };
        if let Some((_, active)) = session.take()
            && let Ok(w) = &web
        {
            w.logout(&active.cookie)
        }
        if let Command::Login(id, name, password) = cmd {
            match web
                .as_ref()
                .map_err(|e| *e)
                .and_then(|w| w.login(&name, password))
            {
                Ok(active) => {
                    notify(
                        id,
                        Ok(Identity {
                            name,
                            owner: active.user.owner,
                        }),
                    );
                    session = Some((id, active));
                }
                Err(error) => notify(id, Err(error)),
            }
        }
    }
    if let Some((_, active)) = session
        && let Ok(w) = &web
    {
        w.logout(&active.cookie)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn only_https_and_embedded_trust_anchor() {
        let web = Web::new("http://127.0.0.1:1".into(), CA).unwrap();
        assert_eq!(web.identity("invalid"), Err(Problem::Unavailable));
        assert!(Web::new("https://127.0.0.1".into(), b"not a certificate").is_err());
    }

    // server/test-web-users.py can launch this test against its temporary
    // loopback-only nginx, short-lived certificate and disposable accounts.
    #[test]
    #[ignore = "needs the disposable Web login service"]
    fn loopback_identity() {
        let port = std::env::var("REWIRE_TEST_PORT")
            .unwrap()
            .parse::<u16>()
            .unwrap();
        let cert = std::env::var("REWIRE_TEST_CA").unwrap();
        let origin = format!("https://127.0.0.1:{port}");
        assert_eq!(
            Web::new(origin.clone(), CA).unwrap().identity("invalid"),
            Err(Problem::Unavailable)
        );
        let w = Web::new(origin, cert.as_bytes()).unwrap();
        assert_eq!(w.identity("invalid"), Err(Problem::Expired));
        assert!(matches!(
            w.login("demo", "wrong".into()),
            Err(Problem::Invalid)
        ));
        for (name, pw, owner) in [("demo", "demo-pass", true), ("viewer", "访客登录", false)] {
            let active = w.login(name, pw.into()).unwrap();
            assert_eq!(active.user.owner, owner);
            assert_eq!(w.identity(&active.cookie).unwrap(), active.user);
            w.logout(&active.cookie);
            assert_eq!(w.identity(&active.cookie), Err(Problem::Expired));
        }
    }
}
