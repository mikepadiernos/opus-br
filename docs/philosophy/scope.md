# Scope and objectives

Opus BR is the web browser of the Plasma Opus suite: a browser that belongs on
the Plasma desktop and runs Firefox extensions.

> [!NOTE]
>
> This page gives the direction. The
> [issue tracker](https://github.com/mikepadiernos/opus-br/issues) has the
> status of the work.

## In scope

- Linux with KDE Plasma.
- Firefox WebExtensions, QtWebEngine, and the experimental engine kweb.
- Working alongside `opus-fm` and `opus-mc`, following the suite's shared design
  system.

## Out of scope

- Changing or replacing an installed Kite, or reading its data unasked.
- Following Kite's releases. A fix of Kite's may be taken over by a change of
  its own that names where it is from.

## Principles and constraints

- **Independent:** its own identity, data, and releases.
- **Credited:** Kite is named wherever the application describes itself.
- **License:** GPL-3.0-or-later, as Kite's.
