# opus-fm integration

How Opus BR works with the Plasma Opus file manager,
[`opus-fm`](https://github.com/mikepadiernos/opus-fm), which manages files and
downloads.

> [!NOTE]
>
> [What works today](#what-works-today) was checked by reading both projects'
> source, not by running them together
> ([#8](https://github.com/mikepadiernos/opus-br/issues/8)).
> [Proposed](#proposed) work is not implemented.

## What works today

- **Show in Folder:** a finished download is selected in the default file
  manager. `opus-fm` answers while it is the default. If no file manager does,
  Opus BR asks the desktop portal.
- **Download with `opus-fm`:** in one of the two ways
  [below](#hand-over-downloads).
- **Open web links:** links opened from `opus-fm` go to the default browser.

## Hand over downloads

### As the external download manager

This needs no extension and hands over every ordinary download.

1. In Opus BR, open Settings → Downloads and turn on **Use an external download
   manager**.
2. Set **Program** to `opus-fm` and **Arguments** to `--downloads %d`.

`opus-fm` opens its Downloads window and offers the address. It gets the address
only, not your sign-in, so a download that needs one can fail there. Private
windows, saved pages, and files made by a page still download in Opus BR, as
does everything if `opus-fm` cannot start.

### With the browser extension

The Plasma Opus Downloads extension comes with `opus-fm`. It adds **Download
with Plasma Opus** to the context menu, and also passes the file name, the
referring page, and the cookies for the address.

1. In `opus-fm`, open **Preferences › Tools › Downloads** and choose **Install
   Browser Integration**. It registers the extension's helper for Firefox if
   `~/.mozilla` exists. Opus BR reads Firefox's registrations too.
2. In Opus BR's Extensions window, choose **Load Temporary Extension…** and
   select `manifest.json` in the
   [extension's folder](https://github.com/mikepadiernos/opus-fm/tree/develop/src/browserextension).
   It stays until Opus BR quits. To keep it, pack the folder's contents as a
   `.zip` file and install that from the same window.

> [!WARNING]
>
> This path has not been tried in Opus BR. The helper runs outside the browser,
> so it is not expected to start from the Flatpak.

Use one of the two ways, not both: a download could otherwise be offered twice.

## Interfaces

| Interface                                        | Provider  | Use in Opus BR                        |
| ------------------------------------------------ | --------- | ------------------------------------- |
| `org.freedesktop.FileManager1`                   | `opus-fm` | Show a download in its folder         |
| `opus-fm --downloads [address…]`                 | `opus-fm` | External download manager             |
| `org.kde.opusfilemanager.downloads`, native host | `opus-fm` | Used by the extension                 |
| `org.kde.opusfilemanager.Downloads1` (`Add`)     | `opus-fm` | Proposed                              |
| `http` and `https` links                         | Opus BR   | Open addresses as the default browser |

`Downloads1.Add` takes a list of links as JSON, up to 1 MiB, and `opus-fm`
always asks before it adds them.

## Proposed

1. **Offer `opus-fm` for downloads**
   ([#9](https://github.com/mikepadiernos/opus-br/issues/9)): a choice in
   Settings while it is installed, using `Downloads1.Add`. It passes the file
   name and referring page, and cookies only after the user allows it.
2. **Files and Downloads entries**
   ([#13](https://github.com/mikepadiernos/opus-br/issues/13)): in the menu, the
   toolbar, and the command palette.

The roadmap's [M08](../ROADMAP.md#m08-opus-fm) has the later ideas.

`opus-fm` can manage a `pass` password store. Opus BR keeps site passwords in
KDE Wallet, and sharing them is not proposed.

## Boundaries

- Call the standard file manager interface, not `opus-fm` by name, to show
  files.
- Never read the settings, workspaces, or tags of `opus-fm`.
- A failed handoff leaves the download in Opus BR and says so.
