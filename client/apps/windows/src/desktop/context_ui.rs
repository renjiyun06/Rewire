//! Switching model context never creates a Rewire session or touches its draft.
use super::*;

pub(super) struct Confirmation {
    id: String,
    binding: String,
    revision: String,
    heading: String,
}

pub(super) fn available(s: &Desktop) -> bool {
    s.session_ready()
        && !s.pending
        && !s.control.as_ref().is_some_and(|c| c.busy)
        && !s.settings
        && s.departure.is_none()
        && s.can_start_context
        && s.stored
        && !s.revision.is_empty()
        && s.turns.last().is_some_and(|t| !t.context_after)
}

fn grouped(n: u64) -> String {
    let number = n.to_string();
    let mut out = String::new();
    for (i, c) in number.chars().enumerate() {
        if i > 0 && (number.len() - i) % 3 == 0 {
            out.push(',')
        }
        out.push(c);
    }
    out
}
pub(super) fn percent(sample: Option<crate::wire::Usage>) -> String {
    match sample {
        Some(u) => format!("{:.1}%", 100. * u.used as f64 / u.window as f64),
        None => "—".into(),
    }
}

const METER_SIZE: f32 = 16.;

// The track and arc share one antialiased silhouette. Changing the percentage
// changes the colour of a sample, never its opacity or the width of the ring.
fn meter_rgba(side: u32, value: f32, ink: &str) -> Vec<u8> {
    use std::f32::consts::TAU;
    const GRID: u32 = 8;
    let step = METER_SIZE / (side * GRID) as f32;
    let coord = |i: u32| (i as f32 + 0.5) * step - METER_SIZE / 2.;
    let arc = value.clamp(0., 1.) * TAU;
    let track = c(COLOR_OUTLINE).premul_srgb(1.);
    let active = c(ink).premul_srgb(1.);
    let mut pixels = vec![0; (side * side * 4) as usize];
    for (i, pixel) in pixels.chunks_exact_mut(4).enumerate() {
        let left = i as u32 % side * GRID;
        let top = i as u32 / side * GRID;
        let mut covered = 0;
        let mut used = 0;
        for y in top..top + GRID {
            let y = coord(y);
            for x in left..left + GRID {
                let x = coord(x);
                // Radius 6, stroke 2, clockwise from twelve o'clock.
                if (25.0..49.0).contains(&(x * x + y * y)) {
                    covered += 1;
                    used += u32::from(x.atan2(-y).rem_euclid(TAU) < arc);
                }
            }
        }
        if covered > 0 {
            let t = used as f32 / covered as f32;
            for k in 0..3 {
                pixel[k] = (255. * (track[k] + t * (active[k] - track[k]))).round() as u8;
            }
            pixel[3] = ((covered * 255 + GRID * GRID / 2) / (GRID * GRID)) as u8;
        }
    }
    pixels
}

fn meter(value: f32, ink: &str, scale: f32) -> El {
    let side = ((METER_SIZE * scale).round() as u32).clamp(1, 128);
    rune::memo("context-meter", (side, value.to_bits(), ink), || {
        let pixels = Pixels::from_rgba(side, side, meter_rgba(side, value, ink));
        // Keep the source square at its intended size. At 125% and 175%,
        // snapping both layout edges can otherwise rescale it by one pixel.
        el().size(METER_SIZE, METER_SIZE).pixels_wrap(
            &pixels,
            [0., 0., METER_SIZE, METER_SIZE],
            rune::PixelsWrap::Extend,
        )
    })
}

pub(super) fn usage_trigger(s: &Desktop, compact: bool, scale: f32) -> El {
    let ratio = s.usage.map_or(0., |u| u.used as f32 / u.window as f32);
    let ink = if ratio >= 0.9 {
        "#a65b16"
    } else {
        BASE_GRAPHITE
    };
    let amount = percent(s.usage);
    let hint = format!("上下文用量 {amount}，查看详情或开启新上下文");
    let button = row()
        .key("context-usage")
        .role("button")
        .label(hint.clone())
        .has_popup(rune::HasPopup::Dialog)
        .expanded(s.usage_open)
        .items_center()
        .gap(SPACE_XS)
        .px(if compact { SPACE_XS } else { SPACE_SM })
        .h(CONTROL_SMALL)
        .radius(RADIUS_FIELD)
        .fill(c(if s.usage_open { COLOR_HOVER } else { SIDEBAR }))
        .child(meter(ratio, ink, scale))
        .child(
            label(amount, TYPE_UI, WEIGHT_UI, ink)
                .key("context-percent")
                .max_lines(1),
        )
        .child(
            icon(
                if s.usage_open {
                    &CHEVRON_UP
                } else {
                    &CHEVRON_DOWN
                },
                14.,
            )
            .color(c(QUIET)),
        );
    if s.binding.is_none() {
        return button.aria_disabled(true);
    }
    let button = if s.usage_open {
        button
    } else {
        button.help(hint).help_side(rune::Side::Bottom)
    };
    button
        .focusable(true)
        .cursor(rune::Cursor::Pointer)
        .hover(c(COLOR_SUBTLE))
        .on_press(|s: &mut Desktop| {
            if s.binding.is_some() && s.editor.is_none() {
                s.menu = None;
                s.usage_open = !s.usage_open
            }
        })
}

pub(super) fn panel(s: &Desktop) -> El {
    let detail = |key: &str, name: &str, value: Option<u64>| {
        row()
            .w_full()
            .items_center()
            .child(label(name, TYPE_UI, WEIGHT_UI, SUB))
            .child(space())
            .child(
                label(
                    value.map_or_else(|| "—".into(), grouped),
                    TYPE_UI,
                    WEIGHT_SELECTED,
                    INK,
                )
                .key(key.to_string()),
            )
    };
    let hint = match s.usage {
        None => "暂无当前上下文的用量记录",
        Some(u) if u.used * 10 >= u.window * 9 => "上下文接近满额",
        Some(_) => "按最近一次用量估算，单位为 Token",
    };
    col()
        .key("usage-details")
        .role("dialog")
        .label("上下文用量")
        .modal(true, |s: &mut Desktop| s.usage_open = false)
        .focus_return("context-usage")
        .anchored_fit(
            "context-usage",
            rune::Side::Bottom,
            rune::Align::End,
            SPACE_LG,
        )
        .anchored_in("main-panel")
        .anchored_flip_align(false)
        .anchored_margin(CHAT_GUTTER)
        .w(CHAT_PANEL_WIDTH)
        .h(146.)
        .padding(SPACE_MD)
        .gap(SPACE_SM)
        .radius(RADIUS_SOFT)
        .border(CONTROL_STROKE, c(LINE))
        .fill(c(WHITE))
        .shadow(4., 18., Color::BLACK.alpha(0.13))
        .child(detail("context-used", "已用", s.usage.map(|u| u.used)))
        .child(detail(
            "context-window",
            "窗口容量",
            s.usage.map(|u| u.window),
        ))
        .child(label(hint, TYPE_NOTE, WEIGHT_NOTE, QUIET))
        .child(line())
        .child(trigger(s))
}

fn trigger(s: &Desktop) -> El {
    let enabled = available(s);
    let hint = if enabled {
        "保留聊天记录，从下一条消息开始使用新上下文"
    } else if s.pending || s.working || s.control.as_ref().is_some_and(|c| c.busy) {
        "请等待当前任务结束"
    } else if !s.session_ready() {
        "请先选择可用的会话"
    } else if s.turns.last().is_none_or(|turn| turn.context_after) {
        "当前已是新上下文"
    } else {
        "当前会话暂时无法开启新上下文"
    };
    let ink = if enabled { SUB } else { COLOR_SOFT_ICON };
    let button = row()
        .key("start-context")
        .w_full()
        .role("button")
        .label("开启新上下文")
        .has_popup(rune::HasPopup::Dialog)
        .expanded(s.context.is_some())
        .focusable(enabled)
        .aria_disabled(!enabled)
        .items_center()
        .gap(SPACE_XS)
        .h(CONTROL_SMALL)
        .px(SPACE_SM)
        .radius(RADIUS_FIELD)
        .help(hint)
        .help_above()
        .child(icon(&CONTEXT, 16.).color(c(ink)))
        .child(label("开启新上下文", TYPE_UI, WEIGHT_CONTROL, ink));
    if enabled {
        button
            .cursor(rune::Cursor::Pointer)
            .hover(c(COLOR_SUBTLE))
            .on_press(open)
    } else {
        button
    }
}

pub(super) fn open(s: &mut Desktop) {
    if !available(s) || s.context.is_some() {
        return;
    }
    s.menu = None;
    s.usage_open = false;
    s.context = Some(Confirmation {
        id: s.selected.clone(),
        binding: s.binding.clone().unwrap(),
        revision: s.revision.clone(),
        heading: s.heading.clone(),
    });
}

pub(super) fn dismiss_if_stale(s: &mut Desktop) {
    if let Some(c) = &s.context
        && (!available(s)
            || c.id != s.selected
            || s.binding.as_ref() != Some(&c.binding)
            || c.revision != s.revision
            || c.heading != s.heading)
    {
        s.context = None;
        if s.error.is_empty() {
            s.error = "会话状态已变化，请核对后再开启新上下文".into();
        }
    }
}

pub(super) fn confirm(s: &mut Desktop) {
    dismiss_if_stale(s);
    let Some(c) = s.context.take() else { return };
    s.working = true;
    s.error.clear();
    s.ctl.request(Action::NewContext {
        id: c.id,
        binding: c.binding,
        revision: c.revision,
    });
}

pub(super) fn prompt(target: &Confirmation) -> El {
    col()
        .key("context-dialog")
        .role("alertdialog")
        .label("开启新上下文？")
        .pin(Some(0.), Some(0.), Some(0.), Some(0.))
        .center()
        .fill(Color::BLACK.alpha(0.13))
        .modal(false, |s: &mut Desktop| s.context = None)
        .focus_return("context-usage")
        .child(
            col()
                .w(356.)
                .padding(SPACE_LG)
                .gap(SPACE_MD)
                .fill(c(WHITE))
                .radius(RADIUS_SOFT)
                .shadow(4., 24., Color::BLACK.alpha(0.14))
                .child(label("开启新上下文？", TYPE_TITLE, WEIGHT_TITLE, INK))
                .child(
                    label(&target.heading, TYPE_UI, WEIGHT_CONTROL, COLOR_READING)
                        .wrap()
                        .w_full(),
                )
                .child(
                    label(
                        "聊天记录和会话设置都会保留。从下一条消息起，模型不会自动带入此前的对话。",
                        TYPE_UI,
                        WEIGHT_UI,
                        SUB,
                    )
                    .wrap()
                    .w_full(),
                )
                .child(
                    row()
                        .w_full()
                        .items_center()
                        .gap(SPACE_SM)
                        .child(space())
                        .child(button("context-cancel", "取消", false, |s, _| {
                            s.context = None
                        }))
                        .child(button("context-confirm", "开启", true, |s, _| confirm(s))),
                ),
        )
}

pub(super) fn divider(index: usize) -> El {
    let rule = || space().h(CONTROL_STROKE).fill(c(LINE));
    row()
        .key(format!("context-after-{index}"))
        .w_full()
        .items_center()
        .gap(SPACE_SM)
        .child(rule())
        .child(label("新上下文从这里开始", TYPE_NOTE, WEIGHT_NOTE, SUB))
        .child(rule())
}

#[cfg(test)]
mod meter_tests {
    use super::*;

    #[test]
    fn progress_keeps_one_symmetric_antialiased_ring_at_each_scale() {
        for side in [16, 20, 24, 28, 32] {
            let empty = meter_rgba(side, 0., BASE_GRAPHITE);
            let alpha = |rgba: &[u8]| rgba.chunks_exact(4).map(|p| p[3]).collect::<Vec<_>>();
            let mask = alpha(&empty);
            let n = side as usize;
            for (i, &a) in mask.iter().enumerate() {
                assert_eq!(a, mask[(i % n) * n + (n - 1 - i / n)]);
            }
            assert_eq!(mask[n / 2 * n + n / 2], 0);
            assert!(mask.iter().any(|&a| a > 0 && a < 255));
            let area = mask.iter().map(|&a| f32::from(a)).sum::<f32>() / 255.;
            let expected = std::f32::consts::PI * (49. - 25.) * (side as f32 / METER_SIZE).powi(2);
            assert!(
                (area - expected).abs() < 0.5,
                "{side}: {area} vs {expected}"
            );
            for value in [0.095, 0.25, 0.5, 0.732, 0.899, 0.9, 1.] {
                let pixels = meter_rgba(side, value, BASE_GRAPHITE);
                assert_eq!(alpha(&pixels), mask, "{side} at {value}");
            }
        }
    }

    #[test]
    fn quarter_turn_colors_only_the_top_right_without_overlapping_caps() {
        let ring = |value| meter_rgba(16, value, BASE_GRAPHITE);
        let (empty, quarter, full) = (ring(0.), ring(0.25), ring(1.));
        assert_ne!(empty, full);
        assert_eq!(ring(1.1), full);
        for (i, pixel) in quarter.chunks_exact(4).enumerate() {
            let reference = if i % 16 >= 8 && i / 16 < 8 {
                &full
            } else {
                &empty
            };
            assert_eq!(pixel, &reference[i * 4..i * 4 + 4]);
        }
    }
}
