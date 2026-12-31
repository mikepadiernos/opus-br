# Getting started

Build `opus-wb`, start it, and set it up on Plasma. There is no release or
package yet; see the [caveats](../CAVEATS.md#no-packages-are-published).

## Requirements

- **To run:** Linux with Qt 6.9 or later, QtWebEngine, Kirigami, and
  qqc2-desktop-style.
- **To build:** Rust 1.98 or later. The engine kweb, which is built by default,
  also needs clang, cmake, Python, gperf, and GStreamer's development files.

## Install

`install.sh` builds `opus-wb` from the checkout and installs it under
`~/.local`. It adds `opus-wb` to the application menu and keeps a list of what
it installed.

```sh
./install.sh --check      # report missing build dependencies
./install.sh --deps       # print the packages for Arch or openSUSE
./install.sh              # build and install for the current user
./install.sh --default    # ... and make opus-wb the default web browser
./install.sh --uninstall  # remove it and restore the previous default browser
```

`--system` installs under `/usr/local`, and `--prefix DIR` under another folder.
`./install.sh --help` lists every option.

Run the installer again to update: it rebuilds only what changed and prepares
`third_party/` again when the patches change. The first build compiles Servo,
takes long, and needs about 15 GB of disk space. Uninstalling keeps your
profiles, and the installer never touches Kite's files.

## Build and start without installing

```sh
crates/kweb/servo-patches/prepare.sh   # once: Servo's crates, pdf.js, parakeet.cpp
cargo build --release
./target/release/opus-wb
```

The [development guide](../development/README.md#building) has more on building.

A new profile opens a welcome page that offers to import bookmarks and asks for
a search engine and a privacy level. The user guide describes the
[first launch](user-guide.md#first-launch).

## Command line

```sh
opus-wb https://kde.org        # open an address
opus-wb --private              # a private window
opus-wb --profile work         # another profile
opus-wb --help                 # every option
```

## Your data

`opus-wb` keeps its data in `~/.local/share/opus-wb`, apart from Kite's. To try
it without touching your profile, give it another folder:

```sh
OPUS_WB_DATA_DIR=/tmp/opus-wb ./target/release/opus-wb
```

`opus:config` in the address bar lists every setting.

## The two engines

QtWebEngine shows pages by default. kweb, built on Servo, is experimental and
off by default. [kweb](../kweb-engine/kweb.md) says what works in it.

## Use it with the Plasma Opus suite

[Set up the suite](../integrations/README.md#set-up-the-suite) says how to
connect `opus-wb` to `opus-fm`, `opus-mc`, and Plasma Opus Kandies.
