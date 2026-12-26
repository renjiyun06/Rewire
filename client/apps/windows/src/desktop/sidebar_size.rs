//! The preferred width belongs to this desktop, independent of the agent
//! registration. A smaller window temporarily constrains it without saving.
use super::*;
use rune::{Cursor, Drag, Phase};
use std::{
    fs,
    path::{Path, PathBuf},
};

const MIN: f32 = 168.;
const MAX: f32 = 480.;
const MAIN_MIN: f32 = 496.;
const HIT: f32 = 8.;

pub(super) struct Width {
    preferred: f32,
    preview: Option<f32>,
    file: Option<PathBuf>,
}

impl Default for Width {
    fn default() -> Self {
        Self {
            preferred: SIDEBAR_WIDTH,
            preview: None,
            file: None,
        }
    }
}

impl Width {
    pub(super) fn load(dir: &Path) -> Self {
        let file = dir.join("sidebar-width.txt");
        let preferred = fs::read_to_string(&file)
            .ok()
            .and_then(|v| v.trim().parse::<u16>().ok())
            .map(f32::from)
            .filter(|n| (MIN..=MAX).contains(n))
            .unwrap_or(SIDEBAR_WIDTH);
        Self {
            preferred,
            preview: None,
            file: Some(file),
        }
    }

    fn constrain(width: f32, window: f32) -> f32 {
        width
            .round()
            .clamp(MIN, (window - MAIN_MIN).floor().clamp(MIN, MAX))
    }

    pub(super) fn visible(&self, window: f32) -> f32 {
        Self::constrain(self.preview.unwrap_or(self.preferred), window)
    }

    fn commit(&mut self, width: f32) {
        self.preferred = width;
        if let Some(path) = &self.file {
            let tmp = path.with_extension("new");
            if fs::write(&tmp, width.to_string())
                .and_then(|_| fs::rename(&tmp, path))
                .is_err()
            {
                // Width preferences are optional. A failed save must not
                // disconnect the worker or interfere with message delivery.
                eprintln!("Could not remember sidebar width");
            }
        }
    }

    fn drag(&mut self, d: &mut Drag, window: f32) {
        match d.phase {
            Phase::Down => {
                self.preview = None;
                d.data = self.visible(window);
            }
            Phase::Move => self.preview = Some(Self::constrain(d.data + d.dx, window)),
            Phase::Up => {
                self.preview = None;
                if d.cancelled {
                    return;
                }
                if d.clicks == 2 && d.dx.abs() < 3. && d.dy.abs() < 3. {
                    self.commit(SIDEBAR_WIDTH);
                } else if d.dx.abs() >= 1. {
                    self.commit(Self::constrain(d.data + d.dx, window));
                }
            }
        }
    }
}

// Keep the separator transparent. Only the system resize cursor and the
// moving boundary give feedback. The label is for accessibility.
pub(super) fn handle(width: f32, window: f32) -> El {
    el().key("sidebar-handle")
        .pin(Some(width - HIT / 2.), Some(0.), None, Some(0.))
        .w(HIT)
        .cursor(Cursor::ResizeEw)
        .role("separator")
        .label("调整侧边栏宽度")
        .on_drag(move |s: &mut Desktop, d: &mut Drag, _: &mut Tx| s.sidebar_size.drag(d, window))
}
