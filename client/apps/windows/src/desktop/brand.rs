//! 42C. The colored symbol and the neutral wordmark remain independent.
use super::*;
use std::cell::RefCell;
use std::sync::OnceLock;

const STEPS: usize = 44;
const SECONDS: f64 = 1.46;
const STRIP: &[u8] = include_bytes!("../../../../../design/generated/42c-flow.png");
static MOTION: OnceLock<Option<TrayIcon>> = OnceLock::new();

pub(super) fn animations_enabled() -> bool {
    use windows_sys::Win32::UI::WindowsAndMessaging::{
        SPI_GETCLIENTAREAANIMATION, SystemParametersInfoW,
    };
    let mut enabled = 0i32;
    // SPI_GETCLIENTAREAANIMATION writes one Win32 BOOL. Failure leaves the mark still.
    unsafe {
        SystemParametersInfoW(SPI_GETCLIENTAREAANIMATION, 0, (&raw mut enabled).cast(), 0) != 0
            && enabled != 0
    }
}

fn sheet() -> Option<&'static TrayIcon> {
    MOTION
        .get_or_init(|| {
            TrayIcon::from_png(STRIP)
                .ok()
                .filter(|a| a.width == 128 && a.height as usize == STEPS * 128)
        })
        .as_ref()
}

fn frame_at(elapsed: f64) -> usize {
    ((elapsed / SECONDS * STEPS as f64) as usize).min(STEPS)
}

pub(super) struct Mark {
    original: TrayIcon,
    lettering: rune::Shape,
    cache: RefCell<HashMap<u32, Pixels>>,
    pending: bool,
    started: Option<f64>,
    frame: usize,
}

impl Mark {
    pub(super) fn new(original: TrayIcon) -> Self {
        Self {
            original,
            // Same outlines as the design preview, in logical points. No font lookup.
            lettering: rune::Shape::new()
                .fill_path_with(
                    &rune::Path::from_svg(WORDMARK),
                    rune::FillRule::EvenOdd,
                    c(BRAND_INK),
                )
                .fill_path(&rune::Path::from_svg(WORDMARK_DOT), c(BRAND_INK)),
            cache: RefCell::new(HashMap::new()),
            pending: false,
            started: None,
            frame: STEPS,
        }
    }

    pub(super) fn stop(&mut self) {
        self.pending = false;
        self.started = None;
        if self.frame != STEPS {
            self.frame = STEPS;
            self.cache.get_mut().clear();
        }
    }

    pub(super) fn status(&mut self, previous: State, next: State) {
        let ready = |s| matches!(s, State::Ready | State::Busy);
        if !ready(next) {
            self.stop();
        } else if !ready(previous) {
            self.pending = animations_enabled();
        }
    }

    pub(super) fn poll(&mut self, now: f64, tx: &mut Tx) -> bool {
        if std::mem::take(&mut self.pending) && sheet().is_some() {
            self.started = Some(now);
        }
        let Some(start) = self.started else {
            return false;
        };
        let frame = frame_at(now - start);
        if frame < STEPS {
            tx.wake_at(start + (frame + 1) as f64 * SECONDS / STEPS as f64);
        } else {
            self.started = None;
        }
        if self.frame == frame {
            return false;
        }
        self.frame = frame;
        self.cache.get_mut().clear();
        true
    }
    pub(super) fn wordmark(&self) -> El {
        el().key("brand-wordmark")
            .label("Rewire")
            .role("img")
            .size(BRAND_WIDTH, BRAND_HEIGHT)
            .shape(self.lettering.clone())
    }
    fn raster(&self, n: u32) -> Vec<u8> {
        let src = self.original.width;
        debug_assert_eq!(src, self.original.height);
        let pixels = if self.frame < STEPS {
            let len = (4 * src * src) as usize;
            &sheet().unwrap().rgba[self.frame * len..(self.frame + 1) * len]
        } else {
            self.original.rgba.as_ref()
        };
        let src_area = src * src;
        let mut rgba = vec![0; (4 * n * n) as usize];
        for y in 0..n {
            for x in 0..n {
                // Pixel boundaries in the common grid of src * n subdivisions.
                let left = x * src;
                let top = y * src;
                let mut a = 0;
                let mut rgb = [0u32; 3];
                for j in top / n..(top + src).div_ceil(n) {
                    let h = (top + src).min((j + 1) * n) - top.max(j * n);
                    for i in left / n..(left + src).div_ceil(n) {
                        let w = (left + src).min((i + 1) * n) - left.max(i * n);
                        let p = ((j * src + i) * 4) as usize;
                        let weight = pixels[p + 3] as u32 * w * h;
                        a += weight;
                        for k in 0..3 {
                            rgb[k] += pixels[p + k] as u32 * weight;
                        }
                    }
                }
                // Filter in premultiplied space so narrow strokes never acquire dark fringes.
                if a > 0 {
                    let p = ((y * n + x) * 4) as usize;
                    for k in 0..3 {
                        rgba[p + k] = ((rgb[k] + a / 2) / a) as u8;
                    }
                    rgba[p + 3] = ((a + src_area / 2) / src_area) as u8;
                }
            }
        }
        rgba
    }
    pub(super) fn view(&self, size: f32, scale: f32) -> El {
        let n = ((size * scale).round() as u32).clamp(1, self.original.width);
        let mut cache = self.cache.borrow_mut();
        let pixels = cache
            .entry(n)
            .or_insert_with(|| Pixels::from_rgba(n, n, self.raster(n)));
        el().size(size, size).pixels_fit(pixels, SurfaceFit::Fit)
    }
}

#[cfg(test)]
#[test]
fn logo_retains_ink_and_soft_edges_at_fractional_scales() {
    let mark = Mark::new(TrayIcon::from_png(LOGO).unwrap());
    let ink = |bytes: &[u8]| {
        bytes.chunks_exact(4).map(|px| px[3] as f64).sum::<f64>() / (bytes.len() / 4) as f64
    };
    for n in [24, 30, 36, 42, 48] {
        let a = mark.raster(n);
        assert!(
            a.chunks_exact(4)
                .any(|p| p[3] > 80 && p[2] > p[0].saturating_add(50))
        );
        assert!((ink(&a) - ink(&mark.original.rgba)).abs() < 0.5);
        assert!(
            a.chunks_exact(4)
                .filter(|p| (1..255).contains(&p[3]))
                .count()
                > n as usize * 2
        );
    }
}

#[cfg(test)]
#[test]
fn connection_returns_to_the_same_contour_and_never_repeats_on_busy() {
    let mut mark = Mark::new(TrayIcon::from_png(LOGO).unwrap());
    assert!(sheet().is_some());
    assert_eq!(frame_at(0.), 0);
    assert_eq!(frame_at(0.73), 22);
    assert_eq!(frame_at(1.46), STEPS);
    let still = mark.raster(32);
    for i in 0..STEPS {
        mark.frame = i;
        let frame = mark.raster(32);
        assert!(
            frame
                .iter()
                .skip(3)
                .step_by(4)
                .eq(still.iter().skip(3).step_by(4))
        );
    }
    mark.stop();
    mark.status(State::Ready, State::Busy);
    mark.status(State::Busy, State::Ready);
    assert!(!mark.pending);
    assert_eq!(mark.raster(32), still);
}
