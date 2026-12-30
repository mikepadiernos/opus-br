#!/bin/sh
# Opus BR's checks, as CI runs them (.github/workflows/ci.yml): the layout of Opus BR's Rust
# code (rustfmt.toml; `cargo fmt -p opus-br -p opus-br-core -p opus-br-bus -p kweb -p kweb-mse -p kweb-capture -p kweb-rtc -p kweb-print -p kweb-spelling -p kweb-editing -p kweb-eme -p kweb-gamepad -p kweb-speech -p kweb-bridge -p kweb-sandbox -p kweb-sound -p kweb-files -p kweb-access -p kweb-codecs -p kweb-push -p kweb-dictation` mends it), the
# Rust tests of the whole workspace, that the opus-br binary starts, the JavaScript
# tests, and the installer's test. From the repository's root, after
# crates/kweb/servo-patches/prepare.sh:
#
#   scripts/check.sh
set -eu
cd "$(dirname "$0")/.."
rustfmt --check --edition 2021 $(git ls-files 'crates/*.rs')
cargo test --workspace --locked
cargo build -p opus-br --locked
target/debug/opus-br --version
node --test crates/opus-br-core/src/webext/js/*.test.js crates/opus-br/qml/*.test.js crates/opus-br/plugins/*/*.test.js
scripts/install-test.sh
