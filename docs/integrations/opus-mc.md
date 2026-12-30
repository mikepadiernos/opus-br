# opus-mc integration

How `opus-wb` works with the Plasma Opus mail client,
[`opus-mc`](https://github.com/mikepadiernos/opus-mc), which has mail, calendar,
contacts, news, notes, and tasks.

> [!NOTE]
>
> [What works today](#what-works-today) was checked by reading both projects'
> source, not by running them together
> ([#8](https://github.com/mikepadiernos/opus-wb/issues/8)).
> [Proposed](#proposed) work is not implemented.

## What works today

- **Mail links:** a `mailto:` link on a page opens a new message in the default
  mail client, after `opus-wb` has asked. The message stays unsent.
- **Links in messages:** `opus-mc` opens links, news articles, and sign-in pages
  in the default browser.
- **Calendar files:** a downloaded `.ics` file can be imported in `opus-mc`.
- **Webmail instead:** a site can ask to open mail links itself. Allowing it
  sends them to that site and not to `opus-mc`; the permission is in the site's
  settings.

> [!WARNING]
>
> A mail link can name local files to attach, and `opus-mc` attaches them. `opus-wb`
> shows the link when it asks, but does not remove those files yet
> ([#7](https://github.com/mikepadiernos/opus-wb/issues/7)). Look at the
> attachments of a message that a page started before you send it.

## Interfaces

| Interface                       | Provider  | Use in `opus-wb`                        |
| ------------------------------- | --------- | ------------------------------------- |
| `x-scheme-handler/mailto`       | `opus-mc` | Start a message                       |
| `attach` in a `mailto:` address | `opus-mc` | Proposed, for files the user chose    |
| Folder of Markdown notes        | The user  | Proposed                              |
| `http` and `https` links        | `opus-wb`   | Open addresses as the default browser |

The D-Bus service `io.github.mikepadiernos.opus_mc.p…` is internal to `opus-mc`.
Do not call it.

## Proposed

1. **Leave out attachments from pages' mail links**
   ([#7](https://github.com/mikepadiernos/opus-wb/issues/7)): remove what names
   a file before the link leaves `opus-wb`.
2. **Send by Email**
   ([#10](https://github.com/mikepadiernos/opus-wb/issues/10)): for the page, a
   link, the selected text, or a finished download. It uses `mailto:`, so any
   mail client works.
3. **Save as a Markdown note**
   ([#11](https://github.com/mikepadiernos/opus-wb/issues/11)): put an article
   or a selection in a folder the user picks, with its title, address, and date.
   With the notes folder of `opus-mc`, the note appears there.
4. **Add a feed to News**
   ([#12](https://github.com/mikepadiernos/opus-wb/issues/12)): show that a page
   has a feed and offer to add it. `opus-mc` first needs a documented way to
   receive one.
5. **Mail entry** ([#13](https://github.com/mikepadiernos/opus-wb/issues/13)):
   in the menu, the toolbar, and the command palette. Calendar, Contacts, News,
   Notes, and Tasks follow once `opus-mc` has desktop actions for them.

The roadmap's [M09](../ROADMAP.md#m09-opus-mc) has the later ideas.

## Boundaries

- Never send a message, or attach a file that a page named.
- Never read the accounts, messages, settings, or credentials of `opus-mc`.
- Never overwrite a note; pick another name instead.
- Each application signs in to a server by itself.
