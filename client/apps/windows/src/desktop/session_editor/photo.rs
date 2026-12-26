//! A session photo is a tiny, fixed-size RGBA8 value, never a path or an image file.
use rune::{
    Pixels,
    image::{ImageLimits, raster_rgba_cover},
};
use rune_base64::STANDARD;
use std::{fs::File, io::Read, path::Path};

const MAX_BYTES: u64 = 5 * 1024 * 1024;
const SIDE: u32 = 36;
const SIZE: usize = SIDE as usize * SIDE as usize * 4;
pub(super) const PREFIX: &str = "rgba36:";
pub(super) type Selection = Result<String, &'static str>;

pub(super) fn read(path: &Path) -> Selection {
    let fail = "读取失败，请重新选择图片。";
    let file = File::open(path).map_err(|_| fail)?;
    let info = file.metadata().map_err(|_| fail)?;
    if !info.is_file() {
        return Err(fail);
    }
    if info.len() > MAX_BYTES {
        return Err("请选择不超过 5 MB 的图片。");
    }
    let mut bytes = Vec::with_capacity(info.len() as usize);
    file.take(MAX_BYTES + 1)
        .read_to_end(&mut bytes)
        .map_err(|_| fail)?;
    thumbnail(&bytes)
}

fn thumbnail(bytes: &[u8]) -> Selection {
    if bytes.len() as u64 > MAX_BYTES {
        return Err("请选择不超过 5 MB 的图片。");
    }
    if !(bytes.starts_with(b"\x89PNG\r\n\x1a\n")
        || bytes.starts_with(b"\xff\xd8\xff")
        || (bytes.starts_with(b"RIFF") && bytes.get(8..12) == Some(b"WEBP")))
    {
        return Err("请选择 PNG、JPG 或 WebP 图片。");
    }
    let limits = ImageLimits::new()
        .with_max_encoded_bytes(MAX_BYTES)
        .with_max_source_pixels(24_000_000)
        .with_max_source_side(8192)
        .with_max_source_alloc(96_000_000);
    let rgba =
        raster_rgba_cover(bytes, SIDE, limits).map_err(|_| "图片损坏或尺寸过大，请换一张图片。")?;
    if rgba.chunks_exact(4).all(|p| p[3] == 0) {
        return Err("图标完全透明，请换一张图片。");
    }
    Ok(format!("{PREFIX}{}", STANDARD.encode(&rgba)))
}

pub(super) fn pixels(key: &str) -> Option<Pixels> {
    let data = key.strip_prefix(PREFIX)?;
    if data.len() != SIZE / 3 * 4 {
        return None;
    }
    let rgba = STANDARD.decode(data).ok()?;
    if rgba.len() != SIZE {
        return None;
    }
    Some(Pixels::from_rgba(SIDE, SIDE, rgba))
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn appearance_thumbnail_is_fixed_size_and_rejects_bad_input() {
        let key = thumbnail(crate::desktop::LOGO).unwrap();
        assert_eq!(key.len(), 6919);
        assert!(pixels(&key).is_some());
        assert!(pixels(&key[..6918]).is_none());
        assert!(pixels(&format!("{PREFIX}{}", "!".repeat(6912))).is_none());
        assert!(thumbnail(b"<svg/>").is_err());
        assert!(thumbnail(b"\xff\xd8\xff").is_err());
        assert!(thumbnail(b"RIFFxxxxWEBP").is_err());
        assert!(thumbnail(&vec![0; MAX_BYTES as usize + 1]).is_err());
    }
}
