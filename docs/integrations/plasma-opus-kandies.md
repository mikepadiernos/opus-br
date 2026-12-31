# Plasma Opus Kandies integration

How `opus-wb` works with Plasma Opus Kandies, the KDE Plasma part of the suite:
the A Mole Name Ed themes and icons, the Starkly application style, Stark
Launcher, and panel widgets.

> [!NOTE]
>
> [What works today](#what-works-today) follows from Plasma's standard
> interfaces and was checked by reading the source, not in a session
> ([#8](https://github.com/mikepadiernos/opus-wb/issues/8)).
> [Proposed](#proposed) work is not implemented.

## What works today

| Kandies part         | With `opus-wb`                                                                     |
| -------------------- | -------------------------------------------------------------------------------- |
| Colors and icons     | Followed, as the desktop's color scheme and icon theme                           |
| Starkly              | Used for the controls while it is the desktop's application style                |
| Stark Launcher       | Starts `opus-wb`, and can show its tabs, bookmarks, and history as it uses KRunner |
| Window Title/Buttons | Show and control the active window                                               |
| System Tray          | Shows downloads as Plasma jobs                                                   |
| Media controls       | Control what a page plays, through MPRIS                                         |
| Nextcloud widget     | Opens notes and calendar entries in `opus-wb` while it is the default browser      |

Search results, media controls, and download jobs come from the Plasma
Integration plugin, which is on by default and leaves private windows out. After
the first start, restart KRunner once so that it finds `opus-wb`:

```sh
systemctl --user restart plasma-krunner
```

## Interfaces

| Interface                                   | Provider | Use                                 |
| ------------------------------------------- | -------- | ----------------------------------- |
| `io.github.mikepadiernos.opus-wb` entry     | `opus-wb`  | Start it, or open a private window  |
| KRunner runner at `/krunner`                | `opus-wb`  | Search tabs, bookmarks, and history |
| MPRIS                                       | `opus-wb`  | Media controls and keys             |
| Color scheme, icon theme, application style | Plasma   | Appearance, read only               |

A search needs at least three letters.

## Proposed

[#14](https://github.com/mikepadiernos/opus-wb/issues/14) holds the first four;
the roadmap's [M10](../ROADMAP.md#m10-opus-kandies) has more.

1. **Check the look:** `opus-wb` with the A Mole Name Ed colors and icons, and
   with Starkly at several radii, light and dark.
2. **Global menu:** find out whether `opus-wb`'s menus reach Plasma Global Menu,
   and add what is missing.
3. **Application icon:** add `opus-wb`'s own icon, once it has one
   ([#3](https://github.com/mikepadiernos/opus-wb/issues/3)), to the icon theme.
4. **Locked activities:** check that locking an activity hides `opus-wb`'s windows
   and the content of its notifications.
5. **Starkly when installed:** draw with Starkly even where the desktop uses
   another style, with a setting to follow the desktop
   ([M02](../ROADMAP.md#m02-starkly)).
6. **Fingerprints:** approve passkeys with a finger that `plasma-fingerprint`
   enrolled, as an option ([M04](../ROADMAP.md#m04-fingerprint)).

## Boundaries

- Kandies is optional: `opus-wb` works with any Plasma theme, style, and launcher.
- Read the desktop's appearance settings and never change them, `starklyrc`
  included.
- Widgets and launchers use the interfaces above, never `opus-wb`'s data folder.
