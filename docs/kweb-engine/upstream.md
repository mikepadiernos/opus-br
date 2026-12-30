# Following Kite's kweb

kweb is Kite's web engine, and Kite keeps developing it. `opus-wb` uses kweb as
Kite left it at a given commit, and takes Kite's later changes in by hand. This
page explains how that commit is recorded, how Kite's progress is reported, and
how a change is taken in.

> [!NOTE]
>
> The report only says what Kite changed. Nothing is applied by itself, and a
> change appears in `opus-wb` once someone takes it in by pull request.

## What is recorded

`kweb-upstream/kite-commit` names the Kite commit that kweb was last brought up
to, as a full hash. It starts at Kite 1.1.15 (`5f495a5`), the baseline `opus-wb`
is based on.

## The report

`kweb-upstream/report.py` compares that commit with Kite's newest one and
writes:

- every later Kite commit that touches kweb: its crates (`crates/kweb*`),
  Servo's patches, or kweb's pages, with how many of its other files are Kite's
  browser
- the Servo version kweb is built on, at both ends
- what kweb supports, as Kite's `docs/kweb-status.md` counts it: CSS properties,
  and the checks the kinds of `<input>` pass

Each Monday, `.github/workflows/kweb-upstream.yml` fetches Kite and keeps one
open issue, **kweb in Kite since the last sync**, up to date with the report.
When Kite adds commits that touch kweb, it comments on the issue, so that
watchers hear of them. It can also be run by hand from the Actions tab.

To see the report locally, with the `upstream` remote set to Kite:

```sh
git fetch --tags upstream master
kweb-upstream/report.py
```

`python3 -m unittest discover -s kweb-upstream` tests the report on a made-up
Kite repository, without the network. CI runs it as `kweb upstream report`.

## Taking a change in

1. Open an issue for the Kite commits to take in, and a branch from `develop`,
   as for any change.
2. Apply each commit with Kite's paths turned into `opus-wb`'s:

   ```sh
   git format-patch -1 --stdout <commit> \
     | sed -e 's#crates/kite-core/#crates/opus-wb-core/#g' \
           -e 's#crates/kite-bus/#crates/opus-wb-bus/#g' \
           -e 's#crates/kite/#crates/opus-wb/#g' \
           -e 's#docs/kweb\.md#docs/kweb-engine/kweb.md#g' \
           -e 's#docs/kweb-status\.md#docs/kweb-engine/kweb-status.md#g' \
           -e 's#docs/kweb-status/#kweb-status/#g' \
     | git am -3
   ```

   Where Kite's code names Kite (`kite`, `Kite`, `io.github.n4n0gh.kite`),
   resolve the conflict with `opus-wb`'s names. kweb's own pages keep saying
   Kite.

3. When Servo's patches changed, run `crates/kweb/servo-patches/prepare.sh`,
   then build and run the tests.
4. Set `kweb-upstream/kite-commit` to the newest Kite commit taken in, or
   decided against, in the same pull request. The next report starts from it.

Leave out a commit that only serves what `opus-wb` doesn't have, such as Kite's
AppImage, and say so in the pull request.
