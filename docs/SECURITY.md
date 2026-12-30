# Security

## Supported versions

Only the latest release of `opus-wb` gets security fixes. Releases come often, and each
replaces the one before; please update before reporting.

## Reporting a problem

Please report security problems privately, not in a public issue: on the repository's
**Security** tab, choose **Report a vulnerability** (GitHub's private vulnerability
reporting). Only the maintainer sees the report.

What helps:

- the `opus-wb` version (in its About box) and how it was installed (built, or from a package),
- which engine shows the page (QtWebEngine, or kweb),
- what an attacker can do, and the steps or a small page that show it.

Reports are answered as soon as they can be. A fix goes into the next release, and the release
notes say what was fixed once it is out. Tell us if you'd like to be credited.

## What `opus-wb` takes care of

`opus-wb`'s own parts: its address bar and interface, the extension platform (WebExtensions
APIs, native messaging), the content blocker, passwords and form data, profiles and
parental controls, downloads, and kweb (Kite's web engine on Servo, with `opus-wb`'s
patches).

Faults in QtWebEngine (Chromium), Servo, SpiderMonkey, GStreamer or other libraries are
best reported to them; tell us as well when they affect `opus-wb`, so a release can take the
fix or work around it.
