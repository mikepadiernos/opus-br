# Caveats and limitations

Limitations of `opus-wb` as a project. Those of its features are in the
[user guide](guides/user-guide.md#known-limitations).

## Kite's artwork is still in use

- **Current behavior:** The logo in letters on the error screen and the start
  page screenshot are Kite's. The application icon is `opus-wb`'s own; see
  [branding](BRANDING.md).
- **Impact:** A crashed tab or a failed page shows Kite's logo.
- **Tracking:** [#3](https://github.com/mikepadiernos/opus-wb/issues/3).

## No packages are published

- **Current behavior:** There is no release. The AUR and openSUSE packages are
  untested drafts taken over from Kite.
- **Recommendation:** Build and install from source with `./install.sh`, as
  [getting started](guides/getting-started.md#install) says.

## Kite's data is not imported

- **Current behavior:** `opus-wb` starts with a new profile. It does not read
  Kite's profiles, passwords, or settings.
- **Impact:** A settings file exported by Kite is refused, as it is marked as
  Kite's and names Kite's addresses.
- **Recommendation:** Export bookmarks (HTML) and passwords (CSV) in Kite and
  import them in `opus-wb`. Delete the CSV file afterwards: it is not encrypted.

## Search engines may not know the new name

- **Current behavior:** Search addresses say `opus-wb` (`t=` for DuckDuckGo,
  `client=` for Google) where Kite's said `kite`. The privacy level High and
  above leaves these out.
- **Impact:** None known. How the search engines treat the new value has not
  been checked.
