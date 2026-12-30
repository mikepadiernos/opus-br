# `opus-wb` roadmap

What is planned for `opus-wb`, in milestones. The
[issues](https://github.com/mikepadiernos/opus-wb/issues) and the
[project board](https://github.com/users/mikepadiernos/projects/6) have the
status of the work.

> [!IMPORTANT]
>
> Nothing on this page is implemented yet unless its box is checked. The
> milestones group work; they are not promises of a release or a date.

[At a glance](#at-a-glance) | [Order](#order) | [Milestones](#milestones) |
[Not planned](#not-planned) | [Tracking](#tracking)

## At a glance

| Milestone                      | Focus              | Parent | Status  |
| ------------------------------ | ------------------ | ------ | ------- |
| [M01](#m01-native-interface)   | Native interface   | [#28]  | Backlog |
| [M02](#m02-starkly)            | Starkly            | [#29]  | Backlog |
| [M03](#m03-passkeys)           | Passkeys           | [#30]  | Backlog |
| [M04](#m04-fingerprint)        | Fingerprint        | [#31]  | Backlog |
| [M05](#m05-browsing)           | Browsing           | [#32]  | Backlog |
| [M06](#m06-firefox-extensions) | Firefox extensions | [#33]  | Backlog |
| [M07](#m07-kweb)               | kweb               | [#34]  | Backlog |
| [M08](#m08-opus-fm)            | opus-fm            | [#35]  | Backlog |
| [M09](#m09-opus-mc)            | opus-mc            | [#36]  | Backlog |
| [M10](#m10-opus-kandies)       | Opus Kandies       | [#37]  | Backlog |

## Order

The numbers are names, not a queue. Several milestones can go on side by side;
these come before others:

- **M01 before M02:** shared components first, so that Starkly is matched once
  and not in every window.
- **M03 before M04:** a fingerprint approves a passkey, so passkeys come first.
- **Safe mail links first in M09:** they close a hole that is open today.
- **The handoff test in M08 before the rest of M08 to M10:** what works today
  has only been read, not run.

## Milestones

An unchecked box is planned. A box is checked once the work is in `main`.

### M01: Native interface

One native interface that follows the shared design system on every window.

**Tracking:** [#28](https://github.com/mikepadiernos/opus-wb/issues/28) and the
[M01 milestone](https://github.com/mikepadiernos/opus-wb/milestone/1)

- [ ] **Interface review:** Go through every window, menu, and page against the
      shared design system and KDE's Human Interface Guidelines, and record what
      differs before changing it.
- [ ] **Shared components:** One set of Kirigami components for section headers,
      accordions, lists, empty states, and toolbars, in place of each window's
      own.
- [ ] **Settings:** Group long pages in accordions, keep the search, and say
      what a setting changes where its name does not.
- [ ] **Sidebar and vertical tabs:** The same row height, spacing, selection,
      and keyboard use in bookmarks, history, and tabs.
- [ ] **Density:** Compact and comfortable spacing, from the platform's own
      metrics.
- [ ] **Start and internal pages:** `opus:start`, `opus:welcome`, and
      `opus:config` in the desktop's colors and fonts.
- [ ] **Outside Plasma:** Follow a dark color scheme on other desktops too. A
      user of Kite saw light windows in a dark session (Kite's issue 15).
- [ ] **Accessibility:** Names, roles, and visible focus for every control;
      checks with a screen reader, high contrast, large text, and reduced
      motion.
- [ ] **Translations:** Make the interface translatable: its text is in English
      in the source today. Right-to-left layout goes with it.
- [ ] **Own icon and logo:** Replace Kite's artwork
      ([#3](https://github.com/mikepadiernos/opus-wb/issues/3)).

**From:** The suite's design system.

**Needs:** None.

**Done when:** Every window is checked in light, dark, and high contrast, with
the keyboard alone, and at a narrow width. No setting or saved layout is lost.

### M02: Starkly

Draw with Starkly when it is installed, and with the desktop's own style when it
is not.

**Tracking:** [#29](https://github.com/mikepadiernos/opus-wb/issues/29) and the
[M02 milestone](https://github.com/mikepadiernos/opus-wb/milestone/2)

> [!NOTE]
>
> **Automatic** puts Starkly before the desktop's style, so a desktop set to
> Breeze or Klassy gets Starkly in `opus-wb` while it is installed.
> **Desktop's** turns that off.

- [ ] **Detection:** Ask Qt which application styles it can load, instead of
      looking for files. Starkly is never required, shipped, or installed by
      `opus-wb`.
- [ ] **Application style setting:** **Automatic** (Starkly when installed,
      otherwise the desktop's), **Desktop's**, and **Starkly**. It applies to
      `opus-wb` only and can be undone at once.
- [ ] **Controls:** Check buttons, fields, menus, scroll bars, and the tabs
      drawn by the style with Starkly at several corner radii.
- [ ] **`opus-wb`'s own shapes:** Let what `opus-wb` draws itself, such as tabs,
      the address bar, and popups, match the corner radius and separators of the
      style in use.
- [ ] **Translucency:** Respect the opacity Starkly gives to menus, toolbars,
      and tab bars, and stay solid in high contrast.
- [ ] **Profile picker:** The same style in the profile picker, which is a
      program of its own.
- [ ] **Form controls in kweb:** Offer the style's radius and accent for form
      controls in kweb's pages, which are drawn after Breeze today.
- [ ] **Fallback:** Return to the desktop's style, without an error, when
      Starkly is removed or cannot be loaded.

**From:** Opus Kandies.

**Needs:** M01's shared components.

**Done when:** `opus-wb` looks right with Starkly installed, not installed, and
removed while it is chosen. `starklyrc` and the desktop's settings are never
written.

### M03: Passkeys

Create, keep, and use passkeys in `opus-wb`'s own password manager.

**Tracking:** [#30](https://github.com/mikepadiernos/opus-wb/issues/30) and the
[M03 milestone](https://github.com/mikepadiernos/opus-wb/milestone/3)

- [ ] **Design and threat model:** Settle where a request is answered, how the
      site is identified, and what a page can learn, before any code. The site
      comes from the browser's view, never from the page.
- [ ] **Storage:** Keep passkeys beside the passwords, in KDE Wallet or under
      the master password. Never in the plain store: offer to move to an
      encrypted one first.
- [ ] **Create and sign in:** Answer `navigator.credentials.create()` and
      `get()` for ES256 passkeys in QtWebEngine's pages, after the user agrees
      in `opus-wb`'s own dialog.
- [ ] **Account chooser:** Pick between several passkeys of a site, and offer
      them in the sign-in field where the page asks for that.
- [ ] **kweb:** The same in kweb's pages, which refuse passkey requests today.
- [ ] **Security keys:** A dialog for USB security keys and their PIN, on the
      interface QtWebEngine has for it.
- [ ] **Password manager:** List, rename, and delete passkeys beside the
      passwords, with their site, account, and last use.
- [ ] **Extensions first:** Leave the request to a password manager extension
      that answers it, and let the user choose which one is asked.
- [ ] **Export:** Decide whether passkeys can be exported, and in which format,
      and say plainly when they cannot.

**From:** Kite's to-do list.

**Needs:** None. M04 builds on it.

**Done when:** Creating and using a passkey works on a test site in both
engines. Requests from another site's frame, an unencrypted page, and a private
window follow the design. Unit tests cover the signatures and the checks of the
site.

### M04: Fingerprint

Approve passkeys with a fingerprint when `plasma-fingerprint` has set one up, as
an option.

**Tracking:** [#31](https://github.com/mikepadiernos/opus-wb/issues/31) and the
[M04 milestone](https://github.com/mikepadiernos/opus-wb/milestone/4)

> [!NOTE]
>
> `fprintd` answers yes or no and gives no key. A scan can approve the use of a
> store that is open; it cannot open KDE Wallet or replace the master password
> that encrypts one.

- [ ] **Availability:** Offer it only when a reader is present and the user has
      an enrolled finger, as `fprintd` reports them. `plasma-fingerprint` of
      Opus Kandies sets this up; a finger enrolled in another way works too.
- [ ] **Verification:** Ask `fprintd` over D-Bus for a scan, with a clear
      prompt, a time limit, and a way to cancel. `opus-wb` never sees or stores
      a fingerprint.
- [ ] **Approve a passkey:** Use a scan as the user verification of a passkey.
      Only a successful scan is reported to the site as verified.
- [ ] **Fallback:** The master password in place of a scan. Without one, tell
      the site that the user was not verified, and refuse where it requires
      that.
- [ ] **Option:** A setting in Passwords, off by default, with a link to the
      Fingerprints page of System Settings while it is installed.
- [ ] **Show and fill passwords:** Optionally ask for a scan before a saved
      password is shown, copied, or filled.
- [ ] **Limits in the documentation:** State what a scan does and does not
      protect.

**From:** Opus Kandies.

**Needs:** M03, and `fprintd` with a supported reader.

**Done when:** Works with a reader, without one, with no finger enrolled, after
failed scans, when the reader is in use, and when it is unplugged during a scan.
The browser's window stays usable meanwhile.

### M05: Browsing

Close the gaps in everyday browsing that Kite left open.

**Tracking:** [#32](https://github.com/mikepadiernos/opus-wb/issues/32) and the
[M05 milestone](https://github.com/mikepadiernos/opus-wb/milestone/5)

- [ ] **Screenshots:** Of the visible page, a region, or the whole page, to a
      file or the clipboard.
- [ ] **Reading list:** Pages kept for later, apart from bookmarks.
- [ ] **Translate whole pages:** On this computer, with the models the Translate
      plugin already uses for selected text.
- [ ] **Install sites as applications:** A window and a launcher entry of its
      own for a site, with its container.
- [ ] **Payment cards:** Fill cards from the encrypted store, never the security
      code, and only after the user agrees.
- [ ] **Import from other browsers:** History, passwords, and open tabs beside
      bookmarks.
- [ ] **Picture-in-picture in frames:** Embedded players and pages' own buttons
      in QtWebEngine, as in kweb.
- [ ] **Open in another browser:** Send a page or link that misbehaves to an
      installed browser.
- [ ] **Video Download's program:** A path of the user's choice for `yt-dlp`
      (Kite's issue 15).

**From:** Kite's open gaps.

**Needs:** None.

**Done when:** Each feature is off or out of the way until used, works in
private windows without leaving traces, and is in the user guide.

### M06: Firefox extensions

Run more Firefox extensions unchanged.

**Tracking:** [#33](https://github.com/mikepadiernos/opus-wb/issues/33) and the
[M06 milestone](https://github.com/mikepadiernos/opus-wb/milestone/6)

- [ ] **`find`:** Search in pages for extensions.
- [ ] **`tabGroups`:** `opus-wb`'s tab groups, as Firefox's interface has them.
- [ ] **Request headers:** Apply what blocking `onBeforeSendHeaders` and
      `onHeadersReceived` listeners change, where the engine allows it.
- [ ] **`filterResponseData`:** In kweb first, whose network side is `opus-wb`'s
      own.
- [ ] **`dns` and `runtime.getBackgroundPage`:** The two smaller interfaces that
      are missing.
- [ ] **`proxy`:** Decide whether extensions may set a proxy, per container in
      kweb, and with which warning.
- [ ] **Themes:** Decide whether extension themes fit a browser that follows the
      desktop's colors.
- [ ] **Compatibility list:** Which popular extensions were tried, with which
      version and result.

**From:** Kite's open gaps.

**Needs:** None.

**Done when:** Each interface has tests against Firefox's documented behavior,
and the feature comparison names what is still missing.

### M07: kweb

Bring kweb, Kite's web engine built on Servo, closer to daily use, and follow
Kite's work on it.

**Tracking:** [#34](https://github.com/mikepadiernos/opus-wb/issues/34) and the
[M07 milestone](https://github.com/mikepadiernos/opus-wb/milestone/7)

- [ ] **Site check:** A list of sites tried in both engines, to order the rest
      of this milestone by what breaks.
- [ ] **Human checks:** Cloudflare's check that comes back again and again.
- [ ] **Loading:** Stop a load, and show its progress as a fraction.
- [ ] **Script debugger:** Breakpoints and stepping in kweb's developer tools,
      or Firefox's remote protocol, which Servo speaks.
- [ ] **Form controls:** Suggestions of `<datalist>`, list boxes, and folder
      uploads, which are partial today.
- [ ] **Script worlds:** A wall between a page's scripts and `opus-wb`'s, before
      passwords are trusted to it as to QtWebEngine.
- [ ] **Follow Kite's kweb:** Report each week what Kite has changed in kweb
      since the last sync, and take it in
      ([#44](https://github.com/mikepadiernos/opus-wb/issues/44)).
- [ ] **Newer Servo:** Follow Servo's releases, with fewer patches each time.
- [ ] **Refresh what is supported:** Put the page that collects the property
      names in the repository, so `kweb-status/` can be brought up to date.
- [ ] **Sandbox test:** The test that hangs where `ptrace` is not restricted
      ([#21](https://github.com/mikepadiernos/opus-wb/issues/21)).

**From:** Kite's plans for kweb.

**Needs:** None.

**Done when:** kweb stays off by default. Making it the default is a decision of
its own, after the site check no longer needs the switch back.

### M08: opus-fm

Hand files and downloads to the Plasma Opus file manager, and take them back.

**Tracking:** [#35](https://github.com/mikepadiernos/opus-wb/issues/35) and the
[M08 milestone](https://github.com/mikepadiernos/opus-wb/milestone/8)

- [ ] **Test today's handoffs:** With each suite application installed, missing,
      and closed ([#8](https://github.com/mikepadiernos/opus-wb/issues/8)). It
      covers M09 and M10 too.
- [ ] **Downloads:** Offer `opus-fm` in Settings, with the file name and
      referring page ([#9](https://github.com/mikepadiernos/opus-wb/issues/9)).
- [ ] **Videos, streams, and magnet links:** Hand them to its Downloads window,
      which can use `yt-dlp` and the BitTorrent client.
- [ ] **Suite entries:** Files and Downloads in the menu, the toolbar, and the
      command palette
      ([#13](https://github.com/mikepadiernos/opus-wb/issues/13)).
- [ ] **Save to a project:** Recent and favorite folders in the save dialog,
      through the desktop's shared places.
- [ ] **File chooser:** Use the desktop portal's file dialog as an option, so
      `opus-fm`'s own chooser appears where the user picked it.
- [ ] **Origin of a download:** Write the address a file came from as the
      standard file attribute, as an option and never from private windows, so
      `opus-fm` can show or search it.
- [ ] **Preview local pages:** Open HTML and saved pages from `opus-fm` in
      `opus-wb`, without access to other local files.

**From:** The suite.

**Needs:** `opus-fm` has the download interface. Showing a file's origin is work
in `opus-fm`.

**Done when:** Each handoff works, is hidden while `opus-fm` is missing, and
leaves the download in `opus-wb` when it fails.

### M09: opus-mc

Send pages to mail, notes, news, calendar, and tasks in the Plasma Opus mail
client.

**Tracking:** [#36](https://github.com/mikepadiernos/opus-wb/issues/36) and the
[M09 milestone](https://github.com/mikepadiernos/opus-wb/milestone/9)

- [ ] **Safe mail links:** Leave out attachments that a page's link names
      ([#7](https://github.com/mikepadiernos/opus-wb/issues/7)). This comes
      first.
- [ ] **Send by Email:** A page, a link, a selection, or a download
      ([#10](https://github.com/mikepadiernos/opus-wb/issues/10)).
- [ ] **Markdown notes:** Save an article or a selection as a note
      ([#11](https://github.com/mikepadiernos/opus-wb/issues/11)).
- [ ] **Feeds:** Offer a page's feed to News
      ([#12](https://github.com/mikepadiernos/opus-wb/issues/12)).
- [ ] **Mail entry:** And Calendar, Contacts, News, Notes, and Tasks once
      `opus-mc` has desktop actions for them (part of
      [#13](https://github.com/mikepadiernos/opus-wb/issues/13)).
- [ ] **Calendar events:** Offer a page's `.ics` file or event data to Calendar,
      after showing it.
- [ ] **Contacts:** Offer a page's contact card to Contacts, after showing it.
- [ ] **Page as a task:** Add a page to Tasks, with its title and address.
- [ ] **Sign-in pages:** Open account sign-in from `opus-mc` in a container the
      user chooses.

**From:** The suite.

**Needs:** Feeds, tasks, and the separate entries need documented interfaces in
`opus-mc` first.

**Done when:** Nothing is sent, attached, or saved without the user's action.
Another mail client works wherever a standard interface is used.

### M10: Opus Kandies

Feel at home beside Plasma Opus Kandies' themes, launcher, and widgets.

**Tracking:** [#37](https://github.com/mikepadiernos/opus-wb/issues/37) and the
[M10 milestone](https://github.com/mikepadiernos/opus-wb/milestone/10)

- [ ] **Match the look:** The A Mole Name Ed colors and icons, light and dark
      ([#14](https://github.com/mikepadiernos/opus-wb/issues/14)). Starkly is
      M02.
- [ ] **Global menu:** `opus-wb`'s menus in Plasma Global Menu (part of
      [#14](https://github.com/mikepadiernos/opus-wb/issues/14)).
- [ ] **Icon:** `opus-wb`'s icon in the icon theme (part of
      [#14](https://github.com/mikepadiernos/opus-wb/issues/14)), after M01's.
- [ ] **Stark Launcher:** Actions beside the search results: a new or private
      window, a container, or a named session.
- [ ] **Workspaces:** Remember which activity a window belongs to, and
      optionally open a named session with it.
- [ ] **Desktop Lock:** Hide windows and the content of notifications in a
      locked activity (part of
      [#14](https://github.com/mikepadiernos/opus-wb/issues/14)).
- [ ] **Notifications:** A site's icon and actions in the Notifications widget.
- [ ] **Nextcloud:** Bookmarks from the user's own Nextcloud, as an option and
      with a sign-in of its own.
- [ ] **Matching pages:** The start page and the reader in the theme's colors.
- [ ] **Fingerprints:** M04 uses what `plasma-fingerprint` sets up.

**From:** The suite.

**Needs:** M01 for the icon, and M02 for Starkly.

**Done when:** Everything works with any Plasma theme, launcher, and widgets.
Kandies adds to it and is never required.

## Not planned

- **Sync between devices:** settings and bookmarks can be exported to files
  instead.
- **Reading another application's data:** the suite's applications use each
  other's documented interfaces only, as the
  [integration rules](integrations/README.md#rules-for-every-integration) say.

## Tracking

- Each milestone has a parent issue with the same list. Issues for single
  features are opened when their work is defined.
- The suite's milestones, M08 to M10, are under
  [#6](https://github.com/mikepadiernos/opus-wb/issues/6). The
  [integration pages](integrations/README.md) have their interfaces and
  boundaries.
- What is done is in the [to-do list](TODO.md) taken over from Kite; limitations
  are in the [caveats](CAVEATS.md) and the
  [user guide](guides/user-guide.md#known-limitations).

[#28]: https://github.com/mikepadiernos/opus-wb/issues/28
[#29]: https://github.com/mikepadiernos/opus-wb/issues/29
[#30]: https://github.com/mikepadiernos/opus-wb/issues/30
[#31]: https://github.com/mikepadiernos/opus-wb/issues/31
[#32]: https://github.com/mikepadiernos/opus-wb/issues/32
[#33]: https://github.com/mikepadiernos/opus-wb/issues/33
[#34]: https://github.com/mikepadiernos/opus-wb/issues/34
[#35]: https://github.com/mikepadiernos/opus-wb/issues/35
[#36]: https://github.com/mikepadiernos/opus-wb/issues/36
[#37]: https://github.com/mikepadiernos/opus-wb/issues/37
