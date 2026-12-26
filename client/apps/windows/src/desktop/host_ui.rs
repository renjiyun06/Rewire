//! Host navigation leaves the selected conversation and its draft intact.
use super::*;
use chrono::{DateTime, Local, Utc};
use rewire_core::host::{Frame, POINTS, Quota, Source, Space, System};
mod chart;

pub(super) struct Page {
    pub id: Arc<str>,
    title: String,
    pub data: Option<Result<Arc<Frame>, String>>,
}

pub(super) fn open(s: &mut Desktop, id: &str) {
    if s.host.as_ref().is_some_and(|p| p.id.as_ref() == id) {
        return;
    }
    let Some(group) = s.groups.iter().find(|g| agent_id(g) == id) else {
        return;
    };
    let title = agent_title(&s.groups, group);
    let id: Arc<str> = Arc::from(id);
    s.show_transcript(false);
    s.usage_open = false;
    s.media.suspend();
    s.host = Some(Page {
        id: id.clone(),
        title,
        data: None,
    });
    s.ctl.host(Some(id));
}
pub(super) fn leave(s: &mut Desktop) {
    if s.host.take().is_some() {
        s.ctl.host(None);
    }
}

fn capacity(Space(used, total): Space) -> String {
    let unit = if total >= 1024u64.pow(4) {
        ("TB", 1024f64.powi(4))
    } else if total >= 1024u64.pow(3) {
        ("GB", 1024f64.powi(3))
    } else {
        ("MB", 1024f64.powi(2))
    };
    let fmt = |n: u64| {
        let amount = n as f64 / unit.1;
        if n > 0 && amount < 0.05 {
            "<0.1".into()
        } else {
            format!("{amount:.1}").trim_end_matches(".0").to_string()
        }
    };
    format!("{} / {} {}", fmt(used), fmt(total), unit.0)
}
fn bar(id: &str, ratio: f32, width: f32) -> El {
    let mut track = row()
        .key(id.to_owned())
        .w(width)
        .h(6.)
        .radius(3.)
        .fill(c(COLOR_HOVER));
    if ratio > 0. {
        track = track.child(
            el().w((width * ratio).clamp(2., width))
                .h(6.)
                .radius(3.)
                .fill(c(BASE_GRAPHITE)),
        );
    }
    track
}
fn resource(id: &str, name: &str, usage: Option<Space>, width: f32) -> El {
    let mut head = row()
        .w_full()
        .items_center()
        .gap(SPACE_SM)
        .child(label(name, TYPE_UI, WEIGHT_UI, SUB))
        .child(space());
    let mut block = col().key(id.to_owned()).w_full().gap(SPACE_XS);
    if let Some(v) = usage
        && let Some(percent) = v.percent()
    {
        head = head
            .child(label(capacity(v), TYPE_UI, WEIGHT_UI, SUB))
            .child(label(format!("{percent}%"), TYPE_UI, WEIGHT_SELECTED, INK));
        block = block
            .child(head)
            .child(bar(&format!("{id}-bar"), v.0 as f32 / v.1 as f32, width));
    } else {
        let note = if id == "host-swap" && usage.is_some() {
            "未启用"
        } else {
            "暂不可用"
        };
        block = block.child(head.child(label(note, TYPE_NOTE, WEIGHT_NOTE, QUIET)));
    }
    block
}
fn disks(f: &Frame, width: f32) -> El {
    let mut list = col().w_full().gap(SPACE_LG);
    let mut number = 0;
    if !f.volumes.iter().any(|v| v.0 == "system") {
        list = list.child(resource("host-disk-missing", "系统盘", None, width));
    }
    if f.os == System::Linux {
        list = list.child(resource("host-swap", "交换区", f.swap, width));
    }
    for (i, (role, usage)) in f.volumes.iter().enumerate() {
        let title = match role.as_str() {
            "system" => "系统盘".into(),
            "work" => "工作区磁盘".into(),
            _ => {
                number += 1;
                format!("数据盘 {number}")
            }
        };
        list = list.child(resource(
            &format!("host-disk-{i}"),
            &title,
            Some(*usage),
            width,
        ));
    }
    list
}
fn time(seconds: Option<i64>, pattern: &str) -> Option<String> {
    let t = DateTime::<Utc>::from_timestamp(seconds?, 0)?.with_timezone(&Local);
    Some(t.format(pattern).to_string())
}
fn quota(q: &Quota, width: f32) -> El {
    let mut heading = row().w_full().gap(SPACE_SM).items_center().child(label(
        "Codex 周额度",
        TYPE_BODY,
        WEIGHT_SELECTED,
        INK,
    ));
    if let Some(tag) = &q.tag {
        heading = heading.child(label(format!("账号 {tag}"), TYPE_NOTE, WEIGHT_NOTE, QUIET));
    }
    heading = heading.child(space());
    let block = col().key("host-quota").gap(SPACE_SM).w_full();
    if let Some(n) = q.remaining {
        let reset = time(q.reset, "%m 月 %d 日 %H:%M")
            .map_or_else(|| "重置时间未提供".into(), |v| format!("{v} 重置"));
        let at = time(q.updated, "%H:%M").unwrap_or_default();
        let updated = if q.state == Source::Stale {
            format!("刷新失败 · {at} 的数据")
        } else {
            format!("{at} 更新")
        };
        block
            .child(heading.child(
                label(format!("剩余 {n}%"), TYPE_TITLE, WEIGHT_TITLE, INK).key("host-remaining"),
            ))
            .child(bar("host-quota-bar", n as f32 / 100., width))
            .child(
                row()
                    .w_full()
                    .items_center()
                    .child(label(reset, TYPE_NOTE, WEIGHT_NOTE, QUIET))
                    .child(space())
                    .child(label(
                        updated,
                        TYPE_NOTE,
                        WEIGHT_NOTE,
                        if q.state == Source::Stale { INK } else { QUIET },
                    )),
            )
    } else {
        let note = match q.state {
            Source::Loading => "正在读取额度…",
            Source::LoggedOut => "Codex 尚未登录",
            Source::Other => "当前登录方式未提供周额度",
            Source::Unavailable | Source::Stale => "暂时无法读取额度",
            Source::Chatgpt => "当前账号未提供周额度",
        };
        block
            .child(heading)
            .child(label(note, TYPE_UI, WEIGHT_UI, SUB).key("host-quota-note"))
    }
}
fn content(f: &Frame, width: f32, height: f32, scale: f32) -> El {
    let plot_size = ((width - SPACE_XXL) / 2., (height - 450.).clamp(80., 140.));
    let cpu = f.history.iter().map(|v| v.0).collect();
    let memory = f.history.iter().map(|v| v.1).collect();
    col()
        .key("host-body")
        .w_full()
        .gap(if height >= 610. { SPACE_XXL } else { SPACE_LG })
        .child(
            col()
                .w_full()
                .gap(SPACE_SM)
                .child(label("整机资源", TYPE_BODY, WEIGHT_SELECTED, INK))
                .child(
                    row()
                        .w_full()
                        .gap(SPACE_XXL)
                        .child(chart::chart("host-cpu", "CPU", cpu, None, plot_size, scale))
                        .child(chart::chart(
                            "host-ram", "内存", memory, f.memory, plot_size, scale,
                        )),
                ),
        )
        .child(line())
        .child(disks(f, width))
        .child(line())
        .child(quota(&f.quota, width))
}

pub(super) fn header(s: &Desktop, page: &Page, top: El) -> El {
    let group = s.groups.iter().find(|g| agent_id(g) == page.id.as_ref());
    let title = group
        .map(|g| agent_title(&s.groups, g))
        .unwrap_or_else(|| page.title.clone());
    let version = group
        .and_then(|g| {
            g.agent_version
                .as_deref()
                .or_else(|| g.local.then_some(VERSION))
        })
        .map_or_else(|| "代理版本未知".into(), |v| format!("代理 v{v}"));
    let mut header = top
        .px(CHAT_GUTTER)
        .gap(SPACE_SM)
        .child(label("主机状态", TYPE_TITLE, WEIGHT_TITLE, INK))
        .child(label("/", TYPE_UI, WEIGHT_UI, QUIET))
        .child(
            label(&title, TYPE_TITLE, WEIGHT_TITLE, INK)
                .key("host-title")
                .min_w(0.)
                .shrink()
                .max_lines(1)
                .help_when_truncated(&title),
        );
    if let Some(Ok(f)) = &page.data {
        let os = match f.os {
            System::Linux => "Linux",
            System::Windows => "Windows",
        };
        header = header.child(label(os, TYPE_NOTE, WEIGHT_NOTE, QUIET));
    }
    header = header
        .child(space())
        .child(label(version, TYPE_NOTE, WEIGHT_NOTE, QUIET).key("host-version"));
    if matches!(page.data, Some(Ok(_))) {
        header = header
            .child(el().size(7., 7.).radius(4.).fill(c(COLOR_ACTIVE)))
            .child(label("在线", TYPE_NOTE, WEIGHT_NOTE, SUB));
    }
    header
}

pub(super) fn page(page: &Page, main_width: f32, height: f32, scale: f32) -> El {
    let width = main_width.min(CHAT_COLUMN) - 2. * CHAT_GUTTER;
    let body = match &page.data {
        None => row()
            .w_full()
            .py(SPACE_XXL)
            .gap(SPACE_SM)
            .items_center()
            .child(spinner(14., SUB))
            .child(label("正在读取主机状态…", TYPE_UI, WEIGHT_UI, QUIET)),
        Some(Err(e)) => col()
            .key("host-unavailable")
            .w_full()
            .py(SPACE_LG)
            .gap(SPACE_SM)
            .child(label(e, TYPE_BODY, WEIGHT_BODY, INK).w_full().wrap())
            .child(label("数据可用后会自动刷新", TYPE_UI, WEIGHT_UI, QUIET)),
        Some(Ok(f)) => content(f, width, height, scale),
    };
    let form = col().w_full().px(CHAT_GUTTER).py(SPACE_MD).child(body);
    let footer = row().w_full().items_center().child(space()).child(button(
        "host-back",
        "返回会话",
        false,
        |s, tx| s.navigate(Destination::Chat, tx),
    ));
    local_ui::page(
        "host-page",
        format!("host-scroll-{}", page.id),
        "host-footer",
        form,
        footer,
    )
}

pub(super) fn escape(root: El) -> El {
    root.key_layer(|s: &mut Desktop, ev: &rune::KeyEvent, tx: &mut Tx| {
        if ev.key != rune::Key::Escape || ev.mods != Default::default() {
            return false;
        }
        s.navigate(Destination::Chat, tx);
        true
    })
}
