//! Read-only Markdown for model output. Source stays in the conversation.
use super::*;
use rune_kit_core::{Markdown, MarkdownStyle};

fn reply_style() -> MarkdownStyle {
    let mut style = MarkdownStyle::neutral(false)
        .body_font(TextStyle::new(CHAT_REPLY_SIZE, CHAT_REPLY_WEIGHT).lh(CHAT_REPLY_LEADING))
        .text(c(COLOR_READING))
        .muted(c(SUB))
        .selection(c(COLOR_SELECTION))
        .strong_weight(FONT_STRONG)
        .heading_color(c(INK))
        .link(c(ACTION))
        .link_underline(c(QUIET))
        .paragraph_margin(0., SPACE_MD)
        .list(SPACE_XXL, SPACE_XS)
        .list_margin(0., SPACE_MD)
        .task_checkbox(
            TYPE_BODY,
            3.,
            2.,
            None,
            c(ACTION),
            c(WHITE),
            c(WHITE),
            c(QUIET),
        )
        .quote(c(COLOR_OUTLINE), 3., SPACE_MD, c(SUB))
        .quote_margin(0., SPACE_MD)
        .rule(c(LINE))
        .inline_code_bg(c(COLOR_SUBTLE))
        .inline_code_font(0.94, WEIGHT_BODY)
        .code_block(c(COLOR_SUBTLE), c(LINE))
        .code_block_padding(SPACE_MD, SPACE_SM)
        .code_block_radius(RADIUS_FIELD)
        .code_margin(0., SPACE_MD)
        .table(c(LINE), c(COLOR_SUBTLE))
        .table_header_weight(FONT_STRONG)
        .table_cell_padding(SPACE_SM, SPACE_XS)
        .table_margin(0., SPACE_MD);
    for (level, size) in [
        (1, TYPE_BODY + 6.),
        (2, TYPE_BODY + 4.),
        (3, TYPE_TITLE),
        (4, TYPE_BODY + 1.),
        (5, TYPE_BODY),
        (6, TYPE_BODY),
    ] {
        style = style
            .heading_font(level, TextStyle::new(size, FONT_STRONG).lh(size + SPACE_SM))
            .heading_margin(level, SPACE_LG, SPACE_SM);
    }
    style
}

// Only a user gesture can launch a web URL. No local-file actions or remote image loader.
fn web_link(url: &str) -> bool {
    url.split_once("://").is_some_and(|(scheme, rest)| {
        (scheme.eq_ignore_ascii_case("https") || scheme.eq_ignore_ascii_case("http"))
            && !rest.is_empty()
            && !rest.starts_with(['/', '?', '#'])
            && !url.contains(['\\', '"'])
            && !url.chars().any(|c| c.is_whitespace() || c.is_control())
    })
}

pub(super) fn reply(key: &str, source: &str) -> El {
    with_files(key, source, &[], &Default::default())
}

pub(super) fn with_files(
    key: &str,
    source: &str,
    files: &[crate::wire::ReplyFile],
    state: &reply_files::State,
) -> El {
    let allowed = files.to_vec();
    let downloads = allowed.clone();
    let pictures = allowed.clone();
    let previews = files
        .iter()
        .filter_map(|f| Some((format!("rewire://asset/{}", f.id), state.thumbnail(&f.id)?)))
        .collect::<HashMap<_, _>>();
    thread_local! {
        static STYLE: MarkdownStyle = reply_style();
    }
    STYLE.with(|style| {
        Markdown::new(source)
            .key(key)
            .selectable(true)
            .tasks_read_only()
            .hard_breaks(true)
            .html_as_text(true)
            .wrap_anywhere(true)
            .scroll_wide(true)
            .wrap_code(true)
            .images(move |src| previews.get(src).cloned())
            .image_frame(move |image, frame| {
                let Some(file) = reply_files::target(&pictures, frame.src).cloned() else {
                    return image;
                };
                image
                    .role("button")
                    .label(format!("查看原图 · {}", file.name))
                    .on_press(move |s: &mut Desktop, tx: &mut Tx| {
                        reply_files::activate(s, tx, &file, true)
                    })
            })
            .link_targets(move |url| web_link(url) || reply_files::target(&allowed, url).is_some())
            .on_link_tx(move |s: &mut Desktop, url, tx| {
                if let Some(file) = reply_files::target(&downloads, url) {
                    reply_files::activate(s, tx, file, false);
                } else if web_link(url) {
                    let _ = tx.open_url_redacted(url);
                }
            })
            .render(style)
            .min_w(0.)
            .w_full()
    })
}
