# Opus BR roadmap

What is planned, and what is done. The
[project board](https://github.com/users/mikepadiernos/projects/6) has the
status of the work.

## Planned

- [ ] Extension APIs that are missing: `find` and `tabGroups`
- [ ] Passkeys (WebAuthn) of the browser's own; those kept in a password manager
      extension work
- [ ] [Integration with the Plasma Opus suite](https://github.com/mikepadiernos/opus-br/issues/6),
      in the [proposed order](integrations/README.md)
- [ ] [An icon and logo of its own](https://github.com/mikepadiernos/opus-br/issues/3)

## Done

Most of this was done in Kite, before Opus BR was made from it.

### Day to day

- [x] Reader view
- [x] Tab search
- [x] Printing dialog instead of only print to PDF
- [x] Ctrl+Shift+N for a new private window
- [x] Deleting single pages from the history sidebar
- [x] Passwords and form autofill in iframes
- [x] Profile picker

### Setting Opus BR apart

- [x] Tree-style nested tabs
- [x] Named sessions
- [x] Mouse gestures
- [x] Handing `smb://`, `sftp://` and similar addresses to the system, instead
      of KIO integration
- [x] The look of Dolphin and other KDE applications for the panel on
      Ctrl+Shift+E
- [x] Command palette for settings and actions, on Ctrl+Shift+P and Ctrl+Alt+I
- [x] Plugin system for features that not all users need or want

### Bigger projects

- [x] Containers for extensions (`contextualIdentities`)
- [x] Export and import of settings to a file, instead of sync
- [x] Import of bookmarks directly from other browsers
- [x] Cookie manager and certificate exceptions, as in Falkon
- [x] Picture-in-picture as a plugin that stays on top on Wayland
- [x] Vim keys as a plugin, with a popup like that on Ctrl+Shift+E
