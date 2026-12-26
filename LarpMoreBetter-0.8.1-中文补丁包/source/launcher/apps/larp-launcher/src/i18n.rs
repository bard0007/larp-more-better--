//! Simplified Chinese localization for the LMB launcher UI.
//!
//! The launcher paints every visible label through `larp_ui::views::Painter`,
//! which calls the translator installed here. The table in `i18n_zh.tsv` maps
//! English source text to Simplified Chinese. Lines whose key contains `{}`
//! are templates matched in descending specificity (longest literal text
//! first); literal `{}` placeholders in the rendered text are substituted into
//! the translation.

use std::borrow::Cow;
use std::collections::{HashMap, HashSet};
use std::sync::atomic::{AtomicBool, Ordering};
use std::sync::{Mutex, OnceLock};

use larp_settings::lmb_config::{LmbConfig, TomlValue};

static TABLE: &str = include_str!("i18n_zh.tsv");

/// The patch ships as a Simplified Chinese launcher; English can be selected
/// with `[launcher] launcher_language = "en"` or `LMB_LAUNCHER_LANG=en`.
static CHINESE: AtomicBool = AtomicBool::new(true);

/// Registers the translating painter hooks. Safe to call more than once.
pub fn install() {
    larp_ui::text::set_translator(translate);
}

/// Applies the language choice from `lmb.toml` (and its environment override).
pub fn configure(cfg: &LmbConfig) {
    install();
    let from_env = std::env::var("LMB_LAUNCHER_LANG")
        .ok()
        .filter(|tag| !tag.trim().is_empty());
    let from_config = cfg
        .extra_keys
        .get("launcher")
        .and_then(|section| section.get("launcher_language"))
        .and_then(|value| match value {
            TomlValue::Str(text) => Some(text.trim().to_string()),
            _ => None,
        })
        .filter(|tag| !tag.is_empty());
    let tag = from_env
        .or(from_config)
        .unwrap_or_else(|| "zh-CN".to_string());
    set_language(&tag);
}

/// Sets the launcher language. `zh*` enables the Chinese table, `auto` follows
/// the Windows display language, and unsupported tags fall back to English.
pub fn set_language(tag: &str) {
    let normalized = tag.trim().to_ascii_lowercase().replace('_', "-");
    let chinese = match normalized.as_str() {
        "" | "zh" | "zh-cn" | "zh-hans" | "zh-sg" | "cn" | "chinese" => true,
        "auto" | "system" => os_prefers_chinese(),
        other if other.starts_with("zh") => true,
        _ => false,
    };
    CHINESE.store(chinese, Ordering::Relaxed);
}

#[cfg(windows)]
fn os_prefers_chinese() -> bool {
    unsafe extern "system" {
        fn GetUserDefaultLocaleName(locale_name: *mut u16, cch_locale_name: i32) -> i32;
    }
    let mut buffer = [0u16; 85];
    // SAFETY: `buffer` is valid for writes of `buffer.len()` UTF-16 code units.
    let len = unsafe { GetUserDefaultLocaleName(buffer.as_mut_ptr(), buffer.len() as i32) };
    if len <= 1 {
        return false;
    }
    let tag = String::from_utf16_lossy(&buffer[..(len - 1) as usize]);
    tag.to_ascii_lowercase().starts_with("zh")
}

#[cfg(not(windows))]
fn os_prefers_chinese() -> bool {
    ["LC_ALL", "LC_MESSAGES", "LANG"]
        .into_iter()
        .find_map(|key| std::env::var(key).ok().filter(|tag| !tag.is_empty()))
        .is_some_and(|tag| tag.to_ascii_lowercase().starts_with("zh"))
}

struct PatternDef {
    segments: Vec<&'static str>,
    value: &'static str,
}

impl PatternDef {
    fn apply(&self, text: &str) -> Option<String> {
        let segments = &self.segments;
        if segments.len() < 2 {
            return None;
        }
        let first = segments[0];
        let last = segments[segments.len() - 1];
        let body = text.strip_prefix(first)?.strip_suffix(last)?;
        let mut captures: Vec<&str> = Vec::with_capacity(segments.len() - 1);
        let mut remaining = body;
        for (index, segment) in segments.iter().enumerate().skip(1) {
            if index == segments.len() - 1 {
                captures.push(remaining);
                remaining = "";
                break;
            }
            let at = remaining.find(segment)?;
            captures.push(&remaining[..at]);
            remaining = &remaining[at + segment.len()..];
        }
        if !remaining.is_empty() {
            return None;
        }
        let mut out = String::with_capacity(self.value.len() + text.len());
        let mut parts = self.value.split("{}");
        if let Some(head) = parts.next() {
            out.push_str(head);
        }
        for (index, part) in parts.enumerate() {
            let capture = captures.get(index)?;
            if let Some(translated) = translate_impl(capture, false) {
                out.push_str(&translated);
            } else {
                out.push_str(capture);
            }
            out.push_str(part);
        }
        Some(out)
    }
}

struct Tables {
    exact: HashMap<&'static str, &'static str>,
    patterns: Vec<PatternDef>,
}

static TABLES: OnceLock<Tables> = OnceLock::new();

fn tables() -> &'static Tables {
    TABLES.get_or_init(|| {
        let mut exact = HashMap::new();
        let mut patterns = Vec::new();
        for line in TABLE.lines() {
            let line = line.strip_prefix('\u{feff}').unwrap_or(line);
            if line.trim().is_empty() || line.starts_with('#') {
                continue;
            }
            let Some((key, value)) = line.split_once('\t') else {
                continue;
            };
            if key.is_empty() || value.is_empty() {
                continue;
            }
            if key.contains("{}") {
                let segments: Vec<&'static str> = key.split("{}").collect();
                if segments.len() >= 2
                    && segments.iter().map(|part| part.len()).sum::<usize>() >= 2
                    && value.matches("{}").count() == segments.len() - 1
                {
                    patterns.push(PatternDef { segments, value });
                }
            } else {
                exact.entry(key).or_insert(value);
            }
        }
        // Longer, more specific templates win over short generic ones.
        patterns.sort_by_key(|pattern| {
            std::cmp::Reverse(
                pattern
                    .segments
                    .iter()
                    .map(|part| part.chars().count())
                    .sum::<usize>(),
            )
        });
        Tables { exact, patterns }
    })
}

/// Looks up `source` in the active translation table.
pub fn translate(source: &str) -> Option<Cow<'static, str>> {
    translate_impl(source, true)
}

fn translate_impl(source: &str, log: bool) -> Option<Cow<'static, str>> {
    if source.is_empty() || !CHINESE.load(Ordering::Relaxed) {
        return None;
    }
    let tables = tables();
    if let Some(value) = tables.exact.get(source) {
        return Some(Cow::Borrowed(*value));
    }
    for pattern in &tables.patterns {
        if let Some(rendered) = pattern.apply(source) {
            return Some(Cow::Owned(rendered));
        }
    }
    if log {
        log_untranslated(source);
    }
    None
}

/// QA hook: when `LMB_I18N_LOG` names a file, every distinct untranslated
/// source string painted by the launcher is appended to it.
fn log_untranslated(source: &str) {
    if source.chars().filter(|c| c.is_ascii_alphabetic()).count() < 2
        || source.chars().any(|c| c as u32 >= 0x2E80)
    {
        return;
    }
    use std::io::Write;
    static LOG: OnceLock<Option<Mutex<(std::fs::File, HashSet<String>)>>> = OnceLock::new();
    let log = LOG.get_or_init(|| {
        let path = std::env::var_os("LMB_I18N_LOG")?;
        let file = std::fs::OpenOptions::new()
            .create(true)
            .append(true)
            .open(path)
            .ok()?;
        Some(Mutex::new((file, HashSet::new())))
    });
    if let Some(log) = log
        && let Ok(mut guard) = log.lock()
    {
        let (file, seen) = &mut *guard;
        if seen.insert(source.to_string()) {
            let _ = writeln!(file, "{source:?}");
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn exact_and_templated_strings_translate() {
        CHINESE.store(true, Ordering::Relaxed);
        assert_eq!(translate("Back").as_deref(), Some("返回"));
        assert_eq!(
            translate("Trophies: 3 / 54").as_deref(),
            Some("奖杯：3 / 54")
        );
        assert_eq!(
            translate("Removed 3 from preset").as_deref(),
            Some("已从预设移除 3")
        );
        assert_eq!(translate("Home").as_deref(), Some("主页"));
        assert!(translate("Initializing shader pipeline 7").is_none());
    }

    #[test]
    fn english_mode_leaves_text_untouched() {
        CHINESE.store(true, Ordering::Relaxed);
        assert!(translate("Back").is_some());
        set_language("en");
        assert!(translate("Back").is_none());
        set_language("zh-CN");
        assert!(translate("Back").is_some());
    }

    #[test]
    fn launcher_language_round_trips_through_lmb_toml() {
        let cfg = LmbConfig::parse("[launcher]\nlauncher_language = \"en\"\n").expect("parse");
        let rendered = cfg.serialize();
        assert!(
            rendered.contains("launcher_language = \"en\""),
            "serialized config dropped launcher_language:\n{rendered}"
        );
        let reparsed = LmbConfig::parse(&rendered).expect("reparse");
        assert_eq!(
            reparsed
                .extra_keys
                .get("launcher")
                .and_then(|section| section.get("launcher_language")),
            Some(&TomlValue::Str("en".into()))
        );
    }

    #[test]
    fn tsv_has_no_conflicting_duplicates() {
        let mut seen: HashMap<&str, &str> = HashMap::new();
        for line in TABLE.lines() {
            let line = line.strip_prefix('\u{feff}').unwrap_or(line);
            if line.trim().is_empty() || line.starts_with('#') {
                continue;
            }
            let (key, value) = line.split_once('\t').expect("tab separated");
            if let Some(previous) = seen.insert(key, value) {
                assert_eq!(previous, value, "conflicting translation for {key:?}");
            }
        }
    }
}
