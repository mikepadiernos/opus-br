// Every unsafe operation in an `unsafe` block of its own, with a `// SAFETY:` comment
// saying why it holds (the audit of 2026-12-17).
#![warn(unsafe_op_in_unsafe_fn, clippy::undocumented_unsafe_blocks)]
//! opus-wb — a KDE web browser in Rust with native Firefox WebExtension support.
//!
//! Architecture:
//! * `opus-wb-core` (Rust): data, content blocking and the WebExtension runtime.
//! * this crate: QML singletons (`Browser`, `Extensions`) built with cxx-qt,
//!   plus a thin C++ layer for QtWebEngine hooks (cpp/).
//! * qml/: the user interface (Kirigami / QtQuick, QtWebEngine views).

#[cfg(feature = "kweb")]
mod access;
mod browser;
mod containers;
mod crash;
mod devstats;
mod dictation;
mod errorreport;
mod extensions;
mod ffi;
mod formfill;
#[cfg(feature = "kweb")]
mod kweb_requests;
#[cfg(feature = "kweb")]
mod kwebview;
mod native_hosts;
mod pagesave;
mod passwords;
mod postscreen;
#[cfg(feature = "kweb")]
mod push;
mod rpc;
mod sealed;
mod siteanswers;
mod startpage;
mod state;
mod translator;
mod widevine;
mod ytdlp;

use std::ffi::CString;
use std::os::raw::{c_char, c_int};

extern "C" {
    fn opus_wb_bootstrap(argc: c_int, argv: *mut *mut c_char, version: *const c_char) -> c_int;
    fn opus_wb_pick_profile(argc: c_int, argv: *mut *mut c_char) -> c_int;
    fn opus_wb_ask_parent_password(argc: c_int, argv: *mut *mut c_char, profile: *const c_char, changed: bool) -> c_int;
}

/// How to start opus-wb again.
pub fn own_executable() -> Option<std::path::PathBuf> {
    let exe = std::env::current_exe().ok()?;
    // A binary replaced while opus-wb runs — a package upgrade, or a rebuild —
    // leaves /proc/self/exe, and so current_exe(), pointing at "<path> (deleted)",
    // which can't be started: the Open Profile and Manage Profiles buttons, and a
    // new window in another profile, each do nothing. The new binary is at the
    // original path, so the suffix is dropped when a real file is there again.
    if !exe.exists() {
        if let Some(real) = exe.to_str().and_then(|s| s.strip_suffix(" (deleted)")).map(std::path::PathBuf::from) {
            if real.exists() {
                return Some(real);
            }
        }
    }
    Some(exe)
}

/// The profile picker's own process: the chosen profile goes to stdout, or
/// with --open, is started.
fn pick_profile(args: &[String], open: bool) -> ! {
    ffi::set_pick_profile_opens(open);
    let args: Vec<CString> = args.iter().map(|a| CString::new(a.as_str()).unwrap_or_default()).collect();
    let mut argv: Vec<*mut c_char> = args.iter().map(|a| a.as_ptr() as *mut c_char).collect();
    argv.push(std::ptr::null_mut());
    std::mem::forget(args);
    // SAFETY: C++'s entry point, with the C signature declared above; `argv` holds as many
    // NUL-terminated strings as it says and a null after them, never freed (forgotten).
    std::process::exit(unsafe { opus_wb_pick_profile((argv.len() - 1) as c_int, argv.as_mut_ptr()) });
}

/// The profile meant by `name`: "default" is the default one, also once it's renamed.
fn named_profile(name: &str) -> String {
    opus_wb_core::profiles::Profiles::open().map_or_else(|_| name.to_owned(), |p| p.resolve(name))
}

/// A start without --profile, with several profiles: the user chooses. None
/// if the picker was closed, to end there; the default if it can't show. With the
/// name comes a pass, if the parent password was given in the picker.
fn ask_for_profile() -> Option<(String, Option<String>)> {
    let default = || Some((named_profile(opus_wb_core::profiles::DEFAULT), None));
    let Some(exe) = own_executable() else { return default() };
    match std::process::Command::new(exe).arg("--pick-profile").stderr(std::process::Stdio::inherit()).output() {
        Ok(out) if out.status.success() => {
            let out = String::from_utf8_lossy(&out.stdout);
            let mut lines = out.lines();
            let name = lines.next().unwrap_or("").trim().to_owned();
            let pass = lines.next().map(|l| l.trim().to_owned()).filter(|l| !l.is_empty());
            (!name.is_empty()).then_some((name, pass))
        }
        _ => default(),
    }
}

/// The dialog asking for the parent password, in a process of its own (as the
/// profile picker is): this one hasn't started Qt yet, and has to know before it does.
fn ask_parent_password(args: &[String], profile: &str, changed: bool) -> ! {
    let profile = CString::new(profile).unwrap_or_default();
    let args: Vec<CString> = args.iter().map(|a| CString::new(a.as_str()).unwrap_or_default()).collect();
    let mut argv: Vec<*mut c_char> = args.iter().map(|a| a.as_ptr() as *mut c_char).collect();
    argv.push(std::ptr::null_mut());
    std::mem::forget(args);
    // SAFETY: C++'s entry point, with the C signature declared above; `argv` holds as many
    // NUL-terminated strings as it says and a null after them, never freed (forgotten),
    // and `profile` is a NUL-terminated CString that lives through the call.
    std::process::exit(unsafe { opus_wb_ask_parent_password((argv.len() - 1) as c_int, argv.as_mut_ptr(), profile.as_ptr(), changed) });
}

/// The look whether the parental controls are as opus-wb left them, once for this start
/// and before anything goes by them. Changed outside opus-wb, they're put back from their
/// copy (the windows say so).
fn parental_check() -> opus_wb_core::parental::Integrity {
    use opus_wb_core::parental::Integrity;
    let integrity = opus_wb_core::parental::Parental::open().map_or(Integrity::Fine, |p| p.check());
    if integrity == Integrity::Restored {
        state::PARENTAL_RESTORED.store(true, std::sync::atomic::Ordering::Relaxed);
    }
    integrity
}

/// Parental controls: a profile without restrictions (or a private session, None)
/// opens only with the parent password, unless the opus-wb that started this one handed
/// it a pass. A child's profile opens as it is. Ends here if the password isn't given.
///
/// If the parental controls were changed outside opus-wb with nothing to put them back
/// from, no profile opens without the password, a child's neither; with it, they
/// count as they are now.
fn parental_gate(profile: Option<&str>, pass: Option<String>, integrity: opus_wb_core::parental::Integrity) {
    let Ok(parental) = opus_wb_core::parental::Parental::open() else { return };
    let changed = integrity == opus_wb_core::parental::Integrity::Changed;
    if !changed && !parental.needs_password(profile) {
        return;
    }
    if !pass.is_some_and(|p| parental.redeem_pass(&p)) {
        let mut ask = vec!["--parent-password", profile.unwrap_or("")];
        if changed {
            ask.push("--parental-changed");
        }
        let asked = own_executable().and_then(|exe| std::process::Command::new(exe).args(ask).status().ok());
        if !asked.is_some_and(|s| s.success()) {
            std::process::exit(0);
        }
    }
    if changed {
        if let Err(e) = parental.accept() {
            eprintln!("opus-wb: parental controls can't be saved: {e}");
        }
    }
}

const HELP: &str = "Usage: opus-wb [options] [--] [URL...]

If the profile is open in a running opus-wb, the URLs open there as new tabs, and
without any, it opens a new window.

Options:
  -p, --profile <name>   Use (or create) the named profile. Without it, opus-wb asks
                         if there are several (or uses the default one, which
                         \"default\" always names, also once it's renamed)
      --pick-profile     Choose a profile, printing its name
      --parent-password <profile>
                         Ask for the parent password (parental controls); exits
                         with 0 if it was given
      --private          Start a private browsing session (nothing is saved)
      --factory          Go back to the default settings, saving the current ones
                         to a file in the profile first (bookmarks, logins and
                         extensions stay)
      --no-plugins       Run no plugins this time, for troubleshooting (they stay
                         listed in Settings, where they can be removed)
      --debug            Show tools for looking into opus-wb: the lists Dangerous
                         Sites checks against (Settings → Browsing)
  -h, --help             Show this help
  -v, --version          Show version
  --                     What follows are URLs or files, even if they start with -

Environment:
  OPUS_WB_DATA_DIR       Base directory for profiles
  RUST_LOG               Log filter (default: warn,console::page=error). Web page
                         consoles log to console::page, extension pages to
                         console::extension, Qt to qt::<category>; e.g.
                         RUST_LOG=console::page=info shows all page messages.
                         The log also goes to <data>/logs/<profile>/opus-wb.log,
                         beside the last crash report (last-crash.txt)";

/// glibc's allocator, told to give memory back. Left to itself it raises two thresholds
/// each time a large block is freed (to twice a video frame's size and more): the free
/// end of every thread's heap up to that size is kept, and `malloc_trim` does not touch
/// those ends, so that after videos or heavy pages some hundreds of megabytes that
/// were free stayed opus-wb's (2026-12-08: six videos let go, 187 MB in use, 574 MB held;
/// twelve sites of which eleven were unloaded, 610 MB against 559). Fixed: a heap's free
/// end over 1 MiB goes back when it comes about; blocks stay in the heaps up to the
/// largest size that can (32 MiB), so that a video's frames, one allocated for each
/// picture shown, reuse memory and are not mapped anew each time (which cost four
/// times the system time with a threshold of 1 MiB). GLIBC_TUNABLES, if it names the
/// allocator, is left its say.
fn tune_allocator() {
    #[cfg(all(target_os = "linux", target_env = "gnu"))]
    {
        if std::env::var("GLIBC_TUNABLES").is_ok_and(|t| t.contains("glibc.malloc.")) {
            return;
        }
        // SAFETY: tunes glibc's allocator at start, before other threads allocate.
        unsafe {
            libc::mallopt(libc::M_MMAP_THRESHOLD, 32 * 1024 * 1024);
            libc::mallopt(libc::M_TRIM_THRESHOLD, 1024 * 1024);
        }
    }
}

/// No transparent huge pages for opus-wb, but where a library asks for them itself. On a
/// system that gives them to everything ("always", as openSUSE and others have it) the
/// kernel goes through a process's memory in the background and makes one 2 MiB page
/// of every stretch that has a single 4 KiB page in use: whatever the allocator had
/// handed back comes back as zeroes, and a large block of which little was touched
/// becomes all there. 2026-12-09, opus-wb idle on one search page for a quarter of an
/// hour: the threads' heaps went from 716 to 1,046 MB, of which 1,034 MB huge pages,
/// and two blocks of 359 and 228 MiB were there in full. What this costs is some
/// speed where memory is walked widely; the JavaScript engine's heap had almost none
/// of them anyway. Processes opus-wb starts have the same. OPUS_WB_HUGE_PAGES=1 leaves the
/// system's setting.
fn no_huge_pages() {
    #[cfg(target_os = "linux")]
    {
        if std::env::var_os("OPUS_WB_HUGE_PAGES").is_some_and(|v| v == "1") {
            return;
        }
        // (Since Linux 6.18: off except where asked for with madvise. Before that the
        // flag is refused, and they are off altogether.)
        const PR_THP_DISABLE_EXCEPT_ADVISED: libc::c_ulong = 1 << 1;
        // SAFETY: `prctl` with plain numbers; it changes how the kernel backs this
        // process's memory, nothing of Rust's.
        unsafe {
            if libc::prctl(libc::PR_SET_THP_DISABLE, 1 as libc::c_ulong, PR_THP_DISABLE_EXCEPT_ADVISED, 0 as libc::c_ulong, 0 as libc::c_ulong) != 0 {
                libc::prctl(libc::PR_SET_THP_DISABLE, 1 as libc::c_ulong, 0 as libc::c_ulong, 0 as libc::c_ulong, 0 as libc::c_ulong);
            }
        }
    }
}

/// Start in the home folder, wherever opus-wb was started from: file dialogs that aren't
/// told where to open do so in the working directory.
fn work_in_home() {
    let Some(home) = directories::BaseDirs::new().map(|d| d.home_dir().to_owned()) else { return };
    if let Some(dir) = std::env::var_os("OPUS_WB_DATA_DIR").and_then(|d| std::path::absolute(d).ok()) {
        std::env::set_var("OPUS_WB_DATA_DIR", dir);
    }
    let _ = std::env::set_current_dir(home);
}

fn main() {
    tune_allocator();
    no_huge_pages();
    // (A process for a site's pages, which kweb starts with this same program.)
    #[cfg(feature = "kweb")]
    kweb::page_process::be_one_if_asked(crash::start_in_page_process);
    crash::init_logging();
    #[cfg(feature = "kweb")]
    push::keep_messages_if_asked();
    work_in_home();
    let mut profile = opus_wb_core::profiles::DEFAULT.to_owned();
    let mut chosen = false;
    let mut pick = false;
    let mut pick_opens = false;
    let mut ask_password: Option<String> = None;
    let mut parental_changed = false;
    let mut private = false;
    let mut factory = false;
    let mut urls = vec![];
    let mut qt_args: Vec<String> = vec![std::env::args().next().unwrap_or_else(|| "opus-wb".into())];
    let mut it = std::env::args().skip(1);
    while let Some(a) = it.next() {
        match a.as_str() {
            // Everything after "--" is an address or a file, even if it starts
            // with "-": what another app hands over can't become an option.
            "--" => {
                urls.extend(it.by_ref());
                break;
            }
            "-h" | "--help" => {
                println!("{HELP}");
                return;
            }
            "-v" | "--version" => {
                println!("opus-wb {}", env!("CARGO_PKG_VERSION"));
                return;
            }
            "-p" | "--profile" => {
                profile = it.next().unwrap_or(profile);
                chosen = true;
            }
            "--pick-profile" => pick = true,
            "--pick-profile-open" => {
                pick = true;
                pick_opens = true;
            }
            "--parent-password" => ask_password = Some(it.next().unwrap_or_default()),
            "--parental-changed" => parental_changed = true,
            "--private" => private = true,
            "--factory" => factory = true,
            "--no-plugins" => state::NO_PLUGINS.store(true, std::sync::atomic::Ordering::Relaxed),
            "--debug" => state::DEBUG.store(true, std::sync::atomic::Ordering::Relaxed),
            s if s.starts_with("--profile=") => {
                profile = s["--profile=".len()..].to_owned();
                chosen = true;
            }
            // Pass Qt / Chromium options through.
            s if s.starts_with('-') => qt_args.push(a.clone()),
            _ => urls.push(a.clone()),
        }
    }
    // (Without --profile it's the default one; `--profile default` says that too.)
    profile = named_profile(&profile);
    // A profile is a folder by that name among the profiles: a name, not a path out of them.
    if profile.is_empty() || profile.starts_with('.') || profile.contains(['/', '\\', '\0']) {
        eprintln!("opus-wb: “{profile}” isn't a profile's name");
        std::process::exit(2);
    }
    if pick {
        // (The picker goes by the parental controls too.)
        parental_check();
        pick_profile(&qt_args, pick_opens);
    }
    if let Some(profile) = ask_password {
        ask_parent_password(&qt_args, &profile, parental_changed);
    }
    // A pass from the opus-wb that started this one (parental controls). It's for this
    // start only: what this opus-wb starts doesn't get it.
    let mut pass = std::env::var(opus_wb_core::parental::PASS_VARIABLE).ok();
    std::env::remove_var(opus_wb_core::parental::PASS_VARIABLE);
    // A link handed to the only opus-wb that's open joins what's open already: nothing new opens.
    let mut joins = false;
    let mut integrity = None;
    if private {
        // A folder of its own, gone when this opus-wb ends. With something random in its
        // name: by the process id alone, a folder left by an opus-wb that crashed was the
        // next one's that got the same id,
        // with what was allowed and stored in it. And what such runs left is cleared.
        if let Ok(base) = opus_wb_core::paths::base_dir() {
            opus_wb_core::profiles::sweep_private(&base, std::time::Duration::from_secs(60));
        }
        profile = format!("private-{}-{}", std::process::id(), &opus_wb_core::config::secret()[..8]);
    } else if !chosen {
        let profiles = opus_wb_core::profiles::Profiles::open().ok();
        // A link clicked in another application goes to the opus-wb that's open,
        // rather than asking about it each time.
        let open = profiles.as_ref().filter(|_| !urls.is_empty()).and_then(|p| p.only_open());
        if let Some(name) = open {
            profile = name;
            joins = true;
        } else if profiles.is_some_and(|p| p.should_ask()) {
            integrity = Some(parental_check());
            match ask_for_profile() {
                Some((name, picked_pass)) => {
                    profile = name;
                    pass = picked_pass.or(pass);
                }
                None => return,
            }
        }
    }
    if !joins {
        parental_gate((!private).then_some(profile.as_str()), pass, integrity.unwrap_or_else(parental_check));
    }
    if factory {
        factory_reset(&profile, private);
    }
    if !private {
        let options = state::NO_PLUGINS.load(std::sync::atomic::Ordering::Relaxed) || state::DEBUG.load(std::sync::atomic::Ordering::Relaxed);
        let instance = claim_profile(&profile, &urls, qt_args.len() > 1 || options);
        *state::INSTANCE.lock().unwrap_or_else(|e| e.into_inner()) = instance;
    }
    crash::start(&profile, private);
    if let Err(e) = state::init(&profile, urls, private) {
        eprintln!("opus-wb: cannot open profile {profile}: {e}");
        std::process::exit(1);
    }
    // (A private run's folder is marked as in use while this opus-wb lives, so the next
    // one's clearing up leaves it: kept for good, the lock ends with the process.)
    if private {
        std::mem::forget(opus_wb_core::profiles::lock(state::app().shared.profile.root()));
    }

    // Chromium flags: GPU rasterization, overlay scrollbars
    // ("appearance.overlayScrollbars"; js/scrollbars.js extends them to pages
    // that style their own) and the proxy ("privacy.proxy"). Flags the user
    // gives in QTWEBENGINE_CHROMIUM_FLAGS come last, so they win.
    //
    // Chromium's own media player on the bus stays off: it would be a second entry
    // beside the Plasma Integration plugin's, one the desktop can't connect to opus-wb's
    // window, and it knows nothing of private windows. So with the plugin off, nothing
    // of what plays reaches the desktop.
    //
    // FedCM (signing in with an account of another site through the browser's own
    // prompt) stays off too: QtWebEngine offers it to pages but has no prompt to show,
    // so it is dismissed at once. Google's "Continue with Google" took that path and did
    // nothing ("Prompt dismissed", issue #3); without FedCM it opens its sign-in window.
    {
        let s = state::app().shared.settings();
        let mut flags = vec!["--enable-gpu-rasterization".to_owned(), "--disable-features=HardwareMediaKeyHandling,FedCm".to_owned()];
        if s.get_bool("appearance.overlayScrollbars") {
            flags.push("--enable-features=FluentOverlayScrollbar".into());
        }
        // One route for the pages and for opus-wb's own requests (opus_wb_core::net).
        let route = opus_wb_core::net::Route::from_settings(
            &s.get_str("privacy.proxy"),
            &s.get_str("privacy.proxyType"),
            &s.get_str("privacy.proxyHost"),
            s.get_i64("privacy.proxyPort"),
        );
        if route == opus_wb_core::net::Route::Broken {
            eprintln!("opus-wb: the proxy that is set can't be used: nothing is loaded until it is put right");
            let mut notice = state::STARTUP_NOTICE.lock().unwrap_or_else(|e| e.into_inner());
            if notice.is_empty() {
                *notice = "A proxy is switched on in Settings → Privacy, but its address or port can't be used. Nothing is loaded until that is put right, or the proxy switched off: opus-wb then needs a restart.".into();
            }
        }
        flags.extend(route.chromium_flags());
        opus_wb_core::net::set_route(route);
        // A child's profile with safe search: the search engines' names lead to the
        // addresses they keep for safe search that can't be switched off.
        if state::app().parental.restrictions().is_some_and(|r| r.safe_search) {
            flags.push(format!("--host-resolver-rules=\"{}\"", opus_wb_core::parental::safe_search_resolver_rules()));
        }
        // Widevine that the user had opus-wb download (widevine.rs).
        if let Some(path) = widevine::path_for_qtwebengine() {
            flags.push(format!("--widevine-path=\"{}\"", path.display()));
        }
        if let Ok(user) = std::env::var("QTWEBENGINE_CHROMIUM_FLAGS") {
            flags.push(user);
        }
        std::env::set_var("QTWEBENGINE_CHROMIUM_FLAGS", flags.join(" "));
    }
    // Spelling dictionaries: QtWebEngine looks beside its own Qt; the
    // system's are found (util.rs) and named to it.
    if std::env::var_os("QTWEBENGINE_DICTIONARIES_PATH").is_none() {
        if let Some(dir) = opus_wb_core::util::spell_dictionary_dir() {
            std::env::set_var("QTWEBENGINE_DICTIONARIES_PATH", dir);
        }
    }

    let args: Vec<CString> = qt_args.into_iter().map(|a| CString::new(a).unwrap_or_default()).collect();
    let mut argv: Vec<*mut c_char> = args.iter().map(|a| a.as_ptr() as *mut c_char).collect();
    argv.push(std::ptr::null_mut());
    // The strings must outlive the QApplication.
    std::mem::forget(args);
    ffi::set_wheel_pixels(state::app().shared.settings().get_i64("web.wheelScrollPixels"));
    ffi::set_touchpad_speed(state::app().shared.settings().get_i64("web.touchpadSpeed"));
    let version = concat!(env!("CARGO_PKG_VERSION"), "\0").as_ptr().cast();
    // SAFETY: C++'s entry point, with the C signature declared above; `argv` holds as many
    // NUL-terminated strings as it says and a null after them, never freed (forgotten, as
    // Qt keeps them), and `version` is a NUL-terminated static.
    let code = unsafe { opus_wb_bootstrap((argv.len() - 1) as c_int, argv.as_mut_ptr(), version) };
    sealed::save_all(true);
    crash::clean_exit();
    if private {
        let _ = std::fs::remove_dir_all(state::app().shared.profile.root());
    }
    opus_wb_core::util::remove_private_temp_dir();
    if kwebview::engine_left_running() {
        // Everything of opus-wb's own is saved by now. See `kwebview::engine_left_running`.
        use std::io::Write;
        let _ = std::io::stdout().flush();
        let _ = std::io::stderr().flush();
        // SAFETY: ends the process at once; everything of opus-wb's that must be saved is.
        unsafe { libc::_exit(code) }
    }
    std::process::exit(code);
}

/// Takes the profile, or if an opus-wb has it, gives it the URLs and ends here. If that
/// opus-wb is from before it could be told (no socket), this one runs beside it, so that
/// what was asked to open still opens. If it listens but didn't answer, this one ends
/// instead: two of them on one profile overwrite each other's data, and that's worse
/// than an address not opening.
fn claim_profile(profile: &str, urls: &[String], ignored_options: bool) -> Option<opus_wb_core::instance::Instance> {
    use opus_wb_core::instance::{claim, hand_off, has_listener, Request};
    let root = match opus_wb_core::Profile::open(profile) {
        Ok(p) => p.root().to_owned(),
        Err(e) => {
            eprintln!("opus-wb: cannot open profile {profile}: {e}");
            std::process::exit(1);
        }
    };
    if let Some(instance) = claim(&root) {
        return Some(instance);
    }
    let token = std::env::var("XDG_ACTIVATION_TOKEN").unwrap_or_default();
    match hand_off(&root, &Request { urls: urls.to_vec(), token }) {
        Ok(()) => {
            if ignored_options {
                eprintln!("opus-wb: profile {profile} is open in a running opus-wb, which went on as it was: close it to start with other options");
            }
            std::process::exit(0);
        }
        Err(e) => {
            // (What looked at the lock only for a moment may have been in the way.)
            if let Some(instance) = claim(&root) {
                return Some(instance);
            }
            if has_listener(&root) {
                eprintln!("opus-wb: profile {profile} is open in a running opus-wb, which didn't take this ({e}): try again, or close it first");
                std::process::exit(1);
            }
            log::warn!("profile {profile} is in use by an opus-wb that can't be told to open anything (an older version?), so this one runs beside it");
            None
        }
    }
}

/// `--factory`, before anything reads the settings: they may be what's broken.
fn factory_reset(profile: &str, private: bool) {
    if private {
        eprintln!("opus-wb: --factory does nothing with --private, which starts from the defaults anyway");
        return;
    }
    if opus_wb_core::profiles::Profiles::open().is_ok_and(|p| p.in_use(profile)) {
        eprintln!("opus-wb: profile {profile} is in use by a running opus-wb: close it first, then use --factory");
        std::process::exit(1);
    }
    let saved = opus_wb_core::Profile::open(profile).and_then(|p| opus_wb_core::backup::factory_reset(&p));
    let notice = match saved {
        Ok(Some((import, original))) => {
            eprintln!("opus-wb: default settings. Yours are saved in {}, to bring back with Settings → General → Import Settings (and all of them, as they were, in {}).", import.display(), original.display());
            format!("Default settings. Yours are saved in {}", import.display())
        }
        Ok(None) => {
            eprintln!("opus-wb: profile {profile} already has the default settings");
            "opus-wb already had its default settings".to_owned()
        }
        Err(e) => {
            eprintln!("opus-wb: couldn't save the settings of profile {profile}, so they weren't changed: {e}");
            std::process::exit(1);
        }
    };
    *state::STARTUP_NOTICE.lock().unwrap_or_else(|e| e.into_inner()) = notice;
}

#[cfg(test)]
mod tests {
    #[test]
    fn a_proxy_from_the_settings_adds_no_switch_of_its_own() {
        use opus_wb_core::net::Route;
        assert_eq!(Route::from_settings("manual", "http", " proxy.lan ", 3128).chromium_flags(), vec!["--proxy-server=http://proxy.lan:3128"]);
        for bad in ["1.2.3.4 --no-sandbox", "a\t--remote-debugging-port=9222", "--no-sandbox", "a;b", "a/b"] {
            let flags = Route::from_settings("manual", "http", bad, 8080).chromium_flags();
            assert!(flags.len() == 1 && !flags[0].contains(' ') && !flags[0].contains("sandbox") && !flags[0].contains("debugging"), "{bad}: {flags:?}");
        }
    }
}
