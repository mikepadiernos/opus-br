# Using `opus-wb`

What `opus-wb` can do, how its parts behave, and what is known not to work. Most of it was written for
[Kite](https://github.com/n4n0GH/Kite), which `opus-wb` is based on.

## Features

* **Tabs:** the tab bar above or below the address bar, below the page, or as a vertical
  list on either side (hidden with a single tab if wanted; a vertical list can shrink to its
  tabs' icons and open over the page while the pointer is on it); pinned tabs, scroll arrows and
  wheel scrolling, drag to reorder, links/images/text dropped on the bar open in new tabs.
  A tab opened from a link goes beside the tab it came from, and closing it goes back there;
  the tabs are `opus-wb`'s own, flat like Plasma Terminal's with Starkly, or, horizontal ones, drawn
  by the application style (Settings → Tabs → Tab style). Horizontal tabs can share the full width
  of the tab bar (Full-Width Tabs, there or by right-clicking the tab bar).
* **Tab size and pinned tabs:** Settings → Tabs → Tab padding gives tabs the room around their
  icon and title they have by default, Arc's sidebar's, or as many pixels across and above and
  below as you choose; the tab bar grows or shrinks with them. Pinned tabs can be a grid of
  tiles above a vertical list, as Arc's favourites are (Pinned tabs, or "Pinned Tabs in a Grid"
  by right-clicking the tab bar): as many columns as fit, sharing the list's width, or one to
  eight; drag a tile to move it. Their padding is the tabs', Arc-like, or your own, which sets
  a pinned tab's width in a row and a tile's least width and height. Horizontal tab bars keep
  pinned tabs in their row.
* **No lines (optional):** Settings → Appearance → "Hide lines, outlines, borders, and dividers"
  leaves out the ones `opus-wb` draws, also between a menu's groups. The line around the field in
  use, the marks shown while dragging, the active side of a split view, and the colours of tab
  groups and containers stay, since they say something. Buttons, most fields, and the frames of
  menus are drawn by the application style, which has settings of its own for them.
* **Corner roundness:** Settings → Appearance → Corner roundness makes the corners `opus-wb` draws
  rounder or squarer, from 0% (square) to 300%: its panels, popups, tabs, address bar, developer
  tools, and its own pages (`opus:start`, the welcome page, reader view, warnings). Round buttons
  and dots stay round. Buttons, fields, and menus are drawn by the application style, websites
  keep their own corners, and the profile picker, which opens before a profile's settings are
  read, keeps the usual ones.
* **kweb, Kite's web engine (experimental, off by default):** built in Rust on
  [Servo](https://servo.org), beside QtWebEngine. Turned on in Settings → Web Engine, or for one tab
  from the command palette ("Switch this tab's engine"); the address bar shows which engine has the
  page. Each site's pages run in a sandboxed process of their own. It takes `opus-wb`'s settings, content
  blocking, extensions (those that block requests, such as uBlock Origin, too), plugins, private
  windows and containers, saved logins, printing, spell checking and permission questions, shows
  protected video (Widevine) and does calls (WebRTC), turns speech into text on this computer, can
  be read with a screen reader (Orca), runs sites' service workers (pages that work offline,
  notifications and push messages), and has
  its own PDF viewer, WebGL, media controls and developer tools (console with source maps, elements
  with a font viewer, network, storage, sources, performance, rulers and grids, measuring over the
  page as PixelSnap does, device sizes). Sites it can't show yet can be left to QtWebEngine. The two
  keep cookies apart; "Copy QtWebEngine's cookies to kweb" (command palette, or Settings → Privacy →
  Cookies) logs kweb in to what QtWebEngine is logged in to. What works and what doesn't:
  [docs/kweb-engine/kweb.md](../kweb-engine/kweb.md).
* **Tree-style tabs (optional, for vertical lists):** links open as children of their tab,
  shown nested with guide lines; trees collapse, move and close as a whole, and dragging a tab
  sideways changes its level (Settings or right-click the tab bar).
* **Tab search:** the tab bar's list button or Ctrl+Shift+E searches the open tabs of all
  windows by title and address (private and normal windows aren't mixed).
* **Command palette:** Ctrl+Shift+P or Ctrl+Alt+I finds any action or setting by typing, with
  fuzzy matching: runs actions, switches settings right there, opens the page of those that take more.
* **Tab groups:** named and coloured, collapsible; shown as a group tab on horizontal bars
  and as a file tree in vertical lists; dragged as a whole. Ctrl/Shift+click selects
  several tabs for the tab menu.
* **Split view:** two pages side by side, resizable, each with its own tabs (the tab bar
  splits with them); "Open Link in New Split Tab". A tab goes to the other side from its menu,
  or dragged onto that side's tabs or its page.
* **Tabs to a window of their own:** drag a tab away from the tab bar, or out of the window, and
  let go; with it go its group or, in a tree, the tabs under it. Or "Move to New Window" in its menu.
* **Toolbar and menus:** customizable toolbar, optional classic menu bar (Alt shows it),
  bookmarks toolbar, an extensions panel with pin/unpin.
* **Keyboard shortcuts:** every `opus-wb` action can get its own keys (Settings → Shortcuts),
  with conflict warnings and reset to the defaults. Extensions keep the keys they declare.
* **Printing:** the system's print dialog (printer, paper, margins, copies, pages, duplex), with
  the page laid out for the paper chosen and sent to CUPS as a PDF; also from pages' own print
  buttons. It offers the paper of your locale and half-inch margins, whatever the driver's defaults.
  Or save the page as a PDF without printing.
* **Sessions:** open windows and tabs saved under a name, with their groups, trees, containers and
  split view, to open beside what is open or switch to (Sessions menu, or the command palette).
  A tab's menu sends it, or the tabs selected, to a saved session or a new one, and a group's
  menu the whole group: they close here and open again with that session.
* **Plugins:** optional features built into `opus-wb`, off until you want them (Settings → Plugins, or
  the command palette). So far: mouse gestures, with the button to choose and strokes of your own to record; and Vim keys,
  to scroll, follow links by typing their labels, open addresses and handle tabs from the keyboard;
  and Video Download, a button in the address bar on YouTube videos and on posts on X (Twitter) that saves the videos with
  [yt-dlp](https://github.com/yt-dlp/yt-dlp) (when it's installed), in the quality you choose, as
  downloads like any other: with progress, pause, and going on after a lost connection or a restart;
  and Translate, "Translate Selection" in the page's context menu, translated on your computer
  with Firefox's translation models (downloaded from Mozilla once per pair of languages).
* **Profiles:** each with its own bookmarks, history, logins and extensions; a picker at startup when
  there are several, where they can be renamed (the default one too) and given a picture, and a
  Profiles menu to open another or manage them (`--profile` still works).
* **Parental controls:** a profile can be a child's. It blocks adult sites by community-kept lists
  (about 550,000 sites, updated by themselves), holds Google, YouTube, Bing, DuckDuckGo and Ecosia to
  safe search that can't be switched off, and can't install extensions or plugins, change settings,
  open private windows or delete history unless allowed. Leaving it for another profile takes the
  parent password. Set in Settings → Parental Controls; it works inside `opus-wb`, and a child's own
  system account is what holds beyond that ([docs/development/parental-controls.md](../development/parental-controls.md)).
* **Plasma Integration:** control what's playing with Plasma's media controls and media
  keys (MPRIS), follow, pause and open downloads in the notification area, find tabs,
  bookmarks and history from KRunner, share with KDE's share menu (the Web Share API), and
  send pages and links to devices with KDE Connect. Private windows are left out by default.
  KRunner needs restarting once to find `opus-wb` (`systemctl --user restart plasma-krunner`), and
  the application launcher a new login.
* **Picture-in-picture:** a page's video in a small window above others (address bar
  button, the video's context menu or Ctrl+Shift+]). In kweb the window has the video alone,
  with its own controls, and pages' own buttons for it work. QtWebEngine has none, so there
  the page moves into the window and shows only the video.
* **Reader view:** an article without the rest of the page (address bar button, the View menu
  or Ctrl+Alt+R), with its own text size, line length, font and colours; a plugin, on by
  default; see below.
* **Memory saver:** tabs not shown for 10 minutes (Firefox's threshold; adjustable in
  Settings → Tabs) are unloaded and reload when shown again; tabs playing sound, with
  unsent form input or keeping the screen on stay loaded. Also from the tab menu (on the
  tab being looked at too, which is left for its neighbour first; the menu says why a
  tab can't be unloaded) and `tabs.discard()`. A tab kweb shows comes back without its
  back/forward history and scroll position.
* **Home and new tab page:** an address or a local HTML file, used in place or kept as a copy
  in the profile (`opus:startpage/…`); saving the file reloads it.
* **Settings search:** a field above the Settings sidebar (Ctrl+F) narrows the pages to those
  that mention what you type and opens one at the first match; the command palette finds the
  same settings.
* **Site settings:** per-site zoom, forced dark mode, custom CSS and JavaScript (a plugin, on by
  default, so it can be turned off), autoplay, cookie rules, fingerprint protection and user agent,
  from Settings or the address bar. A zoom back at the default isn't kept as a site's own.
* **Autoplay:** videos and music with sound don't start until you click or type in the page (muted
  ones do); Settings → Browsing allows everything or nothing instead, and a site can have its own choice.
* **Links for a site:** a site that asks to open links of a kind (a webmail for `mailto:`, say) is
  allowed or blocked once, and that is kept: such links then go to it, until you change the answer
  in Page Info.
* **Page info:** a window with a page's technical details (type, encoding, size, meta tags), its
  pictures and media with a preview, to save one by one or all at once, every permission its site
  can be given, and its connection,
  history and cookies. The address bar's site popup lists only what the site is allowed or is using.
* **Honest addresses:** a site whose name only looks like another's, in letters of another script, is
  shown by its true name (`xn--…`), and of a name too long for the address bar its end is shown, which
  says whose site it is.
* **Cookies and certificates:** stored cookies to look through and remove, by site; certificate
  exceptions to accept one certificate for good, and to take that back (Settings → Privacy). In
  kweb, certificates that were withdrawn (after their key was stolen, say) are refused, by the list
  Firefox uses, looked up on your computer.
* **Privacy:** third-party cookies blocked by default (a site whose sign-in window you used
  excepted), Global Privacy Control, tracking parameters removed from addresses, link pings dropped,
  a common user agent (or another browser's, for all sites or one, with matching page properties and
  no client hints), WebRTC limited to public addresses, HTTPS-only mode, DNS over HTTPS, a proxy
  (SOCKS5/HTTP), container tabs (whose data can be cleared one by one), per-site cookie rules and
  fingerprint protection; each can be switched separately. Cookies are kept encrypted on disk, with
  the key in KDE Wallet, and each profile has a cache of its own.
* **Dangerous-site warnings (opt-in, off by default):** pages and downloads checked against
  Google Safe Browsing (with your own API key; only hash prefixes leave the computer) or the
  open malware-filter phishing/URLhaus lists (checked entirely locally). With `opus-wb --debug`, the
  stored entries can be browsed and an address's check explained (Settings → Browsing).
* **Content blocking:** built in, without an extension's memory: Brave's engine with EasyList,
  EasyPrivacy and uBlock Origin's lists and scriptlets (`crates/opus-wb-core/resources/`, GPLv3, from
  [uBlock Origin](https://github.com/gorhill/uBlock); `packaging/update-adblock-resources.py` refreshes
  them). Paused while an extension such as uBlock Origin does the blocking.
* **Passwords:** see below.
* **Downloads:** a panel on the toolbar button with the downloads under way, to pause or cancel,
  and the ones that ended since you last looked (the dot on the button), to open, show in their
  folder or remove; the full list in the Library; Show in Folder opens the file manager with the file selected;
  notifications when one finishes, with a timeout of your choice; or an external download manager (like Falkon's: a program and its
  arguments, `%d` for the address; `opus-fm` by default, while it's installed), which private windows and saved pages leave out.
* **PDF documents:** shown in the tab by the engine's own viewer, with its page list, search,
  printing and saving; or downloaded instead, if you turn that off (Settings → Browsing).
* **Settings:** laid out like System Settings, with changes waiting for Apply (or Cancel) at the
  bottom; leaving a page with changes asks first. A search field (Ctrl+F) finds settings, their
  choices and hints, plugins' and Parental Controls' too. Spell checking uses the system's
  dictionaries (Hunspell's for kweb, QtWebEngine's own kind for QtWebEngine), listed in Settings →
  Browsing; a right click on a marked word offers others for it.
* **Languages for pages:** sites are asked for pages in your system's languages, as other browsers
  ask (`Accept-Language`, and `navigator.languages` for the page); or in the ones you list, the
  one you'd like most first (Settings → Browsing).
* **Crashed tabs and failed loads** show a start-up screen like a PC's of the 1990s after its
  self-test: what is known of the fault, and an `A:\>` prompt that reloads, goes back or elsewhere,
  copies the report, and hides a game of Zork I (Settings → Appearance → Errors turns it off for the
  plain message).
  *Copy Report* there (or Ctrl+C), and *Copy Details* on the certificate warning, put a report
  for whoever looks into it on the clipboard: what failed, `opus-wb`'s version, the engines and the
  system, what the page's console and `opus-wb`'s log said last, and after a crash where it was.
* **Crash reports:** a log of warnings and errors and a report of the last crash, kept on the
  computer (`~/.local/share/opus-wb/logs/<profile>/`) and shown after a crash, with the system's
  backtrace from `coredumpctl` where there is one. Once a private window has been opened, every
  address in both is scrambled until `opus-wb` is closed, ordinary windows' too: much of what the
  engines log can't be told to be of one window.
* **Desktop:** Kirigami/Breeze UI following the KDE colour scheme and icon theme, KDE
  notifications, Chromium's overlay scrollbars shown when the pointer nears the edge, Screen
  Wake Lock through the desktop's screensaver inhibition.
* **Web MIDI:** MIDI devices for sites you allow, through ALSA's sequencer (QtWebEngine has no MIDI
  of its own; kweb's is the engine's own, on the same devices and answers). SysEx, which can change a
  device's settings and firmware, is a permission of its own. Top-level pages only.

## Password manager

Port of Falkon's AutoFill: login forms are detected (including script-driven
and late-rendered ones) in the privileged bridge world, `opus-wb` offers to save or
update, and fills saved logins automatically or from the key icon in the
location bar. HTTP authentication can be remembered too.

* **Storage:** **KDE Wallet** over D-Bus, using Falkon's `FalkonPasswords` folder
  so both browsers share logins (where a profile that never chose keeps them, when
  there is a wallet), encrypted with a master password (Argon2id +
  XChaCha20-Poly1305; key only in memory, and there kept out of swap and core dumps where
  the system allows it), or Falkon's plain `autofill` table
  (Falkon-compatible; the default only without a wallet). Switching storage moves
  saved logins along.
* **Cookies on disk:** sealed (Settings → Privacy → Cookies, on by default), with a
  random key kept in KDE Wallet (folder `opus-wb`, "`opus-wb` Safe Storage"), as Chrome on
  Linux keeps its own: a copy of the profile logs no one in without the wallet. In
  both engines; QtWebEngine keeps cookies in memory and `opus-wb` writes them, kweb seals
  its cookie jar and HTTP-auth cache. Like Chrome's, it doesn't stop a program run by
  the user, which can ask the open wallet as `opus-wb` does.
* **Password generator:** sign-up and change-password fields offer a strong random
  password (length and symbols configurable; look-alike characters left out), filled
  into the confirmation field too; also in the login editor.

## Form autofill

Addresses, names, emails and phone numbers (Settings → Browsing → Forms, on by
default). Fields are recognised by their `autocomplete` tokens or, failing that, by
name/label; focusing one shows the saved entries under it (arrow keys and Enter
work while the page keeps focus), and picking one fills the visible fields of that
form, including country drop-downs. Addresses typed into submitted forms can be
saved or update an existing entry; never from private windows.

* **Storage:** each entry sealed whole with XChaCha20-Poly1305 in `browsedata.db`;
  the random key is kept in KDE Wallet (folder `opus-wb`) or, without KDE Wallet, in an
  owner-only `formfill.key` file in the profile.
* **Safety:** credentials are only released for the host of the tab's actual URL
  (taken from the view, never from page JavaScript), only to http(s) pages, never
  to extension pages; nothing is saved from private windows.
* **Frames:** login and address forms inside iframes work too, for the frame's own site (as Qt
  reports it). Logins fill by themselves only in frames of the page's site; for another site's
  frame, which could be hidden or misleading, they wait to be picked from the key menu, which
  names that site.
* **In kweb's pages:** `opus-wb`'s scripts are not walled off from the page there, so none of them is given
  a login or an address: they say which fields there are, and the engine fills in those that can be seen.
* **Import/export:** Firefox/Chrome/Bitwarden CSV and Falkon XML; exports are 0600.

## Private windows

Their pages stay out of history, the saved session, closed tabs, the favicon cache and site
settings (zoom applies to the tab only). What is typed in the address bar isn't sent for search
suggestions. Downloads are listed until the last private window closes, never saved to the list
(the files themselves stay). Their start page and address bar show only the tiles and bookmarks
you added, unless Settings → Privacy says to show pages from the history there too. Only extensions allowed there run or see anything (below). Things
done on purpose are kept: bookmarks, site settings and
content blocker exceptions. A private window's bars and title bar are purple, to tell it from the
others (Settings → Privacy turns that off). On KDE Plasma (KWin 6.4 or later) private windows are
kept out of screenshots and screen recordings, as the title bar's "Hide from Screencast" does
(Settings → Privacy → Private Windows).

## Reader view

The page's article is extracted with Mozilla's
[Readability](https://github.com/mozilla/readability) (`crates/opus-wb/plugins/reader-view/readability/`,
Apache-2.0) in an isolated world, and shown at an `opus:reader` address, one step in the tab's
history. The address bar, bookmarks, the saved session and extensions go on seeing the page's
own address; a restored session reopens the page itself.

* **Safety:** `opus:` is a privileged origin, so the article is sanitised in Rust (ammonia, with
  an allow list: no scripts, styles, frames or forms; links and images on the web only), and the
  page's Content-Security-Policy forbids scripts as well. Articles stay in memory under random
  ids, so a web page can't link to one and pass it off as another site's.
* **Left out:** videos and other embedded content, and images given as `data:` addresses. Images
  are requested without a referrer, so sites refusing those won't show theirs.

## First launch

A new profile starts on `opus:welcome`. It offers to import bookmarks from another browser on the
computer, lets you choose a search engine (Startpage unless you choose DuckDuckGo, Google or Ecosia), then asks how
private `opus-wb` should be, from Low to Extreme with High as the default. Each level only sets ordinary
settings, which can all be changed later in Settings; from High up, the search engines' addresses
also lose the parameters that tell them a search comes from `opus-wb` (`t=opus-wb`, `client=opus-wb`). Starting to browse
before it's finished skips it with the default level. Quitting halfway brings it back next time,
and it can be opened again at `opus:welcome`. Profiles from before 0.8.0 don't get it.

## Advanced settings

`opus:config` lists every setting and lets you change it, including those Settings has no control for
(like Firefox's `about:config`). Nothing checks that a value makes sense, so the page warns you first. If
`opus-wb` stops working, `opus-wb --factory` saves your settings to a file in the profile and starts with the
defaults. To bring them back, import that file in Settings → General. Bookmarks, logins and
extensions aren't touched. `opus-wb --no-plugins` runs no plugins for a session, to rule them out.
`opus-wb --debug` shows tools for looking into `opus-wb`: for now, the lists Dangerous Sites checks
against.

## Known limitations

* Blocking `webRequest` listeners are only asked about `onBeforeRequest`, and must answer
  within 250 ms (Qt's request interceptor is synchronous; on pages kweb shows, within
  two seconds); header changes from blocking
  `onBeforeSendHeaders`/`onHeadersReceived` listeners aren't applied.
* `webRequest.filterResponseData`, `runtime.getBackgroundPage`, `find`, `dns`, `tabGroups` and
  themes are not implemented.
* The containers (`contextualIdentities`) API works on `opus-wb`'s own container tabs, in `opus-wb`'s
  colours; the icons extensions choose are shown by extensions only. A tab an extension moves to
  another window is loaded again there. The `cookies` API sees the cookies of pages QtWebEngine
  shows, in containers too, but not those of private windows. `browsingData` keeps to one container
  or certain sites (`cookieStoreId`, `hostnames`) for cookies, and to one container for site
  storage; asked to do that with anything else, it refuses.
* Extensions can't set a proxy (`proxy`), for a container or at all. `opus-wb` refuses an extension that
  asks for that permission and says why; one that requires it can be installed, with a note that its
  proxy does nothing. A proxy for all of `opus-wb` is in Settings → Privacy.
* Native messaging (`runtime.connectNative`, `runtime.sendNativeMessage`) works as in Firefox, for
  extensions with the `nativeMessaging` permission, from their pages rather than content scripts.
  It uses Firefox's host manifests, so a password manager set up for Firefox also works in `opus-wb`.
  They're looked for in `~/.local/share/opus-wb/native-messaging-hosts/`, then
  `~/.mozilla/native-messaging-hosts/`, `/usr/lib64/mozilla/native-messaging-hosts/` and
  `/usr/lib/mozilla/native-messaging-hosts/`; the first one found decides, and it has to name the
  extension in `allowed_extensions`. Extensions get the same answer whatever the reason a host
  can't be used, and the reason goes in the log. Whether a program accepts `opus-wb` is its own decision:
  some check which browser is calling.
* Extensions are off in private windows by default (like Firefox): they don't run there and can't
  see their tabs or requests, and the built-in content blocker stands in for uBlock Origin. Each
  can be allowed in its details in the Extensions window. Taking that back leaves its content
  scripts in open private pages until they are reloaded, cut off from the extension.
* Form autofill: no card autofill. In frames nested inside frames, suggestions open at the pointer.
* Printing goes through CUPS' `lp`. In QtWebEngine a frame's print button prints the whole page (in kweb the frame).
* Picture-in-picture in QtWebEngine: videos inside frames (embedded players) are not offered,
  and pages' own picture-in-picture buttons (`requestPictureInPicture()`) don't work; in kweb
  both do. On Wayland its window only stays on top under KDE Plasma, which is asked to keep it
  there.
* Google refuses to sign in browsers it doesn't know, so on `accounts.google.com` alone `opus-wb` appears as
  Firefox (Settings → Privacy, on by default).
* kweb is experimental: some sites refuse it or show it wrongly. QtWebEngine stays the default.
* Push messages (kweb) come through the desktop's own service, UnifiedPush: on Plasma, choose one in
  System Settings → Push Notifications. Without it sites are told that it can't be done. What comes
  while `opus-wb` is closed is shown when it starts again. Sites whose servers send only to Google's,
  Mozilla's, Apple's or Microsoft's push hosts don't reach `opus-wb`, unless Mozilla's is the one chosen there.
* WebGPU (kweb) is off unless turned on in Settings → Web Engine: it hands more of the graphics
  driver to pages than WebGL does.
* Translation (the Translate plugin) is of selected text only, not whole pages, and needs a
  processor with AVX2.
* Not available: sync (settings and bookmarks can be exported to files to carry over), card autofill,
  browser themes. Passkeys (WebAuthn) work when a password manager extension keeps them (checked with Bitwarden);
  `opus-wb` has no passkeys of its own and no dialog for security keys.
* Proxy changes, overlay scrollbars and the Chromium flags behind them apply after a restart.
* KIO integration is left out on purpose: addresses
  like `smb://` and `sftp://` open in the app the desktop has for them (the file manager), which
  does more with them. Typed ones open directly; a page's links ask first.
