//! Two fixed 0–100% axes. A short series is right-aligned and missing samples
//! break the line. Pixel buffers are memoized until the data or DPI changes.
use super::*;

const PAD: f32 = 3.5;

fn plot(values: &[Option<u8>], (width, height): (f32, f32), w: u32, h: u32) -> Pixels {
    let mut pixels = vec![255; (w * h * 4) as usize];
    let color = c(BASE_GRAPHITE).premul_srgb(1.);
    let step = (width - 2. * PAD) / (POINTS - 1) as f32;
    let points: Vec<_> = values
        .iter()
        .enumerate()
        .filter_map(|(i, v)| {
            let x = PAD + (POINTS - values.len() + i) as f32 * step;
            Some((i, x, PAD + (height - 2. * PAD) * (1. - (*v)? as f32 / 100.)))
        })
        .collect();
    let mut paint = |i: u32, j: u32, alpha: f32, src: [f32; 4]| {
        let k = ((j * w + i) * 4) as usize;
        for ch in 0..3 {
            let old = pixels[k + ch] as f32;
            pixels[k + ch] = (old + alpha * (255. * src[ch] - old)).round() as u8;
        }
    };
    let sx = w as f32 / width;
    let sy = h as f32 / height;
    let grid = c(LINE).premul_srgb(1.);
    for n in 0..=4 {
        let j = ((PAD + n as f32 * (height - 2. * PAD) / 4.) * sy) as u32;
        for i in 0..w {
            if n == 4 || (i as f32 / sx) % 5. < 2.5 {
                paint(i, j, 1., grid);
            }
        }
    }
    for pair in points.windows(2) {
        let [(a, x0, y0), (b, x1, y1)] = [pair[0], pair[1]];
        if b != a + 1 {
            continue;
        }
        let dx = x1 - x0;
        let dy = y1 - y0;
        for i in ((x0 - 2.) * sx) as u32..(((x1 + 2.) * sx).ceil() as u32).min(w) {
            let x = (i as f32 + 0.5) / sx;
            let y_line = y0 + dy * (x - x0) / dx;
            for j in 0..h {
                let y = (j as f32 + 0.5) / sy;
                if (x0..x1).contains(&x) && y >= y_line && y <= height - PAD {
                    paint(i, j, 0.12, color);
                }
                let t = (((x - x0) * dx + (y - y0) * dy) / (dx * dx + dy * dy)).clamp(0., 1.);
                let d = (x - x0 - t * dx).hypot(y - y0 - t * dy);
                if d < 1.5 {
                    paint(i, j, ((0.95 - d) * sx + 0.5).clamp(0., 1.), color);
                }
            }
        }
    }
    for &(n, x, y) in &points {
        let last = n + 1 == values.len();
        if !last && values.get(n + 1).is_some_and(Option::is_some) {
            continue;
        }
        let radius = if last { 2.9 } else { 1.3 };
        for i in ((x - 3.5) * sx) as u32..(((x + 3.5) * sx).ceil() as u32).min(w) {
            for j in ((y - 3.5) * sy) as u32..(((y + 3.5) * sy).ceil() as u32).min(h) {
                let d = ((i as f32 + 0.5) / sx - x).hypot((j as f32 + 0.5) / sy - y);
                paint(i, j, ((radius - d) * sx + 0.5).clamp(0., 1.), color);
            }
        }
    }
    Pixels::from_rgba(w, h, pixels)
}

pub(super) fn chart(
    id: &'static str,
    title: &str,
    values: Vec<Option<u8>>,
    bytes: Option<Space>,
    (width, height): (f32, f32),
    scale: f32,
) -> El {
    let percent = values.last().copied().flatten();
    let figure = percent.map_or_else(|| "—".into(), |n| format!("{n}%"));
    let mut heading = row()
        .items_center()
        .gap(SPACE_XS)
        .w_full()
        .child(label(title, TYPE_UI, WEIGHT_SELECTED, INK))
        .child(space());
    if let Some(bytes) = bytes {
        heading = heading.child(
            label(capacity(bytes), TYPE_NOTE, WEIGHT_NOTE, QUIET)
                .min_w(0.)
                .shrink()
                .max_lines(1),
        );
    }
    let w = ((width * scale).round() as u32).clamp(1, 1200);
    let h = ((height * scale).round() as u32).clamp(1, 400);
    col()
        .key(format!("{id}-column"))
        .w(width)
        .gap(SPACE_XS)
        .child(heading.child(label(&figure, TYPE_TITLE, WEIGHT_TITLE, INK)))
        .child(rune::memo(
            id,
            (w, h, width.to_bits(), height.to_bits(), &values),
            || {
                let pixels = plot(&values, (width, height), w, h);
                el().key(id)
                    .size(width, height)
                    .label(format!("{title} 占用 {figure}"))
                    .pixels(&pixels)
            },
        ))
}
