//! One-to-one messages use the account cookie and the same HTTPS API as the Web UI.
//! No model turn or agent command is created, even on the owner's machine.
use super::{Session, Web};
use serde::{Deserialize, Serialize, de::DeserializeOwned};

#[derive(Deserialize, Default)]
pub struct Inbox {
    pub revision: String,
    pub threads: Vec<Thread>,
    pub contacts: Vec<String>,
    pub writable: bool,
}
#[derive(Deserialize)]
pub struct Thread {
    pub id: String,
    pub peer: String,
    pub subject: String,
    pub count: u64,
    pub unread: u64,
}
impl Thread {
    pub fn caption(&self) -> &str {
        if self.subject.is_empty() {
            &self.peer
        } else {
            &self.subject
        }
    }
}
#[derive(Deserialize)]
pub struct History {
    pub messages: Vec<Line>,
    pub count: u64,
}
#[derive(Deserialize)]
pub struct Line {
    pub number: u64,
    pub author: String,
    pub text: String,
    pub time: i64,
}
#[derive(Serialize, Clone)]
#[serde(tag = "op", rename_all = "lowercase")]
pub enum Query {
    // The account worker owns the only authenticated transport. These
    // acknowledgements never enter private chat history or node messages.
    Overview {
        seen: Vec<String>,
        check: Vec<(String, String)>,
    },
    List {
        revision: String,
    },
    History {
        id: String,
        #[serde(skip_serializing_if = "Option::is_none")]
        after: Option<u64>,
        #[serde(skip_serializing_if = "Option::is_none")]
        before: Option<u64>,
    },
    Read {
        id: String,
        through: u64,
    },
    Create {
        peer: String,
        subject: String,
        request: String,
    },
    Send {
        id: String,
        text: String,
        request: String,
    },
}
#[derive(Deserialize, Clone, Debug, PartialEq, Eq)]
pub struct ResultNote {
    pub id: String,
    pub at: i64,
    pub failed: bool,
}

#[derive(Deserialize, Default)]
pub struct Overview {
    pub unread: std::collections::HashMap<String, Vec<ResultNote>>,
    pub confirmed: Vec<String>,
}

pub enum Reply {
    Overview(Overview),
    Inbox(Inbox),
    Messages(History),
    Written(String),
    NoChange,
}
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Error {
    Expired,
    ReadOnly,
    Gone,
    Conflict,
    Invalid,
    Network,
}
impl Error {
    pub fn message(self) -> &'static str {
        match self {
            Self::Expired => "登录已失效，请重新登录。",
            Self::ReadOnly => "当前设备只有查看权限。",
            Self::Gone => "该聊天已不可用。",
            Self::Conflict => "内容已发生变化，请重新确认。",
            Self::Invalid => "请检查填写的内容。",
            Self::Network => "聊天连接中断，正在重试…",
        }
    }
}
pub type Outcome = Result<Reply, Error>;

fn decode<T: DeserializeOwned>(bytes: &[u8]) -> Result<T, Error> {
    serde_json::from_slice(bytes).map_err(|_| Error::Network)
}
impl Web {
    pub(super) fn chat(&self, active: &Session, query: &Query) -> Outcome {
        #[derive(Serialize)]
        struct Packet<'a> {
            account: &'a str,
            #[serde(flatten)]
            query: &'a Query,
        }
        #[derive(Deserialize)]
        struct Receipt {
            id: String,
        }
        let body = serde_json::to_vec(&Packet {
            account: &active.user.name,
            query,
        })
        .map_err(|_| Error::Invalid)?;
        let api = if matches!(query, Query::Overview { .. }) {
            if !active.user.owner {
                return Err(Error::ReadOnly);
            }
            "web-account"
        } else {
            "web-chats"
        };
        let mut r = self
            .request(api, &body, Some(&active.cookie))
            .map_err(|_| Error::Network)?;
        match r.status().as_u16() {
            204 if matches!(query, Query::List { .. } | Query::Read { .. }) => {
                return Ok(Reply::NoChange);
            }
            200 => (),
            401 => return Err(Error::Expired),
            403 => return Err(Error::ReadOnly),
            404 => return Err(Error::Gone),
            409 => return Err(Error::Conflict),
            400 | 413 => return Err(Error::Invalid),
            _ => return Err(Error::Network),
        }
        let body = r
            .body_mut()
            .with_config()
            .limit(4 * 1024 * 1024)
            .read_to_vec()
            .map_err(|_| Error::Network)?;
        Ok(match query {
            Query::Overview { .. } => Reply::Overview(decode(&body)?),
            Query::List { .. } => Reply::Inbox(decode(&body)?),
            Query::History { .. } => Reply::Messages(decode(&body)?),
            Query::Create { .. } | Query::Send { .. } => {
                Reply::Written(decode::<Receipt>(&body)?.id)
            }
            Query::Read { .. } => return Err(Error::Network),
        })
    }
}
