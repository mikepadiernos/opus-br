# Building and developing Opus BR

The checks a change has to pass and the conventions are in [CONTRIBUTING.md](../CONTRIBUTING.md).

## Building

Requirements: Rust (rustup), Qt ≥ 6.9 with QtWebEngine (Core + Quick runtime), Kirigami (KF6),
qqc2-desktop-style. QtWebEngineQuick *development* headers are optional. For kweb (Opus BR's own engine,
built by default): clang, cmake, Python, gperf and GStreamer's development files.

```sh
crates/kweb/servo-patches/prepare.sh      # once: kweb's Servo crates, pdf.js, parakeet.cpp (docs/kweb-engine/kweb.md, Building)
cargo build --release
./target/release/opus-br [URL...]            # --profile NAME, --private, --debug
cargo test --workspace && node --test crates/opus-br-core/src/webext/js/*.test.js crates/opus-br/qml/*.test.js crates/opus-br/plugins/*/*.test.js
```

Developer tools:

```sh
cargo run -p opus-br-core --example amo-install -- darkreader          # install an add-on headlessly
cargo run -p opus-br-core --example dnr-check -- <ext-dir> <url>       # evaluate DNR rulesets
```

### AppImage

```sh
packaging/appimage/build-appimage.sh            # release build + bundle → dist/opus-br-<version>-<arch>.AppImage
packaging/appimage/build-appimage.sh --no-build # bundle the existing target/release/opus-br
packaging/appimage/build-appimage.sh --pgo      # built with a profile, as the releases are: twice as long to build, a little faster
```

The script first asks what to do with the result: keep it as a standalone file in `dist/`, or install
it for your user, without root. `--standalone` and `--install` answer in advance, and without a
terminal it stays standalone.

Installing copies the AppImage to `~/.local/bin/opus-br` (`OPUS_BR_INSTALL_PATH` picks another path) and adds
`~/.local/share/applications/io.github.mikepadiernos.opus-br.desktop` and
`~/.local/share/icons/hicolor/scalable/apps/io.github.mikepadiernos.opus-br.svg`. Opus BR is then in the application menu,
and can be chosen as the default browser in the system settings. To uninstall, delete those three files.

If an Opus BR AppImage is already installed, the choice is to update it instead: it's looked for in
`~/.local/bin`, `~/bin`, `~/Applications`, `~/AppImages` and `~/.appimages`, and through your desktop
files, so one integrated by AppImageLauncher is found. Each one is replaced where it is, keeping its
file name, even if that has the old version in it. Copies elsewhere, like the ones in `dist/`, are left alone.

To install an AppImage you already have, without building:

```sh
packaging/appimage/install-appimage.sh dist/opus-br-<version>-<arch>.AppImage
```

Bundles Qt, QtWebEngine and the KDE QML modules Opus BR uses (including the `org.kde.desktop` style,
Kirigami's desktop platform plugin and the Wayland client plugins) with
[linuxdeploy](https://github.com/linuxdeploy/linuxdeploy) and linuxdeploy-plugin-qt. Both are
downloaded into `target/appimage-tools` on first use; set `LINUXDEPLOY` / `LINUXDEPLOY_PLUGIN_QT`
to use your own copies, and `QMAKE` to pick the Qt to bundle. The AppImage's own icon (`.DirIcon`) is
a PNG made from the SVG with `rsvg-convert` or Inkscape; with neither installed the build says so and
leaves it out.

The AppImage says where a newer one is found (`gh-releases-zsync`, this project's newest release on
GitHub, pre-releases included), so [AppImageUpdate](https://github.com/AppImageCommunity/AppImageUpdate)
and similar tools can update it. They fetch it through `dist/opus-br-<version>-<arch>.AppImage.zsync`,
which the build writes and a release has to carry beside the AppImage. `LDAI_UPDATE_INFORMATION` sets
another place, and leaves it out when empty.

The AppImage also carries the build system's glibc and what's tied to it, in `usr/glibc`, and runs on
those on systems with an older glibc. Everywhere else it uses the system's, as its graphics drivers
can need a newer one. Graphics, X11 and sound libraries always come from the system. `OPUS_BR_OWN_GLIBC=1`
or `0` forces either way, for testing.

An AppImage needs FUSE to open itself. Where there is none (it says "Cannot mount AppImage"), it can
run unpacked instead:

```sh
APPIMAGE_EXTRACT_AND_RUN=1 ./opus-br-<version>-x86_64.AppImage
```

The unpacked files, some 900 MB, stay in `/tmp`, or where `TMPDIR` says, for the next start.

### Flatpak

```sh
flatpak-builder --user --install --install-deps-from=flathub --force-clean build-flatpak flatpak/io.github.mikepadiernos.opus-br.yml
flatpak run io.github.mikepadiernos.opus-br
```

The manifest, `flatpak/io.github.mikepadiernos.opus-br.yml`, builds on the KDE runtime and Flathub's QtWebEngine base app
(the runtime has no QtWebEngine of its own), with Rust from the SDK's extension. The build is offline:
`flatpak/cargo-sources.json` lists every crate, and has to be made again after `Cargo.lock` changes,
with `flatpak/update-cargo-sources.py`. yt-dlp, for the Video Download plugin, is bundled, as nothing
outside the sandbox can be run. The Hello application style is built in, pinned to a release of Hello:
`flatpak/update-hello.py` moves it to Hello's latest.

Publishing a release on GitHub runs `.github/workflows/flatpak.yml`: it builds the Flatpak, attaches
`opus-br.flatpak` to the release, and publishes the repository that installed copies update from to
GitHub Pages, with `flatpak/make-site.sh`. The repository is signed when the secret
`FLATPAK_GPG_PRIVATE_KEY` holds a GPG private key.

It also runs `.github/workflows/appimage.yml`, which builds the AppImage with the script above in an
openSUSE Tumbleweed container and attaches it to the release with its `.zsync` file. ffmpeg there is
Packman's, as on the desktop the AppImages used to be made on, so that they play the same video. The
script bundles what the system has and says nothing about what it hasn't, so the workflow looks for one
of each kind of thing in the result, starts it, and keeps a list of the AppImage's files as an artifact
of the run, for comparing one build with another.

Every push to `develop`, `review` or `main` and every pull request runs `.github/workflows/ci.yml`: the test command above in
the same Tumbleweed container, rustfmt on Opus BR's Rust code (`rustfmt.toml`), and `cargo audit`, which
checks `Cargo.lock` against RustSec's advisories (also weekly, as advisories come out without a push).

## Architecture

Developer documentation is in [docs/](../README.md): the architecture in detail, where each part
of the interface is defined, and how to write and install native plugins, with an example. For a
short version that doesn't expect you to know Rust or QML, start with
[Opus BR in plain words](../philosophy/explanation.md).

```
crates/opus-br-core   pure Rust, unit-tested, no Qt
  history, bookmarks (Falkon bookmarks.json format), browsedata.db (Falkon schema),
  sessions, search engines + location-bar logic, site settings, downloads, settings,
  adblock (Brave's engine, EasyList/EasyPrivacy, cached compiled engine),
  privacy (tracking-parameter stripping, HTTPS-only upgrades), startpage (custom start pages),
  safebrowsing (Google Update API v4 + open lists)
  parental (child profiles, the parent password, the site filter and its lists)
  webext/  amo (AMO API client, sha256-verified downloads), xpi, registry,
           manifest (MV2+MV3), i18n, match patterns, storage, dnr,
           runtime (the WebExtension API backend), scripts + js/ (browser.* API)
crates/opus-br-bus    the way to the D-Bus buses, also through the bus proxies of older Flatpaks
crates/opus-br        the application
  src/  cxx-qt QML singletons `Browser` and `Extensions`, C ABI for the glue
  cpp/  thin C++: QtWebEngine init, moz-extension:/opus-br: scheme handlers,
        request interceptor, cookie store hooks and filter, DNS over HTTPS,
        input filter (menu bar on Alt, drags over the window, scrollbar reveal)
  src/js/  page scripts (Screen Wake Lock and Web MIDI shims, scrollbar styling, fingerprint protection)
  icons/   Opus BR's own icons (a fallback icon theme in the resources)
  qml/  UI: windows, tabs and tab groups, split view, location bar, menus, library,
        downloads, preferences, extensions window (Kirigami / Breeze)
```

### How WebExtensions work

QtWebEngine's built-in Chromium extension support only covers a handful of APIs
(no `tabs`, `windows`, `menus`, `browserAction`, …), so Opus BR implements the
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

