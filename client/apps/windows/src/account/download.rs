//! The UI can request one block at a time. The owner cookie stays on the
//! login thread and is checked by the relay again after waiting for the node.
use super::{Session, Web};
use crate::wire::projects::{DOWNLOAD_BLOCK, MAX_DOWNLOAD};
use serde::{Deserialize, Serialize};
use sha2::{Digest, Sha256};

pub(super) const EXPIRED: &str = "登录已失效，请重新登录。";
const DENIED: &str = "账号或设备没有下载权限。";
const INVALID: &str = "文件数据校验失败，请重新下载。";
const LOST: &str = "下载中断，请检查网络后重试。";

#[derive(Clone, Serialize, Deserialize)]
pub struct Request {
    pub owner: String,
    pub binding: String,
    pub project: String,
    pub parts: Vec<String>,
    pub offset: u64,
}

pub struct Block {
    pub size: u64,
    pub version: String,
    pub bytes: Vec<u8>,
}
pub type Response = Result<Block, &'static str>;

#[derive(Deserialize)]
struct Page {
    offset: u64,
    size: u64,
    version: String,
    data: String,
    digest: String,
}

impl Page {
    fn verify(self, index: u64) -> Response {
        let start = index.checked_mul(DOWNLOAD_BLOCK).ok_or(INVALID)?;
        if self.offset != index
            || self.size > MAX_DOWNLOAD
            || (index != 0 && start >= self.size)
            || self.version.len() != 64
            || !self.version.bytes().all(|b| b.is_ascii_hexdigit())
        {
            return Err(INVALID);
        }
        let expected = (self.size - start).min(DOWNLOAD_BLOCK) as usize;
        if self.data.len() != expected.div_ceil(3) * 4 {
            return Err(INVALID);
        }
        let bytes = rune_base64::STANDARD
            .decode(&self.data)
            .map_err(|_| INVALID)?;
        if bytes.len() != expected || format!("{:x}", Sha256::digest(&bytes)) != self.digest {
            return Err(INVALID);
        }
        Ok(Block {
            size: self.size,
            version: self.version,
            bytes,
        })
    }
}

impl Web {
    pub(super) fn download(&self, active: &Session, request: &Request) -> Response {
        if !active.user.owner {
            return Err(DENIED);
        }
        #[derive(Serialize)]
        struct Packet<'a> {
            op: &'static str,
            #[serde(flatten)]
            request: &'a Request,
        }
        #[derive(Deserialize)]
        struct Reply {
            ok: bool,
            binding: Option<String>,
            owner: Option<String>,
            page: Option<Page>,
            reason: Option<String>,
        }
        let body = serde_json::to_vec(&Packet {
            op: "project-download",
            request,
        })
        .map_err(|_| INVALID)?;
        let mut response = self.post(&body, Some(&active.cookie)).map_err(|_| LOST)?;
        match response.status().as_u16() {
            200 | 409 => (),
            401 => return Err(EXPIRED),
            403 => return Err(DENIED),
            _ => return Err(LOST),
        }
        let data = response
            .body_mut()
            .with_config()
            .limit(768 * 1024)
            .read_to_vec()
            .map_err(|_| LOST)?;
        let reply: Reply = serde_json::from_slice(&data).map_err(|_| INVALID)?;
        if !reply.ok {
            return Err(match reply.reason.as_deref() {
                Some("host-offline" | "reconnected" | "download-legacy") => {
                    "目标主机已离线或连接有变，请刷新后重试。"
                }
                Some("file-changed") => "远程文件已变化，请重新下载。",
                Some("file-size") => "文件过大，无法下载。",
                Some("project-missing") => "远程文件已移走，请刷新目录。",
                Some("project-denied" | "restricted") => {
                    "无法读取远程文件，请检查文件类型和访问权限。"
                }
                _ => LOST,
            });
        }
        if reply.binding.as_ref() != Some(&request.binding)
            || reply.owner.as_ref() != Some(&request.owner)
        {
            return Err(INVALID);
        }
        reply.page.ok_or(INVALID)?.verify(request.offset)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn verifies_length_position_and_hash() {
        let page = || Page {
            offset: 0,
            size: 3,
            version: "1".repeat(64),
            data: "YWJj".into(),
            digest: format!("{:x}", Sha256::digest(b"abc")),
        };
        assert_eq!(page().verify(0).unwrap().bytes, b"abc");
        assert!(page().verify(1).is_err());
        assert!(Page { size: 4, ..page() }.verify(0).is_err());
        assert!(
            Page {
                data: "YWFh".into(),
                ..page()
            }
            .verify(0)
            .is_err()
        );
        assert!(
            Page {
                offset: 1,
                ..page()
            }
            .verify(1)
            .is_err()
        );
        assert!(
            Page {
                size: MAX_DOWNLOAD + 1,
                ..page()
            }
            .verify(0)
            .is_err()
        );
    }

    #[test]
    #[ignore = "needs a disposable owner account and project node"]
    fn loopback_download() {
        let env = |key| std::env::var(key).unwrap();
        let mut q: Request = serde_json::from_str(&env("REWIRE_DOWNLOAD_PACKET")).unwrap();
        let web = Web::new(
            format!("https://127.0.0.1:{}", env("REWIRE_TEST_PORT")),
            env("REWIRE_TEST_CA").as_bytes(),
        )
        .unwrap();
        let owner = web.login("demo", "demo-pass".into()).unwrap();
        let guest = web.login("viewer", "访客登录".into()).unwrap();
        assert!(matches!(web.download(&guest, &q), Err(DENIED)));
        let mut data = vec![];
        for index in 0..3 {
            q.offset = index;
            data.extend(web.download(&owner, &q).unwrap().bytes);
        }
        let mut expected = (0..=255u8).collect::<Vec<_>>().repeat(4096);
        expected.extend([0, 255]);
        expected.reverse();
        assert_eq!(data, expected);
        web.logout(&owner.cookie);
        assert!(matches!(web.download(&owner, &q), Err(EXPIRED)));
        web.logout(&guest.cookie);
    }
}
