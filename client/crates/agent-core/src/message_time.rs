//! Format once when a history update arrives, outside the desktop render loop.
use chrono::{DateTime, Local, Utc};
use serde::{Deserialize, Deserializer};
use serde_json::Value;

#[derive(Clone, Debug, Default, PartialEq, Eq)]
pub struct MessageTime(Option<String>);

impl MessageTime {
    pub fn from_seconds(seconds: i64) -> Self {
        // Reject absent/zero stamps, milliseconds and out-of-range dates.
        if !(1..=253_402_300_799).contains(&seconds) {
            return Self::default();
        }
        Self(
            DateTime::<Utc>::from_timestamp(seconds, 0)
                .map(|t| t.with_timezone(&Local).format("%Y-%m-%d %H:%M").to_string()),
        )
    }
    pub fn from_record(row: &Value) -> Self {
        row["timestamp"]
            .as_str()
            .and_then(|s| DateTime::parse_from_rfc3339(s).ok())
            .map(|t| Self::from_seconds(t.timestamp()))
            .unwrap_or_default()
    }
    pub fn label(&self) -> Option<&str> {
        self.0.as_deref()
    }
}

// Keep old histories readable even if only one of the two clocks is present.
impl<'de> Deserialize<'de> for MessageTime {
    fn deserialize<D: Deserializer<'de>>(d: D) -> Result<Self, D::Error> {
        Ok(Value::deserialize(d)?
            .as_i64()
            .map(Self::from_seconds)
            .unwrap_or_default())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::wire::Turn;
    use serde_json::json;

    #[test]
    fn local_dates_are_unambiguous_and_old_histories_still_load() {
        let stamp = MessageTime::from_record(&json!({"timestamp":"2026-12-24T17:38:44.513+08:00"}));
        assert_eq!(stamp, MessageTime::from_seconds(1798105124));
        assert_eq!(
            stamp,
            MessageTime::from_record(&json!({"timestamp":"2026-12-24T09:38:44Z"}))
        );
        let old = json!({"question":"q", "answer":"a","state":"completed","at":1798105124});
        let legacy: Turn = serde_json::from_value(old.clone()).unwrap();
        assert_eq!(legacy.at, stamp);
        assert!(legacy.answered_at.label().is_none());
        for bad in [
            json!(null),
            json!("n/a"),
            json!(0),
            json!(-1),
            json!(1798105124000i64),
        ] {
            let mut invalid = old.clone();
            invalid["answeredAt"] = bad;
            let t: Turn = serde_json::from_value(invalid).unwrap();
            assert_eq!(t.at, stamp);
            assert!(t.answered_at.label().is_none());
        }
        assert!(
            MessageTime::from_record(&json!({"timestamp":"invalid"}))
                .label()
                .is_none()
        );
    }
}
