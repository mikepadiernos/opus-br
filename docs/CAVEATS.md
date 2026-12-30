# Caveats and limitations

Limitations of Opus BR as a project. Those of its features are in the
[user guide](guides/user-guide.md#known-limitations).

## Kite's artwork is still in use

- **Current behavior:** The application icon, the logo in letters on the error
  screen, and the start page screenshot are Kite's.
- **Impact:** With both browsers installed, their icons look the same.
- **Tracking:** [#3](https://github.com/mikepadiernos/opus-br/issues/3).

## No packages are published

- **Current behavior:** There is no release, AppImage, or Flatpak. The Flatpak
  workflow needs a signing key and GitHub Pages, which are not set up. The AUR
  and openSUSE packages are untested drafts taken over from Kite.
- **Recommendation:** Build from source, as the
  [development guide](development/README.md) says.

## Kite's data is not imported

- **Current behavior:** Opus BR starts with a new profile. It does not read
  Kite's profiles, passwords, or settings.
- **Impact:** A settings file exported by Kite is refused, as it is marked as
  Kite's and names Kite's addresses.
- **Recommendation:** Export bookmarks (HTML) and passwords (CSV) in Kite and
  import them in Opus BR. Delete the CSV file afterwards: it is not encrypted.

## Search engines may not know the new name

- **Current behavior:** Search addresses say `opus-br` (`t=` for DuckDuckGo,
  `client=` for Google) where Kite's said `kite`. The privacy level High and
  above leaves these out.
- **Impact:** None known. How the search engines treat the new value has not
  been checked.
