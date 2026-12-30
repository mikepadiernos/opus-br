# Feature comparison: Opus BR, Chrome, Firefox

Desktop features, compared on Linux (Opus BR's only platform).

**Legend:** ✅ built in · ⚠️ partial, hidden or experimental, or only through an extension · ❌ no

The **Opus BR** column reflects Opus BR 0.1.0, which is based on Kite 1.1.15 (2026-12-30).
The **Chrome** and **Firefox** columns reflect their stable releases as known in mid-2026. Both
ship changes every four weeks, so check the newest versions before relying on a single row.

## Platform

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Rendering engine | QtWebEngine (Chromium 140); kweb (Servo, experimental, opt-in) | Blink (latest Chromium) | Gecko | Opus BR's QtWebEngine trails Chrome by several releases. kweb is Opus BR's own engine in Rust on Servo, per tab, off by default. |
| Operating systems | Linux | Windows, macOS, Linux, ChromeOS | Windows, macOS, Linux | |
| Mobile apps | ❌ | ✅ | ✅ | |
| Open source | ✅ | ⚠️ | ✅ | Chromium is open source; Chrome adds closed parts. |
| UI toolkit | Qt/Kirigami (KDE) | Custom (Views) | Custom (XUL/HTML) | |

## Tabs and windows

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Tab bar above the address bar | ✅ | ✅ | ✅ | |
| Tab bar below the address bar | ✅ | ❌ | ⚠️ | Firefox: only with userChrome.css. |
| Tab bar below the page | ✅ | ❌ | ⚠️ | Firefox: only with userChrome.css. |
| Vertical tabs, left side | ✅ | ⚠️ | ✅ | Chrome's vertical tabs are experimental. |
| Vertical tabs, right side | ✅ | ❌ | ✅ | |
| Vertical tabs that shrink to icons and open under the pointer | ✅ | ⚠️ | ✅ | Opus BR: an option; the page keeps its width. Chrome's vertical tabs are experimental. |
| Hide the tab bar with a single tab | ✅ | ❌ | ⚠️ | Firefox: only through userChrome.css. |
| Tab groups (name, colour, collapse) | ✅ | ✅ | ✅ | |
| Groups as a folder tree in vertical tabs | ✅ | ❌ | ❌ | IDE-style headers, indentation, guide lines. |
| Drag whole groups | ✅ | ✅ | ✅ | |
| Split view (two pages side by side) | ✅ | ✅ | ⚠️ | Recent in Chrome; Firefox's is new or in testing. |
| Split tab bar per pane | ✅ | ❌ | ❌ | Each pane gets its own strip of tabs. |
| "Open link in new split tab" | ✅ | ✅ | ⚠️ | |
| Drag a tab out to a window of its own | ✅ | ✅ | ✅ | Opus BR opens the page again in the new window. |
| Select several tabs (Ctrl/Shift+click) | ✅ | ✅ | ✅ | |
| Pinned tabs | ✅ | ✅ | ✅ | |
| Mute tab | ✅ | ✅ | ✅ | |
| Container tabs (separate cookies) | ✅ | ❌ | ⚠️ | Firefox: through Mozilla's Multi-Account Containers add-on. Chrome uses profiles instead. |
| Reopen closed tabs and windows | ✅ | ✅ | ✅ | |
| List all tabs / tab search | ✅ | ✅ | ✅ | Opus BR searches the tabs of all windows by title and address. |
| Tree-style nested tabs | ✅ | ❌ | ⚠️ | Opus BR: an option for vertical lists. Firefox: through an add-on. |
| Drop links, images or text on the tab bar | ✅ | ✅ | ✅ | Opus BR also shows a hidden tab bar while dragging. |
| Session restore | ✅ | ✅ | ✅ | Opus BR also keeps split view and tab groups. |
| Named sessions | ✅ | ❌ | ❌ | Chrome and Firefox need an extension. Opus BR also sends single tabs to a saved session. |
| Command palette (find any action or setting by typing) | ✅ | ⚠️ | ⚠️ | Opus BR: also switches settings. Chrome and Firefox: some actions from the address bar. |
| Search in settings | ✅ | ✅ | ✅ | Opus BR: also the choices and hints of each setting. |
| Unload inactive tabs (memory saver) | ✅ | ✅ | ✅ | Opus BR: after 10 minutes unseen by default (adjustable), or from the tab menu. |
| Picture-in-picture video | ⚠️ | ✅ | ✅ | Opus BR: address bar button, video menu, Ctrl+Shift+]. In kweb also for videos in frames and with the page API; in QtWebEngine neither. |
| Profiles | ✅ | ✅ | ✅ | Opus BR: a picker at startup and a Profiles menu; each runs in its own process. |
| Parental controls (child profiles) | ✅ | ⚠️ | ❌ | Opus BR: a child's profile blocks adult sites by lists, enforces safe search and takes a parent password to leave. Chrome: supervised accounts through Google's Family Link. Firefox: only follows the system's parental controls. |
| Private windows | ✅ | ✅ | ✅ | Opus BR's are purple, bars and title bar, unless switched off, and on KDE Plasma kept out of screenshots and screen recordings. |

## Address bar and navigation

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Suggestions from history and bookmarks | ✅ | ✅ | ✅ | |
| Search suggestions | ✅ | ✅ | ✅ | |
| Several search engines, shortcuts | ✅ | ✅ | ✅ | |
| Bookmark keywords | ✅ | ⚠️ | ✅ | Chrome uses site search shortcuts instead. |
| Site info popup with permissions | ✅ | ✅ | ✅ | |
| Page info window (technical details, media, all permissions, security) | ✅ | ❌ | ✅ | Chrome has the site popup and its settings page only. |
| A site as the handler of links like `mailto:` (asked once, the answer kept) | ✅ | ✅ | ✅ | |
| Per-site settings button in the address bar | ✅ | ❌ | ❌ | Opus BR's gear opens the site's own settings. |
| Per-site zoom | ✅ | ✅ | ✅ | |
| Smooth scrolling setting | ✅ | ⚠️ | ✅ | Chrome: behind a flag. |
| Overlay scrollbars | ✅ | ⚠️ | ✅ | Chrome: depends on the platform. Opus BR: Chromium's overlay style plus reveal near the edge. |

## Start page and customisation

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Start page with frequently visited sites | ✅ | ✅ | ✅ | Opus BR: tiles can be added, removed and reordered, or hidden. |
| Local HTML file as home page | ✅ | ⚠️ | ✅ | Chrome accepts a file: URL as the home page. |
| Local HTML file as new tab page | ✅ | ❌ | ❌ | Chrome and Firefox need an extension. |
| Start page copy kept in the browser, live reload on save | ✅ | ❌ | ❌ | |
| Customisable toolbar | ✅ | ⚠️ | ✅ | Chrome: pinning a few buttons only. |
| Customisable keyboard shortcuts | ✅ | ❌ | ⚠️ | Firefox: extension commands only. Opus BR: every browser action. |
| Classic menu bar | ✅ | ❌ | ✅ | Opus BR and Firefox show it briefly on Alt. |
| Bookmarks toolbar | ✅ | ✅ | ✅ | |
| Follows the desktop theme (KDE/Breeze) | ✅ | ⚠️ | ⚠️ | Chrome has a "GTK/Qt" theme option; Firefox follows GTK. |
| Browser themes | ❌ | ✅ | ✅ | Opus BR follows the KDE colour scheme instead. |
| Per-site forced dark mode | ✅ | ❌ | ❌ | Chrome and Firefox: only global or through extensions. |
| Per-site custom CSS | ✅ | ❌ | ⚠️ | Firefox: userContent.css, which isn't per site. |
| Per-site custom JavaScript | ✅ | ❌ | ❌ | Chrome and Firefox need a userscript extension. |
| Choose the languages pages are asked for | ✅ | ✅ | ✅ | Opus BR: your system's, or a list of your own in Settings. |

## Privacy and security

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Third-party cookies blocked by default | ✅ | ❌ | ✅ | Firefox partitions them (Total Cookie Protection). |
| Per-site cookie rules (allow, block, until close) | ✅ | ✅ | ✅ | |
| Clear data on exit | ✅ | ✅ | ✅ | |
| Cookies encrypted on disk | ✅ | ✅ | ❌ | Opus BR and Chrome on Linux: the key in the desktop's wallet. Firefox keeps them in plain text. |
| Global Privacy Control | ✅ | ❌ | ✅ | |
| Do Not Track | ✅ | ✅ | ⚠️ | Firefox removed the setting in favour of GPC. |
| Remove tracking parameters from URLs | ✅ | ❌ | ✅ | Firefox: in strict tracking protection. |
| Block link click pings | ✅ | ❌ | ✅ | Firefox doesn't send them by default. |
| Generic user agent (no engine token) | ✅ | ✅ | ✅ | Opus BR drops QtWebEngine's rare token. |
| Choose the user agent, for all sites or one | ✅ | ⚠️ | ⚠️ | Opus BR: common browsers or your own, in Settings and Site Settings; pages see the same, without client hints. Chrome: a command-line flag or an extension. Firefox: `about:config` for all sites, an extension per site. |
| Fingerprinting protection | ✅ | ⚠️ | ✅ | Opus BR: canvas/WebGL/audio noise and generic hardware, turned on per site. Firefox: known fingerprinters blocked, more in strict mode. Chrome: limited. |
| WebRTC local IP protection | ✅ | ⚠️ | ✅ | Chrome hides local IPs with mDNS; no setting. |
| HTTPS-only mode | ✅ | ✅ | ✅ | |
| DNS over HTTPS | ✅ | ✅ | ✅ | |
| Proxy settings in the browser | ✅ | ❌ | ✅ | Chrome uses the system's. Opus BR needs a restart. |
| DNS prefetching off by default | ✅ | ❌ | ❌ | |
| Site permissions (camera, location, …) | ✅ | ✅ | ✅ | |
| Screen Wake Lock permission | ✅ | ✅ | ✅ | |
| Certificate error pages | ✅ | ✅ | ✅ | |
| Safe Browsing (malware/phishing lists) | ✅ | ✅ | ✅ | Opus BR: opt-in; Google (own API key) or open lists checked locally |
| Sandboxed site processes | ✅ | ✅ | ✅ | All three isolate sites in separate processes. |

## Content blocking

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Built-in ad and tracker blocking | ✅ | ❌ | ⚠️ | Opus BR uses EasyList/EasyPrivacy. Chrome only blocks "abusive" ads; Firefox blocks trackers, not ads. |
| Per-site blocking switch | ✅ | ❌ | ✅ | |
| Custom filter rules | ✅ | ❌ | ❌ | |
| Full uBlock Origin (blocking webRequest) | ✅ | ❌ | ✅ | Chrome only allows uBlock Origin Lite (Manifest V3). |

## Extensions

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Extension store | addons.mozilla.org | Chrome Web Store | addons.mozilla.org | Opus BR installs Firefox add-ons. |
| Manifest V2 | ✅ | ❌ | ✅ | |
| Manifest V3 | ✅ | ✅ | ✅ | |
| API coverage | ⚠️ | ✅ | ✅ | Opus BR has 30+ namespaces but no `find`, `dns`, themes or `filterResponseData`. |
| Extensions in private windows | ⚠️ | ⚠️ | ⚠️ | All three: off by default, allowed per extension. |
| Unified extensions panel with pin/unpin | ✅ | ✅ | ✅ | |
| Extension sidebars | ✅ | ✅ | ✅ | |

## Bookmarks, history and downloads

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Bookmark manager | ✅ | ✅ | ✅ | Opus BR uses Falkon-compatible files. |
| History manager | ✅ | ✅ | ✅ | |
| Bookmarks and history sidebar | ✅ | ⚠️ | ✅ | Chrome's side panel has bookmarks and reading list. |
| Delete single pages from the history sidebar | ✅ | ❌ | ✅ | Chrome's history side panel varies by version. |
| Bookmark import and export | ✅ | ✅ | ✅ | Opus BR imports HTML (as Chrome and Firefox export it) or Falkon's bookmarks.json, and exports HTML. |
| Import straight from an installed browser | ⚠️ | ✅ | ✅ | Opus BR: bookmarks, on the welcome page of a new profile (`opus:welcome`); anything else needs an exported file. |
| Download manager | ✅ | ✅ | ✅ | Opus BR: a panel on the toolbar button and the list in the Library. |
| Go on with a download that broke off | ✅ | ✅ | ✅ | Opus BR: tried again by itself a few times (a setting), then "Try again" in the list; from where it broke off where the server allows, else from the start. |
| Ask before closing with downloads under way | ✅ | ✅ | ✅ | Opus BR: a setting, on by default. |
| Show a downloaded file in the file manager, selected | ✅ | ✅ | ✅ | |
| Hand downloads to an external download manager | ✅ | ⚠️ | ⚠️ | Opus BR: a program and its arguments, as in Falkon. Chrome and Firefox: through an extension. |
| Printing with the system dialog | ✅ | ⚠️ | ✅ | Chrome has its own print preview, with the system dialog a step away. |
| PDF documents shown in the tab | ✅ | ✅ | ✅ | Opus BR and Chrome: Chromium's viewer. Firefox: PDF.js. All three can download them instead. |
| Ask where to save | ✅ | ✅ | ✅ | |
| Reading list | ❌ | ✅ | ❌ | |

## Passwords and forms

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Password manager | ✅ | ✅ | ✅ | |
| Logins and form autofill in frames | ✅ | ✅ | ✅ | Opus BR: another site's frame only fills when picked. |
| KDE Wallet storage | ✅ | ✅ | ❌ | Opus BR shares logins with Falkon. |
| Master password / primary password | ✅ | ❌ | ✅ | |
| Password import/export (CSV) | ✅ | ✅ | ✅ | Opus BR also reads Bitwarden CSV and Falkon XML. |
| Password generator | ✅ | ✅ | ✅ | |
| Passkeys (WebAuthn) | ⚠️ | ✅ | ✅ | Opus BR: those kept in a password manager extension (checked with Bitwarden); none of its own, nor security keys. |
| Address and card autofill | ⚠️ | ✅ | ✅ | Opus BR: addresses and contact details (encrypted), no cards. |

## Accounts and services

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Sync between devices | ❌ | ✅ | ✅ | |
| Built-in translation | ⚠️ | ✅ | ✅ | Opus BR: selected text, on the device with Firefox's models (the Translate plugin, off by default); not whole pages. Firefox translates on the device. |
| Reader view | ✅ | ⚠️ | ✅ | Chrome has a reading mode side panel. Opus BR uses Firefox's extraction library. |
| Screenshots | ❌ | ⚠️ | ✅ | |
| AI assistant | ❌ | ✅ | ⚠️ | Firefox: a sidebar for a chosen chatbot. |
| Casting to TVs | ❌ | ✅ | ❌ | |
| Install sites as apps (PWA) | ❌ | ✅ | ⚠️ | |

## Developers

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Developer tools | ✅ | ✅ | ✅ | Opus BR has Chromium's DevTools; tabs shown by kweb have Opus BR's own: console with source maps, elements with a font viewer, network, storage, sources, performance, rulers, layout grids, guides, measuring over the page (as PixelSnap does) and device sizes. No script debugger in kweb's. |
| View page source | ✅ | ✅ | ✅ | |
| Console logging to a terminal | ✅ | ⚠️ | ⚠️ | Opus BR routes page and extension consoles to `RUST_LOG`. |
| Crash reports | ✅ | ✅ | ✅ | Opus BR keeps its log and the last crash on the computer and shows it after the crash; Chrome and Firefox send theirs to Google and Mozilla, if allowed. |

## Desktop integration (Linux / KDE)

| Feature | Opus BR | Chrome | Firefox | Notes |
|---|---|---|---|---|
| Native KDE look (Breeze, Kirigami) | ✅ | ❌ | ❌ | |
| KDE notifications | ✅ | ✅ | ✅ | |
| Screen kept on through the desktop's screensaver API | ✅ | ✅ | ✅ | |
| KDE file dialogs | ✅ | ⚠️ | ⚠️ | Chrome and Firefox: through the desktop portal. |

## Summary

**Where Opus BR goes further:**
- Tab bar anywhere: above, between, below, or vertical on either side.
- Split view with a tab strip for each side.
- Tab groups drawn as a file tree in vertical lists, and optional tree-style tabs without an add-on.
- Per-site dark mode, CSS, JavaScript and fingerprint protection.
- Built-in container tabs and built-in ad blocking.
- Full uBlock Origin on a Chromium engine, which Chrome itself no longer allows.
- Local start pages kept in the browser with live reload.
- Native KDE integration, including sharing KDE Wallet logins with Falkon.

**Where Opus BR lags:**
- Its engine trails Chrome (its own, kweb, is still experimental), and it runs only on Linux.
- No sync or card autofill, and translation of selected text only; passkeys only through a password manager extension.
- No browser themes.
- Its extension API coverage is narrower than Firefox's.
