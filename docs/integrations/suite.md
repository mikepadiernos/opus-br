# Suite unification proposal

How `opus-fm`, `opus-mc` and `opus-wb` could work as one suite: in what each
does, the services they share, the features they offer alike, how they look and
read, and how they hand work to each other. Plasma Opus Kandies gives them their
look on the desktop.

> [!NOTE]
>
> This is a proposal. [Where the suite stands](#where-the-suite-stands) was read
> from the three projects' source and roadmaps on 2026-12-30; everything under
> [Recommendations](#recommendations) is not implemented. A recommendation
> becomes work once each project concerned agrees to it in its own tracker.
> `opus-wb`'s handoffs are planned in its roadmap's suite milestones,
> [M08](../ROADMAP.md#m08-opus-fm), [M09](../ROADMAP.md#m09-opus-mc) and
> [M10](../ROADMAP.md#m10-opus-kandies).

## Contents

- [Where the suite stands](#where-the-suite-stands)
- [Recommendations](#recommendations)
  - [1. One owner for each task](#1-one-owner-for-each-task)
  - [2. Shared services and infrastructure](#2-shared-services-and-infrastructure)
  - [3. Features offered the same way](#3-features-offered-the-same-way)
  - [4. One look and one vocabulary](#4-one-look-and-one-vocabulary)
  - [5. Working together in the interface](#5-working-together-in-the-interface)
  - [6. Keeping it consistent](#6-keeping-it-consistent)
- [Suggested order](#suggested-order)

## Where the suite stands

| Area            | `opus-fm`           | `opus-mc`       | `opus-wb`          |
| --------------- | ------------------- | --------------- | ------------------ |
| Toolkit         | Qt Widgets, KDE     | Qt Widgets, KDE | Qt Quick, Kirigami |
| Settings are    | Preferences         | Settings        | Settings           |
| Command palette | Ctrl+Alt+I          | Ctrl+Alt+I      | Ctrl+Alt+I         |
| Translations    | KI18n catalogues    | KMail's         | None marked        |
| Secrets         | KDE Wallet          | KDE Wallet      | KDE Wallet or own  |
| Online Accounts | Read                | Read            | Not used           |
| Nextcloud       | Files               | Personal data   | Not used           |
| Activities      | Workspaces          | Planned         | Not used           |
| Keymap files    | Versioned           | Planned, shared | None               |
| Theme profiles  | `plasma-opus-theme` | Planned, shared | None               |
| Installer       | `install.sh`        | Its own         | `install.sh`       |
| Opens web links | Desktop default     | Desktop default | Is the browser     |

Already shared: KDE Frameworks and Plasma's services, KDE Wallet, the desktop's
default applications, Kandies' colors, icons and Starkly style, the [shared
design system][design] in `project-rules`, and the same branches, boards and
pull request rules.

`opus-mc` still uses KMail's translation catalogues while its translation domain
is renamed. What sets `opus-wb` apart is its toolkit. The others share widgets
and code patterns; `opus-wb` can share their rules, file formats and interfaces,
not their code. Its controls already follow the same application style through
Qt Quick's desktop style.

## Recommendations

### 1. One owner for each task

Keep one application in charge of each kind of data, and hand the rest over
through an interface it documents:

| Task                                           | Owner            |
| ---------------------------------------------- | ---------------- |
| Web pages, bookmarks, history, site logins     | `opus-wb`        |
| Files, folders, tags, remote drives, downloads | `opus-fm`        |
| Mail, calendars, contacts, tasks, notes, news  | `opus-mc`        |
| Colors, icons and application style            | Plasma, Kandies  |
| Markdown notes                                 | The notes folder |

The handoffs that follow from it:

- **Addresses** from any application open in `opus-wb`.
- **Folders and files** from any application open in the file manager, through
  `org.freedesktop.FileManager1`.
- **Mail links, calendars, contacts and feeds** go to `opus-mc`: `mailto:`,
  `webcal:`, `.ics`, `.vcf`, and a feed address.
- **Downloads** stay in `opus-wb`, or go to `opus-fm`'s Downloads when the user
  chooses it there. Only one of them should take a given download.

Each application keeps working on its own and hides an entry whose application
is missing, as the [suite's rules](README.md#rules-for-every-integration) say.

### 2. Shared services and infrastructure

- **Activation:** make all three D-Bus activatable, answering
  `org.freedesktop.Application`. A handoff then reaches the running application,
  carries the activation token, and raises the right window on Wayland.
- **Published interfaces:** each project keeps one page of its interfaces:
  command line, desktop actions, D-Bus names and file formats, each versioned
  (`…1`, `…2`). `opus-fm`'s `Downloads1` sets the pattern for new ones: a size
  limit, and the receiver asks the user before acting. `opus-mc` needs such an
  interface to receive a feed or a note.
- **Accounts:** use KDE Online Accounts first, so one Nextcloud entry serves all
  three. Each application can still sign in by itself with Login Flow v2, shown
  in an `opus-wb` viewer window. App passwords go to each application's own KDE
  Wallet folder, and no application reads another's.
- **Shared context:** Plasma Activities are the only context the applications
  share. Each maps an activity to its own workspace or profile, and none changes
  another's mapping. `opus-fm` and `opus-mc` already agree on this.
- **Notes folder:** one Markdown folder serves `opus-fm`'s vault, `opus-mc`'s
  notes, and `opus-wb`'s Save as Note. Each detects changes made by the others,
  and none overwrites a note it didn't load.
- **Tests:** run the suite's handoff tests against `opus-mc`'s local test
  services, which hold mail, news and, as planned, a Nextcloud server, and
  against one checklist for a real Plasma session ([#8]).
- **Installers:** the same layout and options in each, such as `--dry-run` and
  `--uninstall`, with an uninstall that gives back the desktop defaults it
  changed. An optional script can install the whole suite, as Kandies'
  `setup.sh` installs its parts.
- **Releases:** the same version scheme, and release notes that list every
  change to a published interface.

### 3. Features offered the same way

Where two applications offer the same capability, offer it with the same name,
place, keys and safeguards:

- **Command palette:** Ctrl+Alt+I everywhere, listing actions with their
  shortcuts. `opus-wb` also opens its palette with Ctrl+Shift+P.
- **Keys:** a keyboard map and pending-key hints, as `opus-fm` and `opus-mc`
  plan; Vim-style navigation off by default, with the same letters; and key
  bindings imported and exported in `opus-fm`'s versioned keymap files.
- **Send by Email:** the same action in all three, through `mailto:`. It never
  sends, and asks before copying a remote file to attach.
- **Share:** KDE Connect and the desktop's sharing menu, under the same name.
- **Search:** one query syntax where it fits, as `opus-mc` plans to align its
  mail search with `opus-fm`'s, and `opus-wb`'s history and bookmark search
  could follow.
- **Workspaces and profiles:** a workspace in `opus-fm` or `opus-mc` and a
  profile in `opus-wb` can each follow an activity, chosen in each application.
- **Fingerprints:** the same wording for touching the reader, the same status of
  the reader and enrolled fingers, and the same link to Kandies'
  **Fingerprints** page, whether through Polkit, as in `opus-fm`, or fprintd, as
  `opus-wb` plans.

### 4. One look and one vocabulary

- **Design system:** follow the [shared design system][design] in all three. For
  `opus-wb`, map Kirigami's units to its spacing, and draw its own controls,
  such as kweb's form controls, with the application style's metrics.
- **Glossary:** agree on one word for each shared idea. The first to settle is
  **Settings** against **Preferences**. Others: Restore Defaults, Classic for a
  presentation kept from the original application, and the names of the handoff
  actions.
- **Settings window:** search, Restore Defaults on each page, help where a
  setting's effect isn't obvious, and the same order of the common pages.
- **Toolbars and sidebars:** symbolic icons only, with icon size and labels as
  settings, as `opus-mc` has.
- **Grouped lists:** the design system's accordions, Cards or Flat, wherever a
  list is grouped: mail folders, feeds, and in `opus-wb` bookmark folders and
  history by date.
- **Appearance layers:** Plasma first, then a theme profile, then a workspace's
  choices, then an optional stylesheet, as `opus-fm` and `opus-mc` order them.
  Theme profiles in `opus-fm`'s `plasma-opus-theme` format, and a reset from the
  command line in all three.
- **Feedback:** long work as Plasma jobs, notifications grouped per application
  with actions that lead back, and no message content in notifications on a
  locked activity.
- **Accessibility:** reduced motion, and high contrast suspending blur,
  translucency and tints, as `opus-fm` does.
- **Branding:** one icon family from Kandies, with each application's own icon
  ([#3] for `opus-wb`), and each project's `BRANDING.md` pointing to it.

### 5. Working together in the interface

- **Drag and drop:** a link from `opus-wb` into a message or a folder, a file
  from `opus-fm` into a page's upload field, with the standard `text/uri-list`
  format.
- **Context menus:** the handoff actions, such as Open in Browser, Show in
  Folder and Send by Email, have the same names and the same place in every
  application's menus.
- **Return paths:** a handoff says where its work went and offers to show it,
  such as a notification with **Show in Downloads**.
- **Missing applications:** an entry for an application that isn't installed is
  hidden, and the desktop's default application takes its place.

### 6. Keeping it consistent

- **Where decisions live:** decisions about look and interaction that suit any
  application go into the shared design system, which names no project. Suite
  contracts, such as handoffs and interfaces, go into each project's integration
  pages, in the same words.
- **Tracking:** one parent issue per suite decision in each project concerned,
  each linking the others, with a `suite` label.
- **Reviews:** a change to a published interface or to the glossary is reviewed
  in every project that uses it before it merges.

## Suggested order

1. Publish each project's interfaces page, and make the applications D-Bus
   activatable, with `opus-wb` as the suite's web viewer.
2. Agree on the glossary and the settings window.
3. Use KDE Online Accounts for Nextcloud in all three.
4. Share the keymap and theme profile formats.
5. Test the handoffs together ([#8]).
6. Align the installers ([#22]) and releases.

[design]: https://github.com/mikepadiernos/project-rules/tree/main/design
[#3]: https://github.com/mikepadiernos/opus-wb/issues/3
[#8]: https://github.com/mikepadiernos/opus-wb/issues/8
[#22]: https://github.com/mikepadiernos/opus-wb/issues/22
