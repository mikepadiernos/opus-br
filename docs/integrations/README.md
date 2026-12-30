# Suite integrations

`opus-wb` belongs to the Plasma Opus suite: independent applications that should
feel like one. This page gives the shared rules; each application has a page of
its own.

| Page                                          | Covers                                                      |
| --------------------------------------------- | ----------------------------------------------------------- |
| [opus-fm](opus-fm.md)                         | Files, downloads, and folders                               |
| [opus-mc](opus-mc.md)                         | Mail, calendar, contacts, news, notes, and tasks            |
| [Plasma Opus Kandies](plasma-opus-kandies.md) | Themes, icons, application style, launcher, and panel parts |

The [suite unification proposal](suite.md) recommends how the applications could
work as one.

> [!IMPORTANT]
>
> What each page lists under **What works today** uses interfaces that exist. It
> was checked by reading the source of both sides, not by running them together;
> [#8](https://github.com/mikepadiernos/opus-wb/issues/8) tracks that test.
> Everything under **Proposed** is not implemented.

## Who owns what

| Data or task                                    | Owner                                        |
| ----------------------------------------------- | -------------------------------------------- |
| Pages, tabs, bookmarks, history, site passwords | `opus-wb`                                      |
| Files, folders, tags, and remote drives         | `opus-fm`                                    |
| A download handed over by the user              | `opus-fm`                                    |
| Messages, calendars, contacts, tasks, and feeds | `opus-mc`                                    |
| Markdown notes                                  | The folder; any of the applications may edit |
| Colors, icons, and application style            | Plasma, with Kandies' themes                 |

## Set up the suite

1. Install the applications.
2. In System Settings, under **Default Applications**, choose `opus-wb` as the web
   browser, Plasma Opus as the file manager, and Plasma Opus Mail Client as the
   email client. The handoffs use these defaults.
3. In `opus-wb`, keep the **Plasma Integration** plugin on (Settings → Plugins).
   It is on by default.
4. Choose [how downloads reach `opus-fm`](opus-fm.md#hand-over-downloads).
5. For the suite's look, select a Kandies theme in System Settings.

## Rules for every integration

- **Independent:** `opus-wb` works without the others. An entry for a missing
  application is hidden, and the desktop's default application is used instead.
- **Standard first:** use the desktop's interfaces, such as `mailto:` and
  `org.freedesktop.FileManager1`, before one that only the suite has.
- **No shared files:** never read another application's settings, data, or
  credentials. Use an interface that it documents.
- **The user decides:** nothing is sent, attached, saved, or handed over without
  an action that names where it goes.
- **Private windows stay private:** their addresses, downloads, and cookies go
  to no other application, unless the user opens something there.
- **Pages are not trusted:** a page can propose a link, never an action. What
  comes from a page is checked before it is passed on.

## Proposed, in order

[#6](https://github.com/mikepadiernos/opus-wb/issues/6) is the parent of this
work. The roadmap has all of it, with later ideas:
[M08](../ROADMAP.md#m08-opus-fm) for `opus-fm`, [M09](../ROADMAP.md#m09-opus-mc)
for `opus-mc`, and [M10](../ROADMAP.md#m10-opus-kandies) for Plasma Opus
Kandies. These come first:

1. [Leave out attachments from pages' mail links](opus-mc.md#proposed)
   ([#7](https://github.com/mikepadiernos/opus-wb/issues/7))
2. Test today's handoffs together
   ([#8](https://github.com/mikepadiernos/opus-wb/issues/8))
3. [Offer `opus-fm` for downloads](opus-fm.md#proposed)
   ([#9](https://github.com/mikepadiernos/opus-wb/issues/9))
4. [Send a page, selection, or download by email](opus-mc.md#proposed)
   ([#10](https://github.com/mikepadiernos/opus-wb/issues/10))
5. [Save a page as a Markdown note](opus-mc.md#proposed)
   ([#11](https://github.com/mikepadiernos/opus-wb/issues/11))
6. [Add a site's feed to News](opus-mc.md#proposed)
   ([#12](https://github.com/mikepadiernos/opus-wb/issues/12))
7. Open the suite's applications from `opus-wb`, with entries shown only while
   they are installed
   ([#13](https://github.com/mikepadiernos/opus-wb/issues/13))
8. [Match Plasma Opus Kandies](plasma-opus-kandies.md#proposed)
   ([#14](https://github.com/mikepadiernos/opus-wb/issues/14))
