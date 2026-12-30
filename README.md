# Plasma Opus Web Browser

Plasma Opus Web Browser (`opus-wb`) is a web browser for KDE Plasma that runs
Firefox extensions. It is the browser of the Plasma Opus suite, beside the file
manager [`opus-fm`](https://github.com/mikepadiernos/opus-fm) and the mail
client [`opus-mc`](https://github.com/mikepadiernos/opus-mc).

![Plasma Opus Web Browser on Plasma, showing its empty start page](.readme/startpage.png)

> [!NOTE]
>
> There is no release yet. Build `opus-wb` from source.

## Start

```sh
./install.sh --deps   # the packages to build with, for Arch or openSUSE
./install.sh          # build and install under ~/.local
```

[Getting started](docs/guides/getting-started.md) lists the requirements, the
installer's options, and the first steps.

## Read on

- [User guide](docs/guides/user-guide.md): features, settings, and known
  limitations
- [Suite integrations](docs/integrations/README.md): `opus-fm`, `opus-mc`, and
  Plasma Opus Kandies
- [Development guide](docs/development/README.md) and
  [contributing](docs/CONTRIBUTING.md)
- [All documentation](docs/README.md)

Report problems in the
[issue tracker](https://github.com/mikepadiernos/opus-wb/issues), and security
problems as the [security page](docs/SECURITY.md) says.

## Credits and license

`opus-wb` is based on [Kite](https://github.com/n4n0GH/Kite) by
[n4n0GH](https://github.com/n4n0GH) and the Kite contributors, with many thanks.
It is [developed independently](docs/philosophy/scope.md#origin-and-credits), so
please report its problems here, not to Kite.

[GPL-3.0-or-later](LICENSE), as Kite is.
