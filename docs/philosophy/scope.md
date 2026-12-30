# Scope and objectives

`opus-wb` is the web browser of the Plasma Opus suite: a browser that belongs on
the Plasma desktop and runs Firefox extensions.

> [!NOTE]
>
> This page gives the direction. The
> [issue tracker](https://github.com/mikepadiernos/opus-wb/issues) has the
> status of the work.

## In scope

- Linux with KDE Plasma.
- Firefox WebExtensions, QtWebEngine, and the experimental engine kweb.
- Close [integration](../integrations/README.md) with `opus-fm`, `opus-mc`, and
  Plasma Opus Kandies, following the suite's shared design system.

## Out of scope

- Changing or replacing an installed Kite, or reading its data unasked.
- Following Kite's releases. A fix of Kite's may be taken over by a change of
  its own that names where it is from.

## Principles and constraints

- **Independent:** its own identity, data, and releases.
- **Credited:** Kite is named wherever the application describes itself.
- **License:** GPL-3.0-or-later, as Kite's.

## Origin and credits

`opus-wb` is based on [Kite](https://github.com/n4n0GH/Kite) 1.1.15 by
[n4n0GH](https://github.com/n4n0GH) and the Kite contributors, who wrote the
browser and its engine, kweb. Kite itself is modelled on
[Falkon](https://invent.kde.org/network/falkon).

`opus-wb` has been developed independently since. Its problems belong in its own
[issue tracker](https://github.com/mikepadiernos/opus-wb/issues), not in Kite's.
