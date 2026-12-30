#!/usr/bin/env bash
# Builds and installs Plasma Opus Web Browser (opus-wb) from this checkout. Each run
# rebuilds only what changed, and --uninstall removes exactly what was installed.
#
#   ./install.sh                 build and install for the current user (~/.local)
#   ./install.sh --default       ... and make it the default web browser
#   ./install.sh --system        build and install under /usr/local (uses sudo)
#   ./install.sh --check         check the build dependencies only
#   ./install.sh --deps          print the packages to install on this distribution
#   ./install.sh --uninstall     remove the install and restore the default browser
#
# Run ./install.sh --help for all options.
set -euo pipefail

SRC_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
BUILD_DIR="${OPUS_WB_BUILD_DIR:-${CARGO_TARGET_DIR:-$SRC_DIR/target}}"
APP_ID=io.github.mikepadiernos.opus-wb
APP_NAME="Plasma Opus Web Browser"
DESKTOP_ID="$APP_ID.desktop"
MIME_TYPES=(x-scheme-handler/http x-scheme-handler/https text/html application/xhtml+xml)
QT_MIN_VERSION=6.9
# Rough peak memory of one compile job, used to cap the default job count.
JOB_MEMORY_KIB=$((2 * 1024 * 1024))

mode=install
mode_set=0
scope=""
prefix=""
make_default=0
install_deps=0
profile=release
jobs=""
clean=0
prepare=0

# ---------------------------------------------------------------------------
# Output
# ---------------------------------------------------------------------------

if [[ -t 1 && -z "${NO_COLOR:-}" ]]; then
    BOLD=$'\033[1m' RED=$'\033[31m' GREEN=$'\033[32m' YELLOW=$'\033[33m' BLUE=$'\033[34m' RESET=$'\033[0m'
else
    BOLD="" RED="" GREEN="" YELLOW="" BLUE="" RESET=""
fi

say() { printf '%s==>%s %s\n' "$BLUE$BOLD" "$RESET" "$*"; }
note() { printf '    %s\n' "$*"; }
warn() { printf '%swarning:%s %s\n' "$YELLOW$BOLD" "$RESET" "$*" >&2; }
die() {
    printf '%serror:%s %s\n' "$RED$BOLD" "$RESET" "$*" >&2
    exit 1
}
heading() { printf '\n%s%s%s\n' "$BOLD" "$*" "$RESET"; }

usage() {
    awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "${BASH_SOURCE[0]}"
    cat <<EOF

Where to install:
  --user             under ~/.local (default; no root needed)
  --system           under /usr/local
  --prefix DIR       under DIR
                     (sudo is used only when the folder is not writable)

Desktop integration:
  --default          make $APP_NAME the default web browser of the
                     current user (undone by --uninstall)

Build:
  --debug            build without optimizations (default: a release build)
  --jobs N, -j N     parallel compile jobs (default: one per CPU core, capped
                     so each job has about 2 GiB of available memory)
  --clean            delete the build output first and build from scratch
  --prepare          make third_party/ anew, dropping changes made in it

Other:
  --check            report missing build dependencies and exit
  --build-only       build without installing
  --deps             print the packages for this distribution and exit
  --install-deps     install those packages, then go on
  --uninstall        remove what was installed and restore the previous default
                     browser; profiles and settings are kept
  -h, --help         show this help

Environment:
  OPUS_WB_BUILD_DIR  build output to use instead of ./target
  QMAKE              the qmake of the Qt to build with (default: the system's)
  NO_COLOR           turn off colored output

The first build compiles the Servo engine: it takes long, and needs about
15 GB of disk space.
EOF
}

# ---------------------------------------------------------------------------
# Arguments
# ---------------------------------------------------------------------------

set_mode() {
    if ((mode_set)) && [[ "$mode" != "$1" ]]; then
        die "--$mode and --$1 cannot be combined (see --help)"
    fi
    mode="$1"
    mode_set=1
}

while (($#)); do
    case "$1" in
        --user) scope=user ;;
        --system) scope=system ;;
        --prefix)
            (($# > 1)) && [[ -n "$2" && "$2" != -* ]] || die "--prefix needs a directory"
            shift
            prefix="$1"
            scope=custom
            ;;
        --prefix=*)
            prefix="${1#*=}"
            [[ -n "$prefix" ]] || die "--prefix needs a directory"
            scope=custom
            ;;
        --default) make_default=1 ;;
        --debug) profile=debug ;;
        --jobs | -j)
            (($# > 1)) || die "$1 needs a number"
            shift
            jobs="$1"
            ;;
        --jobs=*) jobs="${1#*=}" ;;
        --clean) clean=1 ;;
        --prepare) prepare=1 ;;
        --check) set_mode check ;;
        --build-only) set_mode build-only ;;
        --deps) set_mode deps ;;
        --install-deps) install_deps=1 ;;
        --uninstall) set_mode uninstall ;;
        -h | --help)
            usage
            exit 0
            ;;
        *) die "unknown option: $1 (see --help)" ;;
    esac
    shift
done

[[ -z "$jobs" || "$jobs" =~ ^[1-9][0-9]*$ ]] || die "--jobs needs a positive number"
if ((make_default)); then
    [[ "$mode" == install ]] || die "--default cannot be combined with --$mode"
    [[ "$(id -u)" -ne 0 ]] || die "--default must run as your desktop user; --system asks for sudo by itself"
fi
if [[ "$mode" == uninstall || "$mode" == deps ]] && ((clean || prepare || install_deps)); then
    die "--clean, --prepare and --install-deps cannot be combined with --$mode"
fi

case "$scope" in
    system) prefix=/usr/local ;;
    custom) ;;
    *) prefix="$HOME/.local" ;;
esac
prefix="$(realpath -m -- "$prefix")"
BUILD_DIR="$(realpath -m -- "$BUILD_DIR")"
[[ "$prefix" != / && "$prefix" != "$SRC_DIR" ]] || die "unsafe install prefix: $prefix"
# The prefix goes into a desktop file, where these would have to be escaped.
[[ "$prefix" != *[$'\n\r"\\`$%']* ]] ||
    die "the install prefix cannot contain newlines, quotes, backslashes, backticks, dollar or percent signs"

LOG_DIR="$BUILD_DIR/install-logs"
# Not under share/: ~/.local/share/opus-wb is the browser's data folder.
MANIFEST="$prefix/lib/opus-wb/install-manifest.txt"

# Every file an install writes. Nothing else is ever overwritten or removed
# under the prefix.
installed_files() {
    printf '%s\n' "$prefix/bin/opus-wb" \
        "$prefix/share/applications/$DESKTOP_ID" \
        "$prefix/share/icons/hicolor/scalable/apps/$APP_ID.svg" \
        "$prefix/share/metainfo/$APP_ID.metainfo.xml" \
        "$MANIFEST"
}

# Runs a command as root only when the prefix is not writable.
as_owner() {
    local dir="$prefix"
    while [[ ! -e "$dir" ]]; do dir="$(dirname -- "$dir")"; done
    if [[ -w "$dir" ]]; then
        "$@"
    else
        command -v sudo >/dev/null || die "$prefix is not writable and sudo is not available"
        sudo "$@"
    fi
}

# ---------------------------------------------------------------------------
# Dependencies
# ---------------------------------------------------------------------------

ARCH_BUILD=(base-devel rust clang cmake llvm python unzip curl qt6-base qt6-declarative
    qt6-webengine qt6-webchannel gstreamer gst-plugins-base-libs gst-plugins-bad-libs
    fontconfig freetype2 libdrm libglvnd libva libxkbcommon openssl wayland)
ARCH_RUN=(kirigami qqc2-desktop-style gst-plugins-base gst-plugins-good hicolor-icon-theme
    desktop-file-utils xdg-utils)
ARCH_OPTIONAL=(kwallet knotifications purpose syntax-highlighting gst-plugins-bad gst-libav yt-dlp)

SUSE_BUILD=(gcc-c++ cargo rust clang clang-devel cmake llvm-devel binutils patch python3 unzip
    curl pkgconf-pkg-config qt6-base-devel qt6-declarative-devel qt6-quickcontrols2-devel
    qt6-network-devel qt6-widgets-devel qt6-printsupport-devel qt6-webenginecore-devel
    qt6-webchannel-devel libQt6WebEngineQuick6 libQt6WebChannelQuick6 gstreamer-devel
    gstreamer-plugins-base-devel gstreamer-plugins-bad-devel fontconfig-devel freetype2-devel
    libdrm-devel libva-devel libxkbcommon-devel libopenssl-devel wayland-devel)
SUSE_RUN=(kf6-kirigami-imports kf6-qqc2-desktop-style qt6-declarative-imports
    qt6-webchannel-imports qt6-webengine-imports gstreamer-plugins-base gstreamer-plugins-good
    desktop-file-utils xdg-utils)
SUSE_OPTIONAL=(kwallet6 kf6-knotifications-imports kf6-purpose kf6-syntax-highlighting-imports
    gstreamer-plugins-bad gstreamer-plugins-libav yt-dlp)

# What the build looks for with pkg-config.
PKG_MODULES=(Qt6WebEngineCore Qt6WebChannel Qt6PrintSupport egl fontconfig freetype2
    gstreamer-1.0 gstreamer-app-1.0 gstreamer-audio-1.0 gstreamer-codecparsers-1.0
    gstreamer-gl-1.0 gstreamer-play-1.0 gstreamer-sdp-1.0 gstreamer-video-1.0
    gstreamer-webrtc-1.0 libdrm libva openssl wayland-client wayland-egl xkbcommon)

distro_family() {
    local ids=unknown
    if [[ -r /etc/os-release ]]; then
        # shellcheck disable=SC1091
        ids="$(. /etc/os-release && echo "${ID:-} ${ID_LIKE:-}")"
    fi
    case " $ids " in
        *" arch "* | *" cachyos "* | *" manjaro "* | *" endeavouros "*) echo arch ;;
        *" opensuse"* | *" suse "*) echo suse ;;
        *) echo unknown ;;
    esac
}

rust_min_version() {
    sed -n 's/^rust-version = "\([0-9.]*\)"$/\1/p' "$SRC_DIR/Cargo.toml" | head -n 1
}

app_version() {
    sed -n 's/^version = "\([^"]*\)"$/\1/p' "$SRC_DIR/Cargo.toml" | head -n 1
}

print_deps() {
    local command required optional
    case "$(distro_family)" in
        arch)
            command="sudo pacman -S --needed"
            required="${ARCH_BUILD[*]} ${ARCH_RUN[*]}"
            optional="${ARCH_OPTIONAL[*]}"
            ;;
        suse)
            command="sudo zypper install"
            required="${SUSE_BUILD[*]} ${SUSE_RUN[*]}"
            optional="${SUSE_OPTIONAL[*]}"
            ;;
        *)
            heading "Required"
            note "The packages for this distribution are not known. Install Rust"
            note "$(rust_min_version)+, a C++ compiler, clang with libclang, CMake, binutils, patch,"
            note "Python 3, curl, unzip and pkg-config; Qt $QT_MIN_VERSION+ with QtWebEngine and"
            note "QtWebChannel; Kirigami and qqc2-desktop-style; GStreamer with its base,"
            note "good and bad plugins; and the development files of:"
            note "${PKG_MODULES[*]}"
            return
            ;;
    esac
    heading "Required"
    printf '    %s%s %s%s\n' "$GREEN" "$command" "$required" "$RESET"
    heading "Optional: passwords in KDE Wallet, notifications, sharing, more video formats"
    printf '    %s%s %s%s\n' "$GREEN" "$command" "$optional" "$RESET"
    echo
    note "Needs Rust $(rust_min_version) or later and Qt $QT_MIN_VERSION or later."
}

install_packages() {
    local root=()
    [[ "$(id -u)" -eq 0 ]] || root=(sudo)
    case "$(distro_family)" in
        arch) "${root[@]}" pacman -S --needed "${ARCH_BUILD[@]}" "${ARCH_RUN[@]}" ;;
        suse) "${root[@]}" zypper install "${SUSE_BUILD[@]}" "${SUSE_RUN[@]}" ;;
        *) die "--install-deps does not know this distribution's packages (see --deps)" ;;
    esac || die "the packages could not be installed"
}

at_least() { [[ "$(printf '%s\n%s\n' "$1" "$2" | sort -V | head -n 1)" == "$1" ]]; }

# Builds with the system's Qt and compilers: another package manager's, such as
# Homebrew's, may come first in PATH and does not fit the system's libraries.
# The Rust toolchain stays the one PATH finds.
select_toolchain() {
    CARGO="${CARGO:-$(command -v cargo || true)}"
    RUSTC="${RUSTC:-$(command -v rustc || true)}"
    export CARGO RUSTC
    if [[ -z "${QMAKE:-}" ]]; then
        if [[ -x /usr/bin/qmake6 ]]; then
            QMAKE=/usr/bin/qmake6
            export PATH="/usr/bin:$PATH"
        else
            QMAKE="$(command -v qmake6 || command -v qmake-qt6 || true)"
        fi
    fi
    export QMAKE
    # The system's AWS-LC can be found and OpenSSL's library linked in its place.
    export AWS_LC_SYS_USE_SYSTEM="${AWS_LC_SYS_USE_SYSTEM:-0}"
}

check_dependencies() {
    local missing=() tool module version qml
    select_toolchain
    [[ -n "$CARGO" ]] || missing+=(cargo)
    [[ -n "$RUSTC" ]] || missing+=(rustc)
    [[ -n "$QMAKE" ]] || missing+=("qmake6 (Qt 6)")
    for tool in c++ clang cmake objcopy patch python3 curl tar unzip sha256sum pkg-config; do
        command -v "$tool" >/dev/null || missing+=("$tool")
    done
    if command -v pkg-config >/dev/null; then
        for module in "${PKG_MODULES[@]}"; do
            pkg-config --exists "$module" 2>/dev/null || missing+=("$module (development files)")
        done
    fi
    if [[ -n "$QMAKE" ]]; then
        qml="$("$QMAKE" -query QT_INSTALL_QML)"
        for module in QtWebEngine QtWebChannel org/kde/kirigami org/kde/desktop; do
            [[ -d "$qml/$module" ]] || missing+=("${module//\//.} (QML module)")
        done
    fi
    if ((${#missing[@]})); then
        printf '%serror:%s missing build dependencies:\n' "$RED$BOLD" "$RESET" >&2
        printf '    %s\n' "${missing[@]}" >&2
        print_deps >&2
        exit 1
    fi
    version="$("$RUSTC" --version | sed -n 's/^rustc \([0-9.]*\).*/\1/p')"
    at_least "$(rust_min_version)" "$version" || die "Rust $version is too old; $APP_NAME needs $(rust_min_version) or later"
    note "Rust $version ($CARGO)"
    version="$("$QMAKE" -query QT_VERSION)"
    at_least "$QT_MIN_VERSION" "$version" || die "Qt $version is too old; $APP_NAME needs $QT_MIN_VERSION or later"
    note "Qt $version ($QMAKE)"
}

# ---------------------------------------------------------------------------
# Build
# ---------------------------------------------------------------------------

# What third_party/ is made from: it has to be made again when this changes.
prepared_from() {
    (cd "$SRC_DIR" && find crates/kweb/servo-patches crates/kweb/pdfjs crates/kweb-dictation/parakeet \
        -type f ! -name '*.md' -print0 | sort -z | xargs -0 sha256sum | sha256sum | cut -d ' ' -f 1)
}

prepare_sources() {
    local third="$SRC_DIR/third_party" stamp="$SRC_DIR/third_party/.install-stamp" log="$LOG_DIR/prepare.log" now
    now="$(prepared_from)"
    if ((!prepare)) && [[ -d "$third/servo" && -d "$third/pdfjs" && -d "$third/parakeet" ]]; then
        if [[ ! -f "$stamp" ]]; then
            note "Using third_party/ as it is; --prepare makes it anew."
            return
        fi
        [[ "$(cat -- "$stamp")" != "$now" ]] || return 0
        [[ -z "$(find "$third" -type f -newer "$stamp" -print -quit)" ]] ||
            die "the patches changed, and so did files in third_party/. Keep those with crates/kweb/servo-patches/update-patches.sh, or drop them with --prepare."
    fi
    say "Preparing the Servo engine, pdf.js and parakeet.cpp"
    if ! "$SRC_DIR/crates/kweb/servo-patches/prepare.sh" >"$log" 2>&1; then
        tail -n 15 -- "$log" >&2
        die "preparing failed; full log: $log"
    fi
    printf '%s\n' "$now" >"$stamp"
}

clean_build() {
    [[ -e "$BUILD_DIR" ]] || return 0
    [[ -f "$BUILD_DIR/CACHEDIR.TAG" || -z "$(ls -A -- "$BUILD_DIR")" ]] ||
        die "refusing to delete $BUILD_DIR: it is not a Cargo build folder"
    say "Removing the build output in $BUILD_DIR"
    rm -rf -- "$BUILD_DIR"
}

default_jobs() {
    local cores available by_memory
    cores="$(nproc 2>/dev/null || echo 2)"
    available="$(awk '/^MemAvailable:/ { print $2 }' /proc/meminfo 2>/dev/null || true)"
    if [[ -n "$available" ]]; then
        by_memory=$((available / JOB_MEMORY_KIB))
        ((by_memory >= 1)) || by_memory=1
        ((by_memory >= cores)) || cores=$by_memory
    fi
    echo "$cores"
}

build() {
    local log="$LOG_DIR/build.log" args=(build -p opus-wb --locked --target-dir "$BUILD_DIR")
    [[ "$profile" == debug ]] || args+=(--release)
    [[ -n "$jobs" ]] || jobs="$(default_jobs)"
    if [[ -t 1 ]]; then
        export CARGO_TERM_PROGRESS_WHEN=always
        CARGO_TERM_PROGRESS_WIDTH="$(tput cols 2>/dev/null || echo 80)"
        export CARGO_TERM_PROGRESS_WIDTH
    fi
    say "Building ($profile, $jobs parallel jobs); the first build takes long"
    if ! (cd "$SRC_DIR" && "$CARGO" "${args[@]}" --jobs "$jobs") 2>&1 | tee "$log"; then
        if grep -qE 'signal: 9|out of memory|[Cc]annot allocate memory' "$log"; then
            warn "the build ran out of memory; try again with fewer jobs, such as --jobs $(((jobs + 1) / 2))"
        fi
        die "the build failed; full log: $log. Run the installer again to resume."
    fi
}

# ---------------------------------------------------------------------------
# Desktop integration
# ---------------------------------------------------------------------------

DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
DEFAULTS_FILE="${XDG_STATE_HOME:-$HOME/.local/state}/opus-wb/previous-defaults"

refresh_desktop() {
    local applications="$prefix/share/applications"
    if [[ -d "$applications" ]] && command -v update-desktop-database >/dev/null; then
        as_owner update-desktop-database -q "$applications" 2>/dev/null ||
            warn "could not refresh the application database in $applications"
    fi
    if command -v kbuildsycoca6 >/dev/null; then
        kbuildsycoca6 >/dev/null 2>&1 || true
    fi
}

set_default_browser() {
    local mime previous record=()
    if ! command -v xdg-mime >/dev/null; then
        warn "xdg-mime not found; choose $APP_NAME in System Settings > Default Applications"
        return
    fi
    for mime in "${MIME_TYPES[@]}"; do
        previous="$(xdg-mime query default "$mime" 2>/dev/null || true)"
        [[ "$previous" == "$DESKTOP_ID" ]] || record+=("$mime $previous")
    done
    # An earlier record is of the browser before this one: it is kept.
    if [[ ! -f "$DEFAULTS_FILE" ]] && ((${#record[@]})); then
        mkdir -p -- "$(dirname -- "$DEFAULTS_FILE")"
        printf '%s\n' "${record[@]}" >"$DEFAULTS_FILE"
    fi
    if command -v xdg-settings >/dev/null; then
        xdg-settings set default-web-browser "$DESKTOP_ID" 2>/dev/null ||
            warn "xdg-settings could not set the default browser; check System Settings > Default Applications"
    fi
    for mime in "${MIME_TYPES[@]}"; do xdg-mime default "$DESKTOP_ID" "$mime"; done
    note "$APP_NAME is the default web browser"
}

# Gives back the browser from before --default, where the choice is still ours.
restore_default_browser() {
    local mime previous browser=""
    [[ -f "$DEFAULTS_FILE" ]] || return 0
    if command -v xdg-mime >/dev/null; then
        while read -r mime previous; do
            [[ -n "$previous" && "$(xdg-mime query default "$mime" 2>/dev/null)" == "$DESKTOP_ID" ]] || continue
            xdg-mime default "$previous" "$mime"
            [[ "$mime" != x-scheme-handler/https ]] || browser="$previous"
        done <"$DEFAULTS_FILE"
        if [[ -n "$browser" ]]; then
            ! command -v xdg-settings >/dev/null || xdg-settings set default-web-browser "$browser" 2>/dev/null || true
            note "the default web browser is $browser again"
        fi
    fi
    rm -f -- "$DEFAULTS_FILE"
}

# Removes the per-user files the browser wrote for the desktop to start or ask
# it by, if they are of this install.
remove_user_integrations() {
    local file
    for file in "$DATA_HOME/dbus-1/services/$APP_ID".push*.service; do
        if [[ ! -f "$file" ]] || ! grep -Fq -- "'$prefix/bin/opus-wb'" "$file"; then
            continue
        fi
        rm -f -- "$file"
        note "removed $file"
    done
    # KRunner's file is the same for every install: another one still uses it.
    file="$DATA_HOME/krunner/dbusplugins/$APP_ID.desktop"
    if [[ -f "$file" ]] && ! other_install; then
        rm -f -- "$file"
        note "removed $file"
    fi
}

# Whether an opus-wb other than this install's is on PATH, such as a package's.
other_install() {
    local found
    found="$(type -P opus-wb || true)"
    [[ -n "$found" && "$(realpath -m -- "$found")" != "$prefix/bin/opus-wb" ]]
}

running_note() {
    if command -v pgrep >/dev/null && pgrep -u "$(id -u)" -x opus-wb >/dev/null 2>&1; then
        note "${YELLOW}$APP_NAME is running; restart it to use this version.${RESET}"
    fi
}

# ---------------------------------------------------------------------------
# Install and uninstall
# ---------------------------------------------------------------------------

# Refuses to replace files that no earlier run of this installer wrote.
check_untracked() {
    local file
    [[ ! -f "$MANIFEST" ]] || return 0
    while IFS= read -r file; do
        [[ ! -e "$file" && ! -L "$file" ]] ||
            die "refusing to overwrite $file: this installer did not write it. Remove it first, or use --prefix."
    done < <(installed_files)
}

# Puts a file in place through a new one: a running browser keeps its own.
put_file() {
    local mode="$1" from="$2" to="$3"
    as_owner mkdir -p -- "$(dirname -- "$to")"
    as_owner install -m "$mode" -- "$from" "$to.new"
    as_owner mv -f -- "$to.new" "$to"
}

install_files() {
    local stage exec_path="$prefix/bin/opus-wb"
    check_untracked
    stage="$(mktemp -d)"
    # shellcheck disable=SC2064
    trap "rm -rf -- '$stage'" EXIT
    [[ "$exec_path" != *[^A-Za-z0-9/._+-]* ]] || exec_path="\"$exec_path\""
    # The full path: the desktop's PATH may not have the prefix.
    while IFS= read -r line; do
        [[ "$line" != Exec=opus-wb* ]] || line="Exec=$exec_path${line#Exec=opus-wb}"
        printf '%s\n' "$line"
    done <"$SRC_DIR/data/$DESKTOP_ID" >"$stage/$DESKTOP_ID"
    installed_files >"$stage/manifest"

    say "Installing to $prefix"
    # The list first: what an interrupted install leaves can then be removed.
    put_file 644 "$stage/manifest" "$MANIFEST"
    put_file 755 "$BUILD_DIR/$profile/opus-wb" "$prefix/bin/opus-wb"
    put_file 644 "$stage/$DESKTOP_ID" "$prefix/share/applications/$DESKTOP_ID"
    put_file 644 "$SRC_DIR/data/$APP_ID.svg" "$prefix/share/icons/hicolor/scalable/apps/$APP_ID.svg"
    put_file 644 "$SRC_DIR/data/$APP_ID.metainfo.xml" "$prefix/share/metainfo/$APP_ID.metainfo.xml"
    "$prefix/bin/opus-wb" --version >/dev/null || die "the installed browser does not start: $prefix/bin/opus-wb"
}

uninstall() {
    local file other removed=0
    if [[ ! -f "$MANIFEST" ]]; then
        for other in "$HOME/.local" /usr/local; do
            [[ "$other" == "$prefix" || ! -f "$other/lib/opus-wb/install-manifest.txt" ]] ||
                note "There is an install under $other: ./install.sh --uninstall --prefix $other"
        done
        die "nothing to uninstall under $prefix"
    fi
    say "Restoring the desktop"
    restore_default_browser
    say "Removing $APP_NAME from $prefix"
    while IFS= read -r file; do
        grep -Fxq -- "$file" < <(installed_files) || die "refusing to remove a file this installer does not write: $file"
    done <"$MANIFEST"
    while IFS= read -r file; do
        [[ -e "$file" || -L "$file" ]] || continue
        as_owner rm -f -- "$file"
        removed=$((removed + 1))
    done < <(installed_files)
    as_owner rmdir -- "$(dirname -- "$MANIFEST")" 2>/dev/null || true
    remove_user_integrations
    refresh_desktop
    running_note
    note "$removed files removed"
    printf '\n%s%s is uninstalled.%s Your profiles in %s are kept.\n' "$GREEN$BOLD" "$APP_NAME" "$RESET" "$DATA_HOME/opus-wb"
}

install_opus_wb() {
    ((!install_deps)) || install_packages
    say "Checking the build dependencies"
    check_dependencies
    [[ "$mode" != check ]] || return 0
    [[ "$mode" != install ]] || check_untracked
    ((!clean)) || clean_build
    mkdir -p -- "$LOG_DIR"
    prepare_sources
    build
    if [[ "$mode" == build-only ]]; then
        note "Built $BUILD_DIR/$profile/opus-wb"
        return 0
    fi
    install_files
    refresh_desktop
    ((!make_default)) || set_default_browser

    printf '\n%s%s %s is installed under %s%s\n' "$GREEN$BOLD" "$APP_NAME" "$(app_version)" "$prefix" "$RESET"
    note "Start it from the application menu, or with $prefix/bin/opus-wb"
    case ":$PATH:" in
        *":$prefix/bin:"*) ;;
        *) note "$prefix/bin is not on PATH; the menu entry works regardless." ;;
    esac
    running_note
    ((make_default)) || note "Run './install.sh --default' to make it the default web browser."
}

case "$mode" in
    deps) print_deps ;;
    uninstall) uninstall ;;
    *) install_opus_wb ;;
esac
