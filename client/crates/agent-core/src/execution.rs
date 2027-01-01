//! Session settings are independent of the Windows profile and the chat transcript.
use anyhow::{Result, ensure};
use serde::{Deserialize, Serialize};
use serde_json::{Value, json};

/// A missing discriminator is the original Codex wire format.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "lowercase")]
pub enum Executor {
    #[default]
    Codex,
    Pi,
    OpenCode,
}
impl Executor {
    fn codex(&self) -> bool {
        *self == Self::Codex
    }
    pub fn name(self) -> &'static str {
        match self {
            Self::Codex => "Codex",
            Self::Pi => "Pi",
            Self::OpenCode => "OpenCode",
        }
    }
}

#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Settings {
    #[serde(default, skip_serializing_if = "Executor::codex")]
    pub executor: Executor,
    pub model: String,
    pub effort: String,
    pub fast: bool,
}
impl Default for Settings {
    fn default() -> Self {
        Self {
            executor: Executor::Codex,
            model: "gpt-6.3-astra".into(),
            effort: "high".into(),
            fast: false,
        }
    }
}
#[derive(Clone, Debug, PartialEq, Eq, Serialize, Deserialize)]
pub struct Model {
    #[serde(default, skip_serializing_if = "Executor::codex")]
    pub executor: Executor,
    pub id: String,
    pub efforts: Vec<String>,
    pub fast: bool,
}
#[derive(Clone, Debug, PartialEq, Eq, Deserialize)]
pub struct Profile {
    pub current: Settings,
    pub serial: u64,
    pub options: Vec<Model>,
}

fn token(s: &str, max: usize) -> bool {
    !s.is_empty()
        && s.len() <= max
        && s.bytes()
            .all(|b| b.is_ascii_alphanumeric() || b"._-".contains(&b))
}

impl Model {
    pub fn parse(raw: &Value) -> Option<Self> {
        if raw["hidden"] == true {
            return None;
        }
        let id = raw["model"].as_str()?.to_owned();
        if !token(&id, 96) {
            return None;
        }
        let mut efforts = Vec::new();
        for e in raw["supportedReasoningEfforts"].as_array()? {
            if let Some(name) = e["reasoningEffort"].as_str().filter(|s| token(s, 32)) {
                if !efforts.iter().any(|s| s == name) {
                    efforts.push(name.to_owned());
                }
            }
        }
        if efforts.is_empty() || efforts.len() > 24 {
            return None;
        }
        let fast = raw["serviceTiers"]
            .as_array()
            .is_some_and(|tiers| tiers.iter().any(|t| t["id"] == "priority"))
            || raw["additionalSpeedTiers"]
                .as_array()
                .is_some_and(|tiers| tiers.iter().any(|t| t == "fast"));
        Some(Self {
            executor: Executor::Codex,
            id,
            efforts,
            fast,
        })
    }
    pub fn permits(&self, s: &Settings) -> bool {
        self.executor == s.executor
            && self.id == s.model
            && self.efforts.contains(&s.effort)
            && (!s.fast || self.fast)
    }
}
impl Settings {
    pub fn tier(&self) -> &'static str {
        if self.fast { "priority" } else { "default" }
    }
    pub fn select(&mut self, model: &Model) {
        self.executor = model.executor;
        self.model.clone_from(&model.id);
        if !model.efforts.contains(&self.effort) {
            self.effort = model
                .efforts
                .iter()
                .find(|&e| e == "high")
                .or_else(|| model.efforts.first())
                .cloned()
                .unwrap_or_default();
        }
        self.fast &= model.fast;
    }
    pub fn validate(&self, options: &[Model]) -> Result<()> {
        ensure!(
            options.iter().any(|m| m.permits(self)),
            "目标代理不支持当前配置，请在会话设置中重新选择模型、思考强度或 Fast"
        );
        Ok(())
    }
    // Reapply on every resume. An omitted tier would inherit the old thread or user default.
    pub fn thread(&self, cwd: &std::path::Path) -> Value {
        json!({"cwd":cwd,"approvalPolicy":"never","sandbox":"danger-full-access",
            "model":self.model,"serviceTier":self.tier(),
            "config":{"model_reasoning_effort":self.effort}})
    }
    pub fn check_reply(&self, response: &Value) -> Result<()> {
        ensure!(
            response["approvalPolicy"] == "never"
                && response["sandbox"]["type"] == "dangerFullAccess",
            "本机 Codex 未允许免审批的完整访问，未开始执行"
        );
        ensure!(
            response["model"] == self.model
                && response["reasoningEffort"] == self.effort
                && response["serviceTier"] == self.tier(),
            "Codex 未采用会话所选的模型、思考强度或 Fast，未开始执行"
        );
        Ok(())
    }
    pub fn turn(&self, thread: &str, prompt: &str) -> Value {
        json!({"threadId":thread,"model":self.model,"effort":self.effort,"serviceTier":self.tier(),
            "approvalPolicy":"never","sandboxPolicy":{"type":"dangerFullAccess"},
            "input":[{"type":"text","text":prompt}]})
    }
}
#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn defaults_and_explicit_standard_speed() {
        let s = Settings::default();
        assert_eq!(
            s.thread(std::path::Path::new("."))["config"]["model_reasoning_effort"],
            "high"
        );
        let turn = s.turn("t", "msg");
        assert_eq!(turn["serviceTier"], "default");
        assert_eq!(turn["model"], "gpt-6.3-astra");
        assert_eq!(turn["sandboxPolicy"]["type"], "dangerFullAccess");
        assert_eq!(turn["approvalPolicy"], "never");
        let mut reply = json!({"model":"gpt-6.3-astra","reasoningEffort":"high","serviceTier":"default","approvalPolicy":"never","sandbox":{"type":"dangerFullAccess"}});
        s.check_reply(&reply).unwrap();
        reply["serviceTier"] = json!("priority");
        assert!(s.check_reply(&reply).is_err());
        reply["serviceTier"] = json!("default");
        reply["sandbox"] = json!({"type":"readOnly"});
        assert!(s.check_reply(&reply).is_err());
        assert!(
            serde_json::from_value::<Settings>(
                json!({"model":"m","effort":"high","fast":true,"sandbox":"x"})
            )
            .is_err()
        );
    }
    #[test]
    fn options_are_model_specific() {
        let mut raw = json!({"model":"m","supportedReasoningEfforts":[{"reasoningEffort":"low"}],"serviceTiers":[{"id":"ultrafast"}]});
        let m = Model::parse(&raw).unwrap();
        let mut s = Settings {
            fast: true,
            ..Default::default()
        };
        assert!(s.validate(std::slice::from_ref(&m)).is_err());
        s.select(&m);
        assert_eq!(s.effort, "low");
        assert!(!s.fast);
        s.fast = true;
        assert!(s.validate(&[m]).is_err());
        raw["serviceTiers"][0]["id"] = json!("priority");
        assert!(s.validate(&[Model::parse(&raw).unwrap()]).is_ok());
        raw["hidden"] = json!(true);
        assert!(Model::parse(&raw).is_none());
    }
}
