//! Project links (Help menu, About dialog).
//!
//! ADD Light is ADD Individual Solutions Ltd's modified version of LightCraft. Its links point only
//! at this fork's public GitHub repository and issue tracker; the ArtCraft community and website
//! links of the original are not part of ADD Light.

/// The app's short name, used in the repository URLs.
pub const APP: &str = "add-light";
/// This app's source repository.
pub const GITHUB: &str = "https://github.com/DanielPierre2023/add-light";

/// (UI command id, menu label, URL) for each link, in Help-menu order.
/// The user documentation (docs/ in the repository).
pub const HELP: &str = "https://github.com/DanielPierre2023/add-light/tree/main/docs";

pub const LINKS: &[(&str, &str, &str)] =
    &[("app.help", "ADD Light Help", HELP), ("app.github", "ADD Light on GitHub", GITHUB), ("app.feedback", "Send Feedback…", FEEDBACK)];

/// Where feedback and bug reports go.
pub const FEEDBACK: &str = "https://github.com/DanielPierre2023/add-light/issues/new";

/// The URL behind a link command id.
pub fn url_of(cmd: &str) -> Option<&'static str> {
    LINKS.iter().find(|(id, _, _)| *id == cmd).map(|(_, _, u)| *u)
}

/// Open `url` in the user's browser (through the host's `open_url` service).
pub fn open(app: &mut crate::AddLightApp, url: &str) -> Result<serde_json::Value, String> {
    let open = app.services.open_url.as_mut().ok_or("can't open links here")?;
    open(url)?;
    Ok(serde_json::json!({ "url": url }))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn links_are_https_and_name_this_app() {
        for (id, label, url) in LINKS {
            assert!(url.starts_with("https://"), "{id}");
            assert!(!label.is_empty());
            assert_eq!(url_of(id), Some(*url));
        }
        assert!(GITHUB.ends_with(&format!("/DanielPierre2023/{APP}")));
        assert!(LINKS.iter().all(|(_, _, url)| url.starts_with(GITHUB)), "every link stays on this fork");
    }
}
