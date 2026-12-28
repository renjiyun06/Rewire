//! The two mirrored bundles use the same cubic curves as the Web sign-in page.
use super::*;
use rune::{Path, Shape};
use std::{
    cell::Cell,
    f32::consts::{PI, TAU},
};

const BLUE: &str = "#115ffe";
const TEAL: &str = "#0bd2be";

#[derive(Default)]
pub(super) struct Motion {
    active: Cell<bool>,
    time: f32,
    last: Option<f64>,
    angle: f32,
}
impl Motion {
    pub(super) fn poll(
        &mut self,
        now: f64,
        tx: &mut Tx,
        field: Option<&str>,
        signed_out: bool,
    ) -> bool {
        if !self.active.get() || !signed_out {
            self.last = None;
            return false;
        }
        let delta = self
            .last
            .replace(now)
            .map_or(0., |last| (now - last).clamp(0., 0.1) as f32);
        let target = match field {
            Some("login-name") => 0.61,
            Some("login-password") => 1.92,
            _ => 0.,
        };
        if field.is_some() && (self.angle - target).abs() < 0.005 {
            self.last = None;
            return false;
        }
        self.angle += (target - self.angle) * (1. - (-8. * delta).exp());
        if field.is_none() {
            self.time += delta;
        }
        tx.wake_at(now + 1. / 24.);
        true
    }
}

pub(super) fn grid(w: f32, h: f32) -> Shape {
    let mut shape = Shape::new();
    let step = 24f32.max(w / 100.).max(h / 72.);
    let mut y = step / 2.;
    while y < h {
        let mut x = step / 2.;
        while x < w {
            let d = ((x / w - 0.5) * 1.6).hypot((y / h - 0.5) * 1.3);
            if d > 0.25 {
                shape = shape.rect([x, y, 1., 1.], c(INK).alpha(((d - 0.25) * 0.21).min(0.12)));
            }
            x += step;
        }
        y += step;
    }
    shape
}

pub(super) fn wordmark() -> El {
    let scale = 104. / BRAND_WIDTH;
    let outline = |d: &str| {
        let mut path = Path::from_svg(d);
        for sub in &mut path.subpaths {
            for point in &mut sub.points {
                point[0] *= scale;
                point[1] *= scale;
            }
        }
        path
    };
    let shape = Shape::new()
        .fill_path_with(&outline(WORDMARK), rune::FillRule::EvenOdd, c(BRAND_INK))
        .fill_path(&outline(WORDMARK_DOT), c(BRAND_INK));
    el().key("login-wordmark")
        .label("Rewire")
        .role("img")
        .size(104., BRAND_HEIGHT * scale)
        .shape(shape)
}

fn dot(shape: Shape, [x, y]: [f32; 2], r: f32, ink: Color) -> Shape {
    shape.rounded_rect([x - r, y - r, 2. * r, 2. * r], r, ink)
}
fn curve(shape: Shape, path: &Path, width: f32, ink: Color) -> Shape {
    shape.stroke(path.subpaths[0].points.clone(), width, ink)
}

pub(super) fn banner(s: &Desktop, w: f32, scale: f32, animate: bool) -> El {
    let motion = &s.login.motion;
    motion.active.set(animate);
    let time = if animate { motion.time } else { 0. };
    let angle = if animate { motion.angle } else { 0. };
    let center = [w / 2., 56.];
    let radius = 51.;
    let sy = (w * 0.37).min(620.) / 480. * (1. - 0.08 * (time * PI / 6.).cos());
    let sx = (w / 2. - radius) / 726.;
    let mut shape = Shape::new();
    for dir in [1., -1.] {
        let p = |x: f32, y: f32| {
            [
                center[0] + dir * ((x - 726.) * sx - radius),
                center[1] + dir * (y - 240.) * sy,
            ]
        };
        for i in 0..=20 {
            let t = i as f32 / 20.;
            let u = (PI * t).sin();
            let middle = 267. - 62. * t + 30. * u;
            let b = 427. - 256. * t - 39. * u;
            let path = Path::new()
                .move_to(p(-40., 112. + 342. * t))
                .cubic_to(
                    p(152., 26. + 176. * t - 76. * u),
                    p(186., b),
                    p(378., middle),
                )
                .cubic_to(p(570., 2. * middle - b), p(614., 240.), p(726., 240.));
            shape = curve(shape, &path, 0.9, c("#298ef4").alpha(0.21));
            if i == 3 || i == 16 {
                let (speed, offset, light) = if i == 3 {
                    (4.8, 0.25, BLUE)
                } else {
                    (5.6, 0.56, TEAL)
                };
                let phase = (time / speed + offset).fract();
                let pos = phase * phase * (3. - 2. * phase);
                if let Some(hit) = path.sample_at(path.length() * pos) {
                    let fade = (phase * PI).sin();
                    shape = dot(shape, hit.point, 5.5, c(light).alpha(fade * 0.18));
                    shape = dot(shape, hit.point, 2., c(light).alpha(fade));
                }
            }
        }
    }
    shape = curve(shape, &Path::arc(center, radius, 0., TAU), 1., c("#dce8f5"));
    for i in 0..48 {
        let a = TAU * (i as f32) / 48. + angle;
        shape = dot(
            shape,
            [center[0] + 56. * a.cos(), center[1] + 56. * a.sin()],
            0.65,
            c("#b5cce4"),
        );
    }
    for a in [0., PI] {
        shape = curve(
            shape,
            &Path::arc(center, radius, angle + a + 0.55, angle + a + 0.98),
            1.,
            c(BLUE),
        );
        shape = curve(
            shape,
            &Path::arc(center, radius, angle + a + 2.2, angle + a + 2.4),
            1.,
            c(TEAL),
        );
        let end = [center[0] + radius * a.cos(), center[1]];
        shape = dot(dot(shape, end, 3., c(BLUE)), end, 1.8, c(WHITE));
    }
    row()
        .key("login-brand")
        .w_full()
        .h(112.)
        .center()
        .shape(shape)
        .child(s.logo.view(68., scale))
}
