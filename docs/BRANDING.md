# Plasma Opus Web Browser branding

Plasma Opus Web Browser is the web browser of the Plasma Opus suite. It has its
own name and application icon, from the icon set of the shared design system.
Page, tab, and action icons come from the desktop's icon theme.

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

The mark is a browser window: a toolbar with two buttons, and below it a page
with the Plasma Opus ring, which the suite's icons share.

It is a solid light blue window (`#4dc9ff`) with an ink outline, buttons, and
ring (`#15141a`). The colours are fixed, so it looks the same in Plasma, other
desktops, software centres, and on the web. The outline disappears on a black
background, where the blue shape still reads as a window.

The drawing comes from the design system's impressionist brutalism proposal, in
`design/proposals/impressionist-brutalism/icons` of `project-rules`. The
proposal is still under review; `opus-wb` uses its icon ahead of that. The icon
is drawn on a 48-unit canvas, three units for each pixel at 16 px, so it is
sharpest at multiples of 16 px.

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

## Usage

Do not recolour, stretch, or add variants of the icon. Change the drawing in
`project-rules` first, then copy it here.

## Rights

The icon is original work under GPL-3.0-or-later, as the rest of the
application, and carries an SPDX header.
