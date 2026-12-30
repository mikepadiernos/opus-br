#!/bin/sh
# opus-wb's checks, as CI runs them (.github/workflows/ci.yml): the layout of opus-wb's Rust
# code (rustfmt.toml; `cargo fmt -p opus-wb -p opus-wb-core -p opus-wb-bus -p kweb -p kweb-mse -p kweb-capture -p kweb-rtc -p kweb-print -p kweb-spelling -p kweb-editing -p kweb-eme -p kweb-gamepad -p kweb-speech -p kweb-bridge -p kweb-sandbox -p kweb-sound -p kweb-files -p kweb-access -p kweb-codecs -p kweb-push -p kweb-dictation` mends it), the
# Rust tests of the whole workspace, that the opus-wb binary starts, the JavaScript
# tests, the installer's test, and the kweb upstream report's. From the repository's
# root, after
# crates/kweb/servo-patches/prepare.sh:
#
#   scripts/check.sh
set -eu
cd "$(dirname "$0")/.."
rustfmt --check --edition 2021 $(git ls-files 'crates/*.rs')
cargo test --workspace --locked
cargo build -p opus-wb --locked
target/debug/opus-wb --version
node --test crates/opus-wb-core/src/webext/js/*.test.js crates/opus-wb/qml/*.test.js crates/opus-wb/plugins/*/*.test.js
scripts/install-test.sh
python3 -m unittest discover -s kweb-upstream
