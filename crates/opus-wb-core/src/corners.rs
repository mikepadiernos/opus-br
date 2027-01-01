//! How round the corners are that opus-wb draws ("appearance.cornerRoundness"): a
//! percentage of their own radius, so that small and large ones keep their proportions.
//! opus-wb's windows take it as `WindowLook.cornerScale`; its `opus:` pages through
//! [`scale_page`], which scales the `border-radius` of their style sheets.

use crate::settings::Settings;

pub const KEY: &str = "appearance.cornerRoundness";
/// As they were designed.
pub const DEFAULT: i64 = 100;
/// Three times as round is as far as Settings goes.
pub const MAX: i64 = 300;

/// The setting, kept within 0 to [`MAX`] (it's a number anyone can write in the file).
pub fn percent(settings: &Settings) -> i64 {
    settings.get(KEY).as_i64().unwrap_or(DEFAULT).clamp(0, MAX)
}

/// An `opus:` page with the radii of its style sheets scaled by `percent`. Only what
/// is in `<style>` elements, which opus-wb writes; a page's text never has one (the
/// reader view's article is cleaned of them). Percentages, as a circle's `50%`,
/// are shapes, not corners, and stay.
pub fn scale_page(html: &str, percent: i64) -> String {
    if percent == DEFAULT {
        return html.to_owned();
    }
    let mut out = String::with_capacity(html.len());
    let mut rest = html;
    while let Some(open) = rest.find("<style") {
        let Some(body) = rest[open..].find('>').map(|i| open + i + 1) else { break };
        let Some(end) = rest[body..].find("</style>").map(|i| body + i) else { break };
        out.push_str(&rest[..body]);
        out.push_str(&scale_css(&rest[body..end], percent));
        rest = &rest[end..];
    }
    out.push_str(rest);
    out
}

/// The `border-radius` declarations of a style sheet, scaled.
fn scale_css(css: &str, percent: i64) -> String {
    let mut out = String::with_capacity(css.len());
    let mut rest = css;
    while let Some(at) = rest.find("border-radius") {
        let Some(colon) = rest[at..].find(':').map(|i| at + i + 1) else { break };
        let end = rest[colon..].find([';', '}']).map_or(rest.len(), |i| colon + i);
        out.push_str(&rest[..colon]);
        out.push_str(&scale_value(&rest[colon..end], percent));
        rest = &rest[end..];
    }
    out.push_str(rest);
    out
}

/// `4px`, `2em`, `0 4px 4px 0` or `.5em / 1em`, with each length scaled.
fn scale_value(value: &str, percent: i64) -> String {
    let mut out = String::with_capacity(value.len());
    let mut chars = value.char_indices().peekable();
    while let Some((start, c)) = chars.next() {
        if !(c.is_ascii_digit() || c == '.') {
            out.push(c);
            continue;
        }
        let mut end = start + c.len_utf8();
        while let Some(&(i, d)) = chars.peek() {
            if !(d.is_ascii_digit() || d == '.') {
                break;
            }
            end = i + d.len_utf8();
            chars.next();
        }
        let number = &value[start..end];
        let unit_end = value[end..].find(|u: char| !u.is_ascii_alphabetic() && u != '%').map_or(value.len(), |i| end + i);
        let unit = &value[end..unit_end];
        match number.parse::<f64>() {
            Ok(n) if unit != "%" => {
                let scaled = n * percent as f64 / 100.0;
                // (At most two decimals: 4px × 1.25 is 5px, 11px × 0.33 is 3.63px.)
                let text = format!("{:.2}", scaled);
                out.push_str(text.trim_end_matches('0').trim_end_matches('.'));
            }
            _ => out.push_str(number),
        }
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn lengths_are_scaled_and_shapes_kept() {
        assert_eq!(scale_value(" 4px", 50), " 2px");
        assert_eq!(scale_value(" 0 4px 4px 0", 200), " 0 8px 8px 0");
        assert_eq!(scale_value(" .5em / 1em", 300), " 1.5em / 3em");
        assert_eq!(scale_value(" 50%", 0), " 50%");
        assert_eq!(scale_value(" 11px", 33), " 3.63px");
        assert_eq!(scale_value(" 24px", 0), " 0px");
    }

    #[test]
    fn only_style_sheets_change() {
        let page = "<style>a { border-radius: 4px; color: red }\n.x{border-radius:50%}</style><p>border-radius: 4px</p><style media=print>b{border-top-left-radius:2em}</style>";
        assert_eq!(
            scale_page(page, 200),
            "<style>a { border-radius: 8px; color: red }\n.x{border-radius:50%}</style><p>border-radius: 4px</p><style media=print>b{border-top-left-radius:2em}</style>"
        );
        // (border-top-left-radius isn't "border-radius": only the shorthand, which is all opus-wb's pages use.)
        assert_eq!(scale_page(page, DEFAULT), page);
        assert_eq!(scale_page("<style>a{border-radius:3px}", 0), "<style>a{border-radius:3px}", "a style left open is left as it is");
    }

    #[test]
    fn the_setting_is_kept_in_range() {
        let dir = tempfile::tempdir().unwrap();
        let p = dir.path().join("settings.json");
        assert_eq!(percent(&Settings::load(p.clone())), DEFAULT);
        for (stored, kept) in [("0", 0), ("150", 150), ("-20", 0), ("9000", MAX), ("\"round\"", DEFAULT)] {
            std::fs::write(&p, format!(r#"{{"{KEY}": {stored}}}"#)).unwrap();
            assert_eq!(percent(&Settings::load(p.clone())), kept, "{stored}");
        }
    }
}
