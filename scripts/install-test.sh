#!/usr/bin/env bash
# Tests install.sh without building: package lists, option handling, the
# dependency check, install, --default and --uninstall. It runs the installer in
# a throwaway checkout and home folder, with stand-ins for Cargo, Qt and the
# desktop's tools, so nothing of yours is read or changed.
#
#   scripts/install-test.sh
set -euo pipefail

root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd -P)"
tmp="$(mktemp -d)"
trap 'rm -rf -- "$tmp"' EXIT

src="$tmp/src" fake="$tmp/bin" state="$tmp/state" home="$tmp/home"
mkdir -p "$src/data" "$fake" "$state/mime" "$home" "$tmp/qml"
sed "s|/etc/os-release|$tmp/os-release|g" "$root/install.sh" >"$src/install.sh"
cp "$root/Cargo.toml" "$src/"
cp "$root"/data/io.github.mikepadiernos.opus-wb.{desktop,svg,metainfo.xml} "$src/data/"
for dir in crates/kweb/servo-patches crates/kweb/pdfjs crates/kweb-dictation/parakeet \
    third_party/servo third_party/pdfjs third_party/parakeet; do
    mkdir -p "$src/$dir"
    echo one >"$src/$dir/file"
done
printf '#!/bin/sh\necho prepared >>"%s/prepared"\n' "$state" >"$src/crates/kweb/servo-patches/prepare.sh"
chmod +x "$src/crates/kweb/servo-patches/prepare.sh"
for dir in QtWebEngine QtWebChannel org/kde/kirigami org/kde/desktop; do mkdir -p "$tmp/qml/$dir"; done

stub() {
    printf '#!/usr/bin/env bash\n%s\n' "$2" >"$fake/$1"
    chmod +x "$fake/$1"
}
for tool in c++ clang cmake objcopy patch curl unzip update-desktop-database kbuildsycoca6; do
    stub "$tool" 'exit 0'
done
stub pkg-config "[[ \"\$2\" != \"\$(cat '$state/missing' 2>/dev/null)\" ]]"
stub rustc "echo \"rustc \$(cat '$state/rust' 2>/dev/null || echo 1.99.0) (stand-in)\""
stub qmake6 "case \"\$2\" in QT_VERSION) echo 6.10.1 ;; QT_INSTALL_QML) echo '$tmp/qml' ;; esac"
# Cargo: records its arguments and makes a browser that answers --version.
stub cargo "echo \"\$*\" >'$state/cargo'
while ((\$#)); do [[ \"\$1\" == --target-dir ]] && dir=\"\$2\"; [[ \"\$1\" == --release ]] && profile=release; shift; done
mkdir -p \"\$dir/\${profile:-debug}\" && touch \"\$dir/CACHEDIR.TAG\"
printf '#!/bin/sh\necho opus-wb 0.1.0\n' >\"\$dir/\${profile:-debug}/opus-wb\"
chmod +x \"\$dir/\${profile:-debug}/opus-wb\""
# xdg-mime and xdg-settings: the defaults are files in the state folder.
stub xdg-mime "file=\"$state/mime/\${3//\//_}\"
case \"\$1\" in
    query) cat \"$state/mime/\${3//\//_}\" 2>/dev/null || true ;;
    default) shift; app=\"\$1\"; shift; for m in \"\$@\"; do echo \"\$app\" >\"$state/mime/\${m//\//_}\"; done ;;
esac"
stub xdg-settings "echo \"\$3\" >'$state/browser'"

run() {
    env -u XDG_DATA_HOME -u XDG_STATE_HOME -u CARGO_TARGET_DIR -u OPUS_WB_BUILD_DIR -u CARGO -u RUSTC \
        HOME="$home" PATH="$fake:/usr/bin:/bin" QMAKE="$fake/qmake6" NO_COLOR=1 \
        bash "$src/install.sh" "$@"
}
fail() {
    printf 'install-test: %s\n' "$*" >&2
    exit 1
}
expect_error() { # message, arguments
    local message="$1" output
    shift
    if output="$(run "$@" 2>&1)"; then fail "accepted: $*"; fi
    [[ "$output" == *"$message"* ]] || fail "$*: expected '$message', got: $output"
}
mime() { cat "$state/mime/${1//\//_}" 2>/dev/null || true; }

# Packages for each family.
printf 'ID=cachyos\nID_LIKE=arch\n' >"$tmp/os-release"
output="$(run --deps)"
[[ "$output" == *'sudo pacman -S --needed base-devel rust clang'* && "$output" == *' qt6-webengine '* ]] || fail "Arch: $output"
[[ "$output" == *'kwallet'* && "$output" == *'Rust 1.98 or later'* ]] || fail "Arch: $output"
printf 'ID=opensuse-tumbleweed\nID_LIKE="opensuse suse"\n' >"$tmp/os-release"
output="$(run --deps)"
[[ "$output" == *'sudo zypper install gcc-c++ cargo rust'* && "$output" == *' qt6-webenginecore-devel '* ]] || fail "openSUSE: $output"
printf 'ID=gentoo\n' >"$tmp/os-release"
output="$(run --deps)"
[[ "$output" == *'are not known'* && "$output" == *'gstreamer-webrtc-1.0'* ]] || fail "unknown: $output"

# Options.
expect_error 'unknown option: --nope' --nope
expect_error '--jobs needs a number' --jobs
expect_error 'positive number' --jobs 0
expect_error '--prefix needs a directory' --prefix
expect_error 'unsafe install prefix' --prefix /
expect_error 'cannot contain' --prefix "$tmp/a\$b"
expect_error 'cannot be combined' --check --uninstall
expect_error 'cannot be combined' --default --build-only
expect_error 'cannot be combined' --uninstall --clean
[[ "$(run --help)" == *--uninstall* ]] || fail "--help lacks --uninstall"

# The dependency check.
run --check >/dev/null || fail "--check failed with everything there"
echo libva >"$state/missing"
expect_error 'libva (development files)' --check
rm "$state/missing"
echo 1.80.0 >"$state/rust"
expect_error 'Rust 1.80.0 is too old' --check
rm "$state/rust"
mv "$tmp/qml/org/kde/kirigami" "$tmp/kirigami"
expect_error 'org.kde.kirigami (QML module)' --check
mv "$tmp/kirigami" "$tmp/qml/org/kde/kirigami"

# Install for the user: a release build with every file in place.
local_prefix="$home/.local"
run >"$tmp/out" 2>&1 || fail "install failed: $(cat "$tmp/out")"
grep -q 'Using third_party/ as it is' "$tmp/out" || fail "third_party/ was not used as it is"
[[ ! -e "$state/prepared" ]] || fail "third_party/ was made anew without being asked"
[[ " $(cat "$state/cargo") " == *' --release '*' --locked '* || " $(cat "$state/cargo") " == *' --locked '*' --release '* ]] ||
    fail "cargo: $(cat "$state/cargo")"
for file in bin/opus-wb share/applications/io.github.mikepadiernos.opus-wb.desktop \
    share/icons/hicolor/scalable/apps/io.github.mikepadiernos.opus-wb.svg \
    share/metainfo/io.github.mikepadiernos.opus-wb.metainfo.xml lib/opus-wb/install-manifest.txt; do
    [[ -f "$local_prefix/$file" ]] || fail "not installed: $file"
done
grep -qx "Exec=$local_prefix/bin/opus-wb -- %u" "$local_prefix/share/applications/io.github.mikepadiernos.opus-wb.desktop" ||
    fail "the desktop file does not start the installed browser"
grep -qx "Exec=$local_prefix/bin/opus-wb --private" "$local_prefix/share/applications/io.github.mikepadiernos.opus-wb.desktop" ||
    fail "the private window action does not start the installed browser"
[[ "$(wc -l <"$local_prefix/lib/opus-wb/install-manifest.txt")" -eq 5 ]] || fail "the manifest lists more than was installed"
[[ -z "$(mime x-scheme-handler/https)" ]] || fail "made the default browser without --default"
run >/dev/null 2>&1 || fail "installing again over its own install failed"

# --default records the browser before, --uninstall gives it back and keeps the profiles.
echo firefox.desktop >"$state/mime/x-scheme-handler_https"
echo firefox.desktop >"$state/mime/x-scheme-handler_http"
run --default >"$tmp/out" 2>&1 || fail "--default failed: $(cat "$tmp/out")"
[[ "$(mime x-scheme-handler/https)" == io.github.mikepadiernos.opus-wb.desktop ]] || fail "not the default for https"
[[ "$(cat "$state/browser")" == io.github.mikepadiernos.opus-wb.desktop ]] || fail "xdg-settings was not told"
mkdir -p "$home/.local/share/opus-wb/default" "$home/.local/share/dbus-1/services" "$home/.local/share/krunner/dbusplugins"
echo kept >"$home/.local/share/opus-wb/default/settings.json"
printf "Exec='%s/bin/opus-wb' '--push-keeper'\n" "$local_prefix" >"$home/.local/share/dbus-1/services/io.github.mikepadiernos.opus-wb.push0000abcd.service"
printf "Exec='/usr/bin/opus-wb' '--push-keeper'\n" >"$home/.local/share/dbus-1/services/io.github.mikepadiernos.opus-wb.push1111abcd.service"
echo runner >"$home/.local/share/krunner/dbusplugins/io.github.mikepadiernos.opus-wb.desktop"
run --uninstall >"$tmp/out" 2>&1 || fail "--uninstall failed: $(cat "$tmp/out")"
[[ ! -e "$local_prefix/bin/opus-wb" && ! -e "$local_prefix/lib/opus-wb" ]] || fail "files left after --uninstall"
[[ "$(mime x-scheme-handler/https)" == firefox.desktop && "$(mime x-scheme-handler/http)" == firefox.desktop ]] ||
    fail "the previous default browser is not back"
[[ "$(mime text/html)" == io.github.mikepadiernos.opus-wb.desktop ]] || fail "a type that had no default before was changed"
[[ "$(cat "$state/browser")" == firefox.desktop ]] || fail "xdg-settings was not given the previous browser back"
[[ -f "$home/.local/share/opus-wb/default/settings.json" ]] || fail "the profiles were removed"
[[ ! -e "$home/.local/share/dbus-1/services/io.github.mikepadiernos.opus-wb.push0000abcd.service" ]] || fail "this install's push service is left"
[[ -e "$home/.local/share/dbus-1/services/io.github.mikepadiernos.opus-wb.push1111abcd.service" ]] || fail "another install's push service was removed"
# (Another opus-wb on PATH, such as a package's, still uses KRunner's file.)
if [[ -z "$(PATH=/usr/bin:/bin type -P opus-wb || true)" ]]; then
    [[ ! -e "$home/.local/share/krunner/dbusplugins/io.github.mikepadiernos.opus-wb.desktop" ]] || fail "KRunner's file is left"
else
    [[ -e "$home/.local/share/krunner/dbusplugins/io.github.mikepadiernos.opus-wb.desktop" ]] || fail "KRunner's file was removed while another install uses it"
fi
expect_error 'nothing to uninstall' --uninstall

# Files it did not write are left alone, under another prefix too.
other="$tmp/with space"
mkdir -p "$other/bin"
echo mine >"$other/bin/opus-wb"
expect_error 'refusing to overwrite' --prefix "$other"
rm "$other/bin/opus-wb"
run --prefix "$other" >/dev/null 2>&1 || fail "install under a prefix with a space failed"
grep -qx "Exec=\"$other/bin/opus-wb\" -- %u" "$other/share/applications/io.github.mikepadiernos.opus-wb.desktop" ||
    fail "a prefix with a space is not quoted in the desktop file"
echo /etc/passwd >>"$other/lib/opus-wb/install-manifest.txt"
expect_error 'refusing to remove' --uninstall --prefix "$other"
[[ -f "$other/bin/opus-wb" ]] || fail "removed files despite a manifest it did not write"

# third_party/ is made anew when the patches change, unless it was changed by hand.
touch -d '2000-01-01' "$src"/third_party/*/file
printf '%s\n' 0 >"$src/third_party/.install-stamp"
run --build-only >/dev/null 2>&1 || fail "--build-only failed"
[[ "$(cat "$state/prepared")" == prepared ]] || fail "third_party/ was not made anew after the patches changed"
echo two >"$src/crates/kweb/servo-patches/file"
touch -d '2000-01-01' "$src/third_party/.install-stamp"
echo edited >"$src/third_party/servo/file"
expect_error 'so did files in third_party/' --build-only

echo "install-test: all passed"
