//! Transfer one bounded UTF-8 document or a re-encoded raster. Never forward
//! a binary original, an executable document or a path to the client.
use super::{Directory, Result, read_regular};
use rune_image::{ImageLimits, encode_png_rgba8, raster_rgba_contain};
use serde_json::{Value, json};

pub(crate) const TEXT_LIMIT: usize = 256 * 1024;
pub(crate) const PNG_LIMIT: usize = 384 * 1024;
const IMAGE_LIMIT: usize = 8 * 1024 * 1024;
const UNSUPPORTED: &str = "file-unsupported";

pub(super) fn render(directory: &Directory, name: &str) -> Result<Value> {
    let image = name.rsplit_once('.').is_some_and(|(_, ext)| {
        matches!(
            ext.to_ascii_lowercase().as_str(),
            "png" | "jpg" | "jpeg" | "webp"
        )
    });
    let bytes = read_regular(
        directory,
        name,
        if image { IMAGE_LIMIT } else { TEXT_LIMIT },
    )?;
    if image {
        let png = raster(&bytes)?;
        return Ok(json!({"kind":"png","data":rune_base64::STANDARD.encode(&png)}));
    }
    let text = bytes.strip_prefix(b"\xef\xbb\xbf").unwrap_or(&bytes);
    if std::str::from_utf8(text).is_err()
        || text
            .iter()
            .any(|&b| b < 32 && !matches!(b, b'\n' | b'\r' | b'\t' | 12))
    {
        return Err(UNSUPPORTED);
    }
    Ok(json!({"kind":"text","data":rune_base64::STANDARD.encode(text)}))
}

fn raster(bytes: &[u8]) -> Result<Vec<u8>> {
    if !(bytes.starts_with(b"\x89PNG\r\n\x1a\n")
        || bytes.starts_with(b"\xff\xd8\xff")
        || bytes.starts_with(b"RIFF") && bytes.get(8..12) == Some(b"WEBP"))
    {
        return Err(UNSUPPORTED);
    }
    for (w, h) in [(1440, 1080), (720, 540), (352, 264)] {
        let limits = ImageLimits::new()
            .with_max_encoded_bytes(IMAGE_LIMIT as u64)
            .with_max_source_side(8192)
            .with_max_source_pixels(24_000_000)
            .with_max_source_alloc(96_000_000);
        let (width, height, rgba) =
            raster_rgba_contain(bytes, w, h, limits).map_err(|_| UNSUPPORTED)?;
        let png = encode_png_rgba8(width, height, &rgba).map_err(|_| UNSUPPORTED)?;
        if png.len() <= PNG_LIMIT {
            return Ok(png);
        }
    }
    Err("file-size")
}
