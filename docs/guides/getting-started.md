# Getting started

Build Opus BR, start it, and set it up on Plasma. There is no release or package
yet; see the [caveats](../CAVEATS.md#no-packages-are-published).

## Requirements

- **To run:** Linux with Qt 6.9 or later, QtWebEngine, Kirigami, and
  qqc2-desktop-style.
- **To build:** Rust 1.98 or later. The engine kweb, which is built by default,
  also needs clang, cmake, Python, gperf, and GStreamer's development files.

## Build and start

```sh
crates/kweb/servo-patches/prepare.sh   # once: Servo's crates, pdf.js, parakeet.cpp
cargo build --release
./target/release/opus-br
```

The first build compiles Servo and takes long. To build an AppImage or a
Flatpak, see [building](../development/README.md#building).

A new profile opens a welcome page that offers to import bookmarks and asks for
a search engine and a privacy level. The user guide describes the
[first launch](user-guide.md#first-launch).

## Command line

```sh
opus-br https://kde.org        # open an address
opus-br --private              # a private window
opus-br --profile work         # another profile
opus-br --help                 # every option
```

## Your data

Opus BR keeps its data in `~/.local/share/opus-br`, apart from Kite's. To try it
without touching your profile, give it another folder:

```sh
OPUS_BR_DATA_DIR=/tmp/opus-br ./target/release/opus-br
```

`opus:config` in the address bar lists every setting.

## The two engines

QtWebEngine shows pages by default. kweb, built on Servo, is experimental and
off by default. [kweb](../development/kweb.md) says what works in it.

## Use it with the Plasma Opus suite

[Set up the suite](../integrations/README.md#set-up-the-suite) says how to
connect Opus BR to `opus-fm`, `opus-mc`, and Plasma Opus Kandies.
