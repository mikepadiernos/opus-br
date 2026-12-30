# Building and developing `opus-wb`

The checks a change has to pass and the conventions are in [CONTRIBUTING.md](../CONTRIBUTING.md).

## Building

Requirements: Rust (rustup), Qt ≥ 6.9 with QtWebEngine (Core + Quick runtime), Kirigami (KF6),
qqc2-desktop-style. QtWebEngineQuick *development* headers are optional. For kweb (Kite's web engine,
built by default): clang, cmake, Python, gperf and GStreamer's development files.

```sh
crates/kweb/servo-patches/prepare.sh      # once: kweb's Servo crates, pdf.js, parakeet.cpp (docs/kweb-engine/kweb.md, Building)
cargo build --release
./target/release/opus-wb [URL...]            # --profile NAME, --private, --debug
cargo test --workspace && node --test crates/opus-wb-core/src/webext/js/*.test.js crates/opus-wb/qml/*.test.js crates/opus-wb/plugins/*/*.test.js
```

`./install.sh` does the same and installs the build; see
[getting started](../guides/getting-started.md#install). `scripts/install-test.sh` tests it without a
build, with stand-ins for Cargo, Qt and the desktop's tools.

Developer tools:

```sh
cargo run -p opus-wb-core --example amo-install -- darkreader          # install an add-on headlessly
cargo run -p opus-wb-core --example dnr-check -- <ext-dir> <url>       # evaluate DNR rulesets
```

### Continuous integration

Every push to `develop`, `review` or `main` and every pull request runs `.github/workflows/ci.yml`: the test command above in
an openSUSE Tumbleweed container, and rustfmt on `opus-wb`'s Rust code (`rustfmt.toml`).

## Architecture

Developer documentation is in [docs/](../README.md): the architecture in detail, where each part
of the interface is defined, and how to write and install native plugins, with an example. For a
short version that doesn't expect you to know Rust or QML, start with
[`opus-wb` in plain words](../philosophy/explanation.md).

```
crates/opus-wb-core   pure Rust, unit-tested, no Qt
  history, bookmarks (Falkon bookmarks.json format), browsedata.db (Falkon schema),
  sessions, search engines + location-bar logic, site settings, downloads, settings,
  adblock (Brave's engine, EasyList/EasyPrivacy, cached compiled engine),
  privacy (tracking-parameter stripping, HTTPS-only upgrades), startpage (custom start pages),
  safebrowsing (Google Update API v4 + open lists)
  parental (child profiles, the parent password, the site filter and its lists)
  webext/  amo (AMO API client, sha256-verified downloads), xpi, registry,
           manifest (MV2+MV3), i18n, match patterns, storage, dnr,
           runtime (the WebExtension API backend), scripts + js/ (browser.* API)
crates/opus-wb-bus    the way to the D-Bus buses
crates/opus-wb        the application
  src/  cxx-qt QML singletons `Browser` and `Extensions`, C ABI for the glue
  cpp/  thin C++: QtWebEngine init, moz-extension:/opus-wb: scheme handlers,
        request interceptor, cookie store hooks and filter, DNS over HTTPS,
        input filter (menu bar on Alt, drags over the window, scrollbar reveal)
  src/js/  page scripts (Screen Wake Lock and Web MIDI shims, scrollbar styling, fingerprint protection)
  icons/   opus-wb's own icons (a fallback icon theme in the resources)
  qml/  UI: windows, tabs and tab groups, split view, location bar, menus, library,
        downloads, preferences, extensions window (Kirigami / Breeze)
```

### How WebExtensions work

QtWebEngine's built-in Chromium extension support only covers a handful of APIs
(no `tabs`, `windows`, `menus`, `browserAction`, …), so `opus-wb` implements the
platform itself, with Firefox semantics:

* Extensions are served from `moz-extension://<random-uuid>/`; HTML pages get the
  API injected; `web_accessible_resources` are enforced against the requesting origin.
* Background scripts run in a hidden DOM page (Firefox-style event page, also for MV3).
* Each extension's content scripts run in **their own isolated world**; Chromium does
  the `matches`/`run_at` scheduling natively. Files share one global scope as in Firefox.
* A privileged bridge world in each tab owns the QWebChannel and relays calls; each
  extension talks to it over DOM events named with a secret per-session token, so
  neither the page nor other extensions can see or forge its traffic. The token also
  authenticates every call in the Rust runtime.
* `browser.*` and `chrome.*` both return promises, and both take a callback instead (with `lastError`), as in Firefox.
* Cross-origin `fetch`/XHR from extension pages to permitted hosts bypass CORS
  (performed natively), like Firefox.
* `declarativeNetRequest` rules are evaluated in the request interceptor; blocking
  `webRequest.onBeforeRequest` listeners are asked too and can cancel or redirect.
* Content scripts in iframes reach the runtime through the extension's own origin
  (the bridge only lives in the top frame).
* A script or style sheet for a certain frame (`frameId`, `frameIds`) goes into that frame,
  if the extension has a content script there.

Supported namespaces: runtime, extension, i18n, storage (local/sync/session/managed),
tabs, windows, browserAction/action/pageAction, sidebarAction, menus/contextMenus,
scripting, contentScripts, alarms, permissions, management, commands, cookies,
webNavigation, webRequest (incl. blocking onBeforeRequest), declarativeNetRequest, history, bookmarks,
downloads, notifications, topSites, sessions, search, idle, theme, omnibox,
browsingData, identity, dom, contextualIdentities, plus read-only privacy/proxy/browserSettings stubs.

Verified with unmodified AMO add-ons: **Dark Reader** (background, storage, tabs,
content scripts, popup UI), **uBlock Origin** (blocking webRequest, scriptlets in the
page's main world, popup), **uBlock Origin Lite** (DNR blocking incl. surrogate
redirects), **Vimium** (content scripts in every frame), **Firefox Multi-Account Containers**
(containers made, changed and removed, sites that always open in one, hiding and moving their tabs).

