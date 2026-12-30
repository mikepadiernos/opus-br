# Opus BR documentation

Opus BR is based on [Kite](https://github.com/n4n0GH/Kite) 1.1.15, and most of these pages were written for
it. Their dated notes and version numbers are about Kite, though they now say Opus BR.

**Using it:** [getting started](guides/getting-started.md), the [user guide](guides/user-guide.md), and how it
[compares with other browsers](../FEATURE_COMPARISON.md).

**With the suite:** [integrations](integrations/README.md) with [opus-fm](integrations/opus-fm.md),
[opus-mc](integrations/opus-mc.md) and [Plasma Opus Kandies](integrations/plasma-opus-kandies.md).

**The project:** its [scope and origin](philosophy/scope.md) and its [caveats](CAVEATS.md).

**Developing it:** the [development guide](development/README.md) covers building and packaging, and these
pages the rest:

| Read this | For |
|---|---|
| [in-plain-words.md](in-plain-words.md) | The short version of all of these, for readers who don't write Rust, QML or C++ every day: what the parts are, what happens when, and the words the code uses |
| [architecture.md](architecture.md) | The core components, how Rust, C++ and QML are glued together, and how the main things flow through them |
| [ui.md](ui.md) | Which file defines which window, menu, dialog and settings page |
| [parental-controls.md](parental-controls.md) | Child profiles: the parent password, the lists of blocked sites, safe search, what a child's profile may do, and what none of it holds against |
| [plugins.md](plugins.md) | The native plugin system: writing, handing out and installing plugins, with a complete example |
| [kweb.md](kweb.md) | kweb, Opus BR's own web engine on Servo (experimental, off by default): how it is put together, what works, what is missing against QtWebEngine, and what extensions and plugins need from it |
| [kweb-status.md](kweb-status.md) | What kweb supports: the kinds of `<input>` and every CSS property, each as supported, partial or not (written by `kweb-status/make.py`) |
| [performance.md](performance.md) | Kite measured against Falkon and Firefox (November 2026): startup, memory, idle CPU, Speedometer, and what the measuring changed in Kite |

These pages name files and functions rather than line numbers, so they stay useful as the code
moves. If you rename something they mention, update them too.
