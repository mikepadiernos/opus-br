# Plasma Opus Browser

Plasma Opus Browser (`opus-br`, Opus BR for short) is a KDE web browser written
in Rust, with native support for Firefox extensions installed straight from
[addons.mozilla.org](https://addons.mozilla.org). It is part of the Plasma Opus
suite, alongside [`opus-fm`](https://github.com/mikepadiernos/opus-fm) and
[`opus-mc`](https://github.com/mikepadiernos/opus-mc).

> [!NOTE]
>
> Opus BR is based on [Kite](https://github.com/n4n0GH/Kite) and has no release
> yet. See [Credits](#credits).

[Overview](#overview) | [Getting started](#getting-started) | [Usage](#usage) |
[Development](#development) | [Documentation](#documentation) |
[Credits](#credits)

![The empty start page on Plasma, pictured in Kite](.readme/startpage.png)

## Overview

- **Firefox extensions:** WebExtensions run in the browser's own implementation
  of the `browser.*` API, beside a built-in content blocker.
- **Tabs:** horizontal or vertical, with groups, trees, split view, containers,
  and named sessions.
- **Privacy:** passwords in KWallet, private windows that leave nothing behind,
  and protections set per site.
- **Plasma integration:** media controls, KRunner, KDE Connect, and download
  progress in the notification area.
- **Two engines:** QtWebEngine shows pages by default. kweb, built on Servo, is
  experimental and off by default.

The [user guide](docs/guides/user-guide.md) describes every feature, and the
[feature comparison](FEATURE_COMPARISON.md) sets them beside Chrome and Firefox.

## Getting started

### Requirements

Linux with Qt 6.9 or later, QtWebEngine, Kirigami, and qqc2-desktop-style. To
build: Rust 1.98 or later and, for kweb, clang, cmake, Python, gperf, and
GStreamer's development files.

### Setup

```sh
crates/kweb/servo-patches/prepare.sh   # once: Servo's crates, pdf.js, parakeet.cpp
cargo build --release
./target/release/opus-br
```

The first build compiles Servo and takes long. To build an AppImage or a
Flatpak, see [building](docs/development/README.md#building).

> [!TIP]
>
> Opus BR keeps its data in `~/.local/share/opus-br`, apart from Kite's. Set
> `OPUS_BR_DATA_DIR` to try it with a throwaway folder.

## Usage

```sh
opus-br https://kde.org        # open an address
opus-br --private              # a private window
opus-br --profile work         # another profile
opus-br --help                 # every option
```

`opus:config` in the address bar lists every setting.

## Development

`scripts/check.sh` runs what CI runs. [CONTRIBUTING.md](CONTRIBUTING.md) says
what a change needs, and the [development guide](docs/development/README.md)
covers building, packaging, and how the parts fit together. Changes go to
`develop` by pull request, then to `review` and `main`.

## Documentation

Start at the [documentation index](docs/README.md).

## Limitations and support

See the [known limitations](docs/guides/user-guide.md#known-limitations) and the
[caveats](docs/CAVEATS.md). Report problems in the
[issue tracker](https://github.com/mikepadiernos/opus-br/issues), and security
problems as [SECURITY.md](SECURITY.md) says.

## Credits

Opus BR is based on [Kite](https://github.com/n4n0GH/Kite) 1.1.15 by
[n4n0GH](https://github.com/n4n0GH) and the Kite contributors, who wrote the
browser and its engine, kweb. Many thanks to them. Kite itself is modelled on
[Falkon](https://invent.kde.org/network/falkon).

Opus BR is developed independently of Kite. Please report its problems here, not
to Kite.

## License

[GPL-3.0-or-later](LICENSE), as Kite is.
