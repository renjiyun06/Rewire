//! Only the producing turn's committed resource IDs are actionable. Fetch
//! visible thumbnails one at a time and discard pending work on selection.
use super::*;
use crate::wire::ReplyFile;
use rune::{Image, ImageCache, ImageLimits, image::raster_rgba_contain};
use std::{collections::VecDeque, sync::mpsc, time::Duration};

const MAX_FILE: usize = 8 * 1024 * 1024;
const MAX_PREVIEW: usize = 1024 * 1024;

#[derive(Default)]
pub(super) struct State {
    queue: VecDeque<ReplyFile>,
    cache: VecDeque<(String, Option<Image>)>,
    active: Option<Pending>,
    viewer: Option<Viewer>,
}
struct Pending {
    id: String,
    original: bool,
    receiver: mpsc::Receiver<Option<Image>>,
}
struct Viewer {
    file: ReplyFile,
    picture: Option<Image>,
    failed: bool,
    actual: bool,
}

fn valid(file: &ReplyFile) -> bool {
    (1..=MAX_FILE).contains(&file.size)
        && uuid::Uuid::parse_str(&file.id).is_ok_and(|id| id.to_string() == file.id)
        && !file.name.is_empty()
        && !file.name.starts_with('.')
        && !file.name.ends_with(['.', ' '])
        && !file
            .name
            .contains(['/', '\\', ':', '*', '?', '"', '<', '>', '|'])
        && !file.name.chars().any(char::is_control)
}
fn picture(file: &ReplyFile) -> bool {
    (1..=MAX_PREVIEW).contains(&file.preview_size)
        && matches!(
            file.mime.as_str(),
            "image/png" | "image/jpeg" | "image/webp"
        )
}
pub(super) fn target<'a>(files: &'a [ReplyFile], url: &str) -> Option<&'a ReplyFile> {
    let id = url.strip_prefix("rewire://asset/")?;
    files.iter().find(|f| f.id == id && valid(f))
}

impl State {
    pub(super) fn viewing(&self) -> bool {
        self.viewer.is_some()
    }
    pub(super) fn thumbnail(&self, id: &str) -> Option<Image> {
        self.cache.iter().find(|(key, _)| key == id)?.1.clone()
    }
    fn visible(&mut self, files: &[ReplyFile], on: bool) {
        for file in files.iter().filter(|f| valid(f) && picture(f)) {
            self.queue.retain(|f| f.id != file.id);
            if on
                && !self.cache.iter().any(|(id, _)| id == &file.id)
                && !self
                    .active
                    .as_ref()
                    .is_some_and(|p| p.id == file.id && !p.original)
            {
                self.queue.push_back(file.clone());
            }
        }
    }
}

pub(super) fn decode(bytes: &[u8], original: bool) -> Option<Image> {
    let (w, h, limit) = if original {
        // Preserve the published pixel dimensions for the 1:1 view.
        (8192, 8192, MAX_FILE)
    } else {
        (560, 400, MAX_PREVIEW)
    };
    let limits = ImageLimits::new()
        .with_max_encoded_bytes(limit as u64)
        .with_max_source_side(w)
        .with_max_source_pixels(if original { 24_000_000 } else { 560 * 400 })
        .with_max_source_alloc(96_000_000);
    let (width, height, rgba) = raster_rgba_contain(bytes, w, h, limits).ok()?;
    let cache = ImageCache::new(Arc::new(|| {}));
    let image = cache.rgba(width, height, rgba);
    // This is the download thread, never the UI thread.
    image.wait().ok()?;
    Some(image)
}

fn start(s: &Desktop, file: &ReplyFile, original: bool) -> Option<Pending> {
    let client = s.ctl.media_client()?;
    let session = s.selected.clone();
    let (asset, size) = if original {
        (file.id.clone(), file.size)
    } else {
        (format!("{}-thumb", file.id), file.preview_size)
    };
    let (sender, receiver) = mpsc::sync_channel(1);
    thread::Builder::new()
        .name("rewire-picture".into())
        .spawn(move || {
            let result = client
                .media(&session, &asset, size)
                .ok()
                .and_then(|b| decode(&b, original));
            let _ = sender.send(result);
        })
        .ok()?;
    Some(Pending {
        id: file.id.clone(),
        original,
        receiver,
    })
}

pub(super) fn poll(s: &mut Desktop, tx: &mut Tx) -> bool {
    let mut changed = false;
    if let Some(task) = &s.files.active {
        let image = match task.receiver.try_recv() {
            Ok(img) => img,
            Err(mpsc::TryRecvError::Disconnected) => None,
            Err(mpsc::TryRecvError::Empty) => {
                tx.wake_after(Duration::from_millis(60));
                return false;
            }
        };
        if task.original {
            if let Some(v) = &mut s.files.viewer
                && v.file.id == task.id
            {
                v.failed = image.is_none();
                v.picture = image;
            }
        } else {
            if s.files.cache.len() >= 32 {
                s.files.cache.pop_front();
            }
            s.files.cache.push_back((task.id.clone(), image));
        }
        s.files.active = None;
        changed = true;
    }
    if let Some(v) = &s.files.viewer
        && v.picture.is_none()
        && !v.failed
    {
        s.files.active = start(s, &v.file, true);
        if s.files.active.is_none() {
            s.files.viewer.as_mut().unwrap().failed = true;
            return true;
        }
    } else if let Some(file) = s.files.queue.front() {
        s.files.active = start(s, file, false);
        if s.files.active.is_some() {
            s.files.queue.pop_front();
        }
    }
    if s.files.active.is_some() {
        tx.wake_after(Duration::from_millis(60));
    }
    changed
}

pub(super) fn activate(s: &mut Desktop, tx: &mut Tx, file: &ReplyFile, enlarge: bool) {
    if !valid(file)
        || !s
            .turns
            .iter()
            .any(|t| t.state == "completed" && t.reply_files.contains(file))
    {
        return;
    }
    if enlarge && picture(file) {
        s.files.viewer = Some(Viewer {
            file: file.clone(),
            picture: None,
            failed: false,
            actual: false,
        });
        tx.wake_after(Duration::ZERO);
    } else {
        composer::open_part(s, tx, &file.id, &file.name, file.size, false);
    }
}

pub(super) fn body(s: &Desktop, key: &str, turn: &Turn) -> El {
    let files = turn.reply_files.clone();
    col()
        .key(format!("attachments-{key}"))
        .w_full()
        .min_w(0.)
        .child(markdown::with_files(key, &turn.answer, &files, &s.files))
        .on_visible(move |s: &mut Desktop, on, tx| {
            s.files.visible(&files, on);
            if on {
                tx.wake_after(Duration::ZERO);
            }
        })
}

const PAD: f32 = SPACE_MD;
const HEADER: f32 = 64.;
const STAGE: &str = "picture-stage";

// Keep the same frame when switching between fit and full resolution.
// A thumbnail predicts the aspect ratio, but never limits the original's size.
struct Layout {
    width: f32,
    height: f32,
    fit: (f32, f32),
}

impl Layout {
    fn new((w, h): (f32, f32), original: Option<[u32; 2]>, thumb: Option<[u32; 2]>) -> Self {
        let max_w = (0.78 * w).min(840.);
        let max_h = (0.78 * h).min(800.);
        let [iw, ih] = original.or(thumb).unwrap_or([3, 2]).map(|n| n as f32);
        let scale = ((max_w - PAD * 2.) / iw)
            .min((max_h - HEADER - PAD) / ih)
            .min(if original.is_some() {
                1.
            } else {
                f32::INFINITY
            });
        let fit = (iw * scale, ih * scale);
        Self {
            width: (fit.0 + 2. * PAD).max(404.).min(max_w),
            height: (fit.1 + HEADER + PAD).max(240.).min(max_h),
            fit,
        }
    }

    fn viewport(&self) -> (f32, f32) {
        (self.width - 2. * PAD, self.height - HEADER - PAD)
    }
}

fn zoom(s: &mut Desktop, tx: &mut Tx, viewport: (f32, f32), point: (f32, f32)) {
    let Some(v) = &mut s.files.viewer else { return };
    let Some([w, h]) = v.picture.as_ref().and_then(Image::size) else {
        return;
    };
    v.actual = !v.actual;
    let (x, y) = if v.actual {
        (
            point.0 * w as f32 - viewport.0 / 2.,
            point.1 * h as f32 - viewport.1 / 2.,
        )
    } else {
        (0., 0.)
    };
    tx.scroll_to_instant(STAGE, x.max(0.), y.max(0.));
}

fn stage(viewer: &Viewer, thumb: Option<Image>, layout: &Layout) -> El {
    let (w, h) = layout.viewport();
    let stage = col()
        .key(STAGE)
        .size(w, h)
        .fill(c(SIDEBAR))
        .radius(10.)
        .clip_rounded(10.);
    if let Some(img) = &viewer.picture {
        let (iw, ih) = if viewer.actual
            && let Some([x, y]) = img.size()
        {
            (x as f32, y as f32)
        } else {
            layout.fit
        };
        let photo = el()
            .key("picture-image")
            .size(iw, ih)
            .pixels_fit(img.pixels(), SurfaceFit::Fit)
            .role("button")
            .label(viewer.zoom_label())
            .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                let point = tx
                    .press_point()
                    .map_or((0.5, 0.5), |p| (p.x / iw, p.y / ih));
                zoom(s, tx, (w, h), point)
            });
        // Center independently on the axes that fit. Overflow starts at zero.
        stage
            .scroll_xy()
            .child(col().size(iw.max(w), ih.max(h)).center().child(photo))
    } else if viewer.failed {
        stage.center().child(label(
            "暂时无法显示图片，可保存原图后查看。",
            TYPE_UI,
            WEIGHT_BODY,
            SUB,
        ))
    } else {
        let mut stage = stage.center();
        if let Some(img) = thumb {
            stage = stage.pixels_fit(img.pixels(), SurfaceFit::Fit);
        }
        stage.child(
            col()
                .size(36., 36.)
                .center()
                .radius(18.)
                .fill(c(WHITE))
                .shadow(2., 8., Color::BLACK.alpha(0.12))
                .label("正在读取原图")
                .child(spinner(18., SUB)),
        )
    }
}

impl Viewer {
    fn zoom_label(&self) -> &'static str {
        if self.actual {
            "适应窗口"
        } else {
            "原始大小"
        }
    }

    fn details(&self) -> String {
        let n = self.file.size;
        let size = if n < 1024 {
            format!("{n} B")
        } else if n < 1024 * 1024 {
            format!("{} KB", n.div_ceil(1024))
        } else {
            format!("{} MB", (n as f64 * 100. / 1048576.).round() / 100.)
        };
        match self.picture.as_ref().and_then(Image::size) {
            Some([w, h]) => format!("{w} × {h}  ·  {size}"),
            None => size,
        }
    }
}

fn close(s: &mut Desktop) {
    s.files.viewer = None;
}

fn toolbar(viewer: &Viewer, viewport: (f32, f32)) -> El {
    let file = viewer.file.clone();
    let info = col()
        .min_w(0.)
        .grow(1.)
        .shrink()
        .child(
            label(&file.name, TYPE_BODY, FONT_STRONG, INK)
                .w_full()
                .max_lines(1)
                .help(&file.name),
        )
        .child(
            label(viewer.details(), TYPE_NOTE, WEIGHT_NOTE, QUIET)
                .w_full()
                .max_lines(1),
        );
    let control = |key: &str, title: &str| {
        row()
            .key(key.to_string())
            .role("button")
            .label(title.to_string())
            .h(34.)
            .center()
            .radius(RADIUS_FIELD)
            .hover(c(COLOR_HOVER))
    };
    let caption = viewer.zoom_label();
    let toggle = control("zoom-picture", caption)
        .px(SPACE_SM)
        .child(label(caption, TYPE_UI, WEIGHT_UI, SUB));
    let toggle = if viewer.picture.is_some() {
        toggle.on_press(move |s: &mut Desktop, tx: &mut Tx| zoom(s, tx, viewport, (0.5, 0.5)))
    } else {
        toggle.aria_disabled(true).opacity(0.48)
    };
    let save = control("save-original", "保存原图")
        .px(SPACE_MD)
        .gap(6.)
        .fill(c(ACTION))
        .hover(c(COLOR_ACTION_HOVER))
        .child(icon(&DOWNLOAD, CONTROL_ICON).color(c(WHITE)))
        .child(label("保存原图", TYPE_UI, WEIGHT_CONTROL, WHITE));
    let save = if viewer.picture.is_some() || viewer.failed {
        save.on_press(move |s: &mut Desktop, tx: &mut Tx| {
            close(s);
            activate(s, tx, &file, false)
        })
    } else {
        save.aria_disabled(true).opacity(0.48)
    };
    row()
        .size(viewport.0, HEADER)
        .items_center()
        .pl(SPACE_SM)
        .gap(SPACE_SM)
        .child(info)
        .child(toggle)
        .child(save)
        .child(
            control("close-picture", "关闭")
                .w(34.)
                .radius(17.)
                .help("关闭")
                .child(icon(&CLOSE, 19.).color(c(SUB)))
                .on_press(close),
        )
}

pub(super) fn dialog(s: &Desktop, window: (f32, f32)) -> Option<El> {
    let viewer = s.files.viewer.as_ref()?;
    let thumb = s.files.thumbnail(&viewer.file.id);
    let layout = Layout::new(
        window,
        viewer.picture.as_ref().and_then(Image::size),
        thumb.as_ref().and_then(Image::size),
    );
    let panel = col()
        .key("picture-viewer")
        .size(layout.width, layout.height)
        .items_center()
        .fill(c(WHITE))
        .radius(18.)
        .shadow(12., 36., Color::BLACK.alpha(0.16))
        .on_background_press(|_: &mut Desktop| {})
        .child(toolbar(viewer, layout.viewport()))
        .child(stage(viewer, thumb, &layout))
        // Draw above the image so white screenshots have a visible edge too.
        .child(
            el().pin(Some(PAD), Some(HEADER), Some(PAD), Some(PAD))
                .radius(10.)
                .border(CONTROL_STROKE, Color::BLACK.alpha(0.07)),
        );
    Some(
        col()
            .key("picture-overlay")
            .role("dialog")
            .label(format!("图片预览 · {}", viewer.file.name))
            .pin(Some(0.), Some(0.), Some(0.), Some(0.))
            .center()
            .backdrop_blur(3.)
            .fill(c(INK).alpha(0.34))
            .modal(false, close)
            .on_background_press(close)
            .child(panel),
    )
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::desktop::tests::{
        caption_tests::{key, press, settle},
        fixture, update,
    };
    use rune::{Env, Key, Runtime};

    fn rect(rt: &Runtime<Desktop>, id: &str) -> [f32; 4] {
        rt.elements()
            .iter()
            .find(|e| e.key.as_deref() == Some(id))
            .unwrap_or_else(|| panic!("missing {id}"))
            .rect
    }

    fn viewer_with(img: Image) -> Viewer {
        Viewer {
            file: ReplyFile {
                id: uuid::Uuid::new_v4().to_string(),
                name: "首页 · 会话与文件在多台设备上的预览效果和一些很长的文件名.png".into(),
                mime: "image/png".into(),
                size: 81494,
                preview_size: 1024,
            },
            picture: Some(img),
            actual: false,
            failed: false,
        }
    }

    #[test]
    fn thin_originals_keep_their_full_pixel_dimensions() {
        let png = rune::encode_png_rgba8(18, 5000, &vec![255; 18 * 5000 * 4]).unwrap();
        assert_eq!(decode(&png, true).unwrap().size(), Some([18, 5000]));
        assert!(decode(&png, false).is_none());
    }

    #[test]
    fn picture_fits_without_upscaling_and_large_images_stay_bounded() {
        let win = (1920., 1080.);
        let icon = Layout::new(win, Some([32, 32]), None);
        assert_eq!(icon.fit, (32., 32.));
        assert_eq!((icon.width, icon.height), (404., 240.));
        for [w, h] in [[300, 5000], [8000, 320], [2800, 1600], [3000, 3000]] {
            let frame = Layout::new(win, Some([w, h]), None);
            assert!(frame.width <= 840. && frame.height <= 800.);
            let (x, y) = frame.viewport();
            assert!(frame.fit.0 <= x + 0.1 && frame.fit.1 <= y + 0.1);
            assert!((frame.fit.0 / frame.fit.1 - w as f32 / h as f32).abs() < 0.001);
        }
    }

    #[test]
    fn zoom_preserves_the_dialog_and_centers_the_clicked_detail() {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        let cache = ImageCache::new(Arc::new(|| {}));
        let img = cache.rgba(1280, 840, vec![255; 1280 * 840 * 4]);
        img.wait().unwrap();
        let v = viewer_with(img);
        assert_eq!(v.details(), "1280 × 840  ·  80 KB");
        s.files.viewer = Some(v);
        let mut rt = Runtime::new(s, view, (740., 535.), Env::new(true, 1.));
        settle(&mut rt);
        let panel = rect(&rt, "picture-viewer");
        let [px, py, pw, ph] = panel;
        assert!(
            (px + pw / 2. - 370.).abs() < 1. && (py + ph / 2. - 267.5).abs() < 1.,
            "{panel:?}"
        );
        assert!(pw <= 578. && ph <= 418.);
        let [a, b, c, d] = rect(&rt, "close-picture");
        assert!(a + c < px + pw && b + d < py + HEADER);
        let [x, y, w, h] = rect(&rt, "picture-image");
        assert!(w <= pw - 23. && h <= ph - 75.);
        let click = |rt: &mut Runtime<Desktop>, x, y| {
            rt.pointer_move(x, y);
            rt.pointer_down(x, y);
            rt.pointer_up(x, y);
            settle(rt);
        };
        click(&mut rt, px + 12., py + 15.);
        click(&mut rt, x + 0.62 * w, y + 0.4 * h);
        assert!(rt.state.files.viewer.as_ref().unwrap().actual);
        assert_eq!(rect(&rt, "picture-viewer"), panel);
        let detail = rect(&rt, "picture-image");
        let [sx, sy, sw, sh] = rect(&rt, STAGE);
        assert_eq!((detail[2], detail[3]), (1280., 840.));
        assert!(
            (detail[0] + 0.62 * 1280. - sx - sw / 2.).abs() < 3.,
            "{detail:?}"
        );
        assert!(
            (detail[1] + 0.4 * 840. - sy - sh / 2.).abs() < 3.,
            "{detail:?}"
        );
        press(&mut rt, "zoom-picture");
        assert_eq!(rect(&rt, "picture-image"), [x, y, w, h]);
        press(&mut rt, "zoom-picture");
        let center = rect(&rt, "picture-image");
        assert!((center[0] + 640. - sx - sw / 2.).abs() < 2.);
        assert!((center[1] + 420. - sy - sh / 2.).abs() < 2.);
        rt.wheel_xy(370., 300., -48., 0.);
        rt.frame(0.15);
        assert!(rect(&rt, "picture-image")[0] < center[0] - 40.);
        rt.wheel_xy(370., 300., 0., -48.);
        settle(&mut rt);
        assert!(rect(&rt, "picture-image")[1] < center[1] - 40.);
        rt.pointer_down(370., 300.);
        rt.pointer_move(20., 100.);
        rt.pointer_up(20., 100.);
        settle(&mut rt);
        assert!(rt.state.files.viewer.is_some());
        click(&mut rt, 20., 100.);
        assert!(rt.state.files.viewer.is_none());
    }

    #[test]
    fn saving_a_reply_image_is_only_offered_in_the_viewer() {
        let (mut s, _rx) = fixture();
        s.receive(update(Some("a"), true));
        let turn = &mut s.turns[0];
        turn.answer.clear();
        let png = include_bytes!("../../../../assets/tray-dark-32.png");
        let thumbnail = decode(png, false).unwrap();
        for name in ["一.png", "二.png"] {
            let id = uuid::Uuid::new_v4().to_string();
            turn.answer
                .push_str(&format!("![{name}](rewire://asset/{id})\n\n"));
            s.files
                .cache
                .push_back((id.clone(), Some(thumbnail.clone())));
            turn.reply_files.push(ReplyFile {
                id,
                name: name.into(),
                mime: "image/png".into(),
                size: png.len(),
                preview_size: png.len(),
            });
        }
        let mut rt = Runtime::new(s, view, (940., 680.), Env::new(true, 1.));
        settle(&mut rt);
        for name in ["一.png", "二.png"] {
            assert!(!rt.elements().iter().any(|e| {
                e.label
                    .as_deref()
                    .is_some_and(|v| v.starts_with("保存原图"))
                    || e.text.as_deref().is_some_and(|v| v.starts_with("保存原图"))
            }));
            let caption = format!("查看原图 · {name}");
            let [x, y, w, h] = rt
                .elements()
                .iter()
                .find(|e| e.role == "button" && e.label.as_deref() == Some(&caption))
                .unwrap()
                .rect;
            assert!(w > 0. && h > 0.);
            let center = (x + w / 2., y + h / 2.);
            rt.pointer_move(center.0, center.1);
            rt.pointer_down(center.0, center.1);
            rt.pointer_up(center.0, center.1);
            settle(&mut rt);
            assert_eq!(rt.state.files.viewer.as_ref().unwrap().file.name, name);
            assert!(
                rt.elements()
                    .iter()
                    .any(|e| e.key.as_deref() == Some("save-original"))
            );
            if name == "一.png" {
                press(&mut rt, "close-picture");
            } else {
                key(&mut rt, Key::Escape);
            }
            assert!(rt.state.files.viewer.is_none());
        }
    }

    #[test]
    fn resolve_only_turn_scoped_ids() {
        let file = ReplyFile {
            id: uuid::Uuid::new_v4().to_string(),
            name: "图.png".into(),
            size: 100,
            mime: "image/png".into(),
            preview_size: 20,
        };
        let url = format!("rewire://asset/{}", file.id);
        let files = [file.clone()];
        assert_eq!(target(&files, &url), Some(&file));
        assert!(target(&[], &url).is_none());
        assert!(target(&files, &format!("{url}/..")).is_none());
        assert!(target(&files, "file:///private").is_none());
        assert!(
            target(
                &[ReplyFile {
                    name: "../a".into(),
                    ..file
                }],
                &url
            )
            .is_none()
        );
        assert!(decode(include_bytes!("../../../../assets/tray-dark-32.png"), false).is_some());
    }
}
