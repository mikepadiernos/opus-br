# Plasma Opus Web Browser branding

Plasma Opus Web Browser is the web browser of the Plasma Opus suite. It has its
own name and application icon, drawn as the icons of `opus-fm` and `opus-mc`
are. Page, tab, and action icons come from the desktop's icon theme.

> [!NOTE]
>
> The application is based on [Kite](https://github.com/n4n0GH/Kite). Kite's
> name and artwork belong to Kite; credit it as the README, the About window,
> and the AppStream metadata do.

## Identity

| Item           | Value                                     |
| -------------- | ----------------------------------------- |
| Name           | Plasma Opus Web Browser                   |
| Short name     | `opus-wb`: the command and the repository |
| Application ID | `io.github.mikepadiernos.opus-wb`         |
| Icon name      | `io.github.mikepadiernos.opus-wb`         |

Name the application only Plasma Opus Web Browser or `opus-wb`, never by a short
form in words.

## Mark

The mark is a browser window: a toolbar with an address field, and below it a
page with the Plasma Opus ring and its centre cut out. `opus-fm` cuts the same
ring into a folder and `opus-mc` into an envelope.

It is drawn in Breeze blue (`#3daee9`) with no colour-scheme class, so it looks
the same in Plasma, other desktops, software centres, and on the web. The ring
and the address field are transparent, so the background shows through. The
shapes sit on a 16 px grid, so one scalable file stays sharp at every size.

## Assets

- **Application icon:** `data/io.github.mikepadiernos.opus-wb.svg`, installed to
  `hicolor/scalable/apps`.

The application also carries the icon in its resources, through the link
`crates/opus-wb/icons/io.github.mikepadiernos.opus-wb.svg`, and uses it where
the icon theme has none and in the About window.

Still Kite's, and tracked in
[#3](https://github.com/mikepadiernos/opus-wb/issues/3):

- the logo in letters on the start-up screen of a crashed tab or a failed page
  (`crates/opus-wb/qml/postlogo.js`, from `opus_wb_ascii_logo_uncolored.txt`)
- `.readme/opus-wb.svg`, Kite's logo, which nothing uses
- the screenshot in the README

## Usage

Do not recolour, stretch, or add variants of the icon. Keep the address field
and the ring transparent.

## Rights

The icon is original work under GPL-3.0-or-later, as the rest of the
application, and carries an SPDX header.
