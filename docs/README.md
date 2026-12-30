# Opus BR documentation

For people who use Opus BR, and for those who develop it. New here? Begin with
[getting started](guides/getting-started.md), or with the
[development guide](development/README.md) to build and change it.

> [!NOTE]
>
> Opus BR is based on [Kite](https://github.com/n4n0GH/Kite) 1.1.15, and most of
> the developer pages were written for it. Their dated notes and version numbers
> are about Kite, though they now say Opus BR.

[Organization](#organization) | [Guides](#guides) |
[Integrations](#integrations) | [Project](#project) |
[Development](#development) | [Reference](#reference)

## Organization

```text
docs/
  development/    Building, architecture, the engine kweb, plugins, performance
  guides/         Using the browser
  integrations/   Working with the rest of the Plasma Opus suite
  parity/         What is supported, held against other engines
  philosophy/     Scope, principles, and origin
```

The root of `docs/` holds this index and the documents about the project as a
whole, named in capitals. Every other document has a lowercase name and is in
the folder for its purpose, where a `README.md` is the folder's index.

## Guides

- [Getting started](guides/getting-started.md): requirements, building, and the
  first launch.
- [User guide](guides/user-guide.md): every feature, the settings, and the known
  limitations.

## Integrations

- [Overview](integrations/README.md): setting up the suite, and what is
  proposed.
- [opus-fm](integrations/opus-fm.md): files, downloads, and folders.
- [opus-mc](integrations/opus-mc.md): mail, calendar, contacts, news, notes, and
  tasks.
- [Plasma Opus Kandies](integrations/plasma-opus-kandies.md): themes, icons, and
  panel parts.

## Project

- [Scope and origin](philosophy/scope.md): what Opus BR is for, and the credit
  to Kite.
- [Roadmap](ROADMAP.md): what is planned, and what is done.
- [Caveats](CAVEATS.md): limitations of the project.
- [Issues](https://github.com/mikepadiernos/opus-br/issues): the status of the
  work.
- [Security](SECURITY.md): reporting a problem.

## Development

- [Development guide](development/README.md): building, testing, and packaging.
  [Contributing](CONTRIBUTING.md) has the checks and conventions.
- [In plain words](development/in-plain-words.md): the short version of these
  pages, for readers who do not write Rust, QML, or C++ every day.
- [Architecture](development/architecture.md): the core components, how Rust,
  C++, and QML are joined, and how the main things flow through them.
- [Interface](development/ui.md): which file defines which window, menu, dialog,
  and settings page.
- [Parental controls](development/parental-controls.md): child profiles, and
  what they do and do not hold against.
- [Plugins](development/plugins.md): writing, handing out, and installing native
  plugins, with a complete example.
- [kweb](development/kweb.md): the experimental engine built on Servo, how it is
  put together, and what is missing against QtWebEngine.
- [Performance](development/performance.md): Kite measured against Falkon and
  Firefox in November 2026.

These pages name files and functions rather than line numbers, so they stay
useful as the code moves. If you rename something they mention, update them too.

## Reference

- [What kweb supports](parity/kweb-status.md): the kinds of `<input>` and every
  CSS property. `parity/kweb-status/make.py` writes it; do not edit it by hand.
- [Feature comparison](parity/feature-comparison.md): Opus BR beside Chrome and
  Firefox.
