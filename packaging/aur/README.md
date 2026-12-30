# `opus-wb` on the AUR (draft)

One package, taken over from Kite's draft. It is not published: the AUR needs an account
of the maintainer's with an SSH key, and a package lives in a git repository of its
own there (`ssh://aur@aur.archlinux.org/<name>.git`), holding the `PKGBUILD` and the
`.SRCINFO` that `makepkg --printsrcinfo` writes from it.

**On hold (2026-12-13):** the AUR is not registering new accounts for now, after a
flood of new accounts made to attack it. Check from time to time whether registration
(aur.archlinux.org/register) is open again; until then nothing can be published.

The package is named after the command, `opus-wb`.

| Package | What it installs | For each release |
|---|---|---|
| `opus-wb` | `opus-wb` built from the tag's source against Arch's Qt, KDE Frameworks and GStreamer | `pkgver`, the tarball's checksum; `_pdfjs`/`_mozjs`/`_parakeet`/`_ggml` and their checksums when `crates/kweb/pdfjs/pdfjs.txt`, mozjs or `crates/kweb-dictation/parakeet/sources.txt` change |

It builds from source:
`cargo fetch`, then `prepare.sh` makes kweb's patched Servo crates from cargo's cache and
pdf.js from its zip and parakeet.cpp from its archives, and SpiderMonkey is Servo's published build (`MOZJS_ARCHIVE`). On
2026-12-13 Arch had the versions this is built against elsewhere: QtWebEngine 6.140.0,
KDE Frameworks 6.32, Rust 1.100, GStreamer 1.28. `opus-wb` uses no private Qt headers, so
Arch's Qt updates need no rebuild unless a library's soname changes.

Not tried on Arch yet: the draft has not been built with `makepkg`. The checksums of
`opus-wb`'s own files are left out (`SKIP`) until there is a release.
