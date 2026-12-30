#!/usr/bin/env bash
# Install or update Opus BR from an AppImage, for the current user, without root:
#   packaging/appimage/install-appimage.sh <opus-br.AppImage>
#
# Without an installed Opus BR, the AppImage goes to ~/.local/bin/opus-br, with a desktop
# file and an icon, which is what puts Opus BR in the application menu and among the
# choices for default browser.
#
# With one, each Opus BR AppImage found is replaced where it is, so whatever points at it
# keeps working. A file is only replaced after it's been shown to be an Opus BR AppImage:
# looking for them is in find_installed. Opus BR can keep running during an update, and
# gets the new version when it's next started.
#
# build-appimage.sh sources this file, and asks what to do before building.
#
# Environment:
#   OPUS_BR_INSTALL_PATH  where a first install goes (default: ~/.local/bin/opus-br)
#   XDG_DATA_HOME      where the desktop file and icon go (default: ~/.local/share)

OPUS_BR_SOURCE_ROOT=$(cd "$(dirname "${BASH_SOURCE[0]}")/../.." && pwd)
OPUS_BR_DATA_HOME=${XDG_DATA_HOME:-$HOME/.local/share}
OPUS_BR_APPS_DIR=$OPUS_BR_DATA_HOME/applications
OPUS_BR_ICON_THEME=$OPUS_BR_DATA_HOME/icons/hicolor
OPUS_BR_OWN_ENTRY=$OPUS_BR_APPS_DIR/io.github.mikepadiernos.opus-br.desktop
OPUS_BR_NEW_PATH=$(realpath -m "${OPUS_BR_INSTALL_PATH:-$HOME/.local/bin/opus-br}")

# What find_installed finds: the AppImages, as real paths, and the desktop files that
# start them, with what each one starts at the same index.
INSTALLED=()
ENTRIES=()
ENTRY_TARGETS=()

# An AppImage whose contents include Opus BR's desktop file. The runtime lists that
# without running Opus BR and without FUSE.
is_opus_br_appimage() { # absolute path
    [[ -f $1 && -x $1 ]] || return 1
    [[ $(od -An -tx1 -j8 -N3 "$1" 2>/dev/null) == ' 41 49 02' ]] || return 1
    local dir status=1
    dir=$(mktemp -d)
    (cd "$dir" && timeout 30 "$1" --appimage-extract '*.opus-br.desktop') </dev/null >/dev/null 2>&1 || true
    local desktop=$dir/squashfs-root/io.github.mikepadiernos.opus-br.desktop
    [[ -L $desktop || -e $desktop ]] && status=0
    rm -rf "$dir"
    return $status
}

# The program a desktop file starts.
desktop_program() { # desktop file
    local line
    line=$(grep -m1 '^Exec=' "$1") || return 1
    line=${line#Exec=}
    if [[ $line == \"* ]]; then
        line=${line#\"}
        printf '%s\n' "${line%%\"*}"
    else
        printf '%s\n' "${line%% *}"
    fi
}

add_installed() { # path
    local real known
    real=$(readlink -f "$1") || return 1
    for known in "${INSTALLED[@]}"; do
        [[ $known == "$real" ]] && { printf '%s\n' "$real"; return 0; }
    done
    is_opus_br_appimage "$real" || return 1
    INSTALLED+=("$real")
    printf '%s\n' "$real"
}

# Looks where people and tools like AppImageLauncher keep AppImages, and at what the
# desktop files of this user start. A copy somewhere else, as in Downloads or dist,
# isn't considered installed.
find_installed() {
    INSTALLED=() ENTRIES=() ENTRY_TARGETS=()
    local restore_nullglob dir file program real
    restore_nullglob=$(shopt -p nullglob || true)
    shopt -s nullglob
    local candidates=("$OPUS_BR_NEW_PATH")
    for dir in "$HOME/.local/bin" "$HOME/bin" "$HOME/Applications" "$HOME/AppImages" "$HOME/.appimages"; do
        candidates+=("$dir"/[Oo]pus-[Bb][Rr] "$dir"/[Oo]pus-[Bb][Rr].[Aa]pp[Ii]mage "$dir"/[Oo]pus-[Bb][Rr][-_]*)
    done
    local entries=("$OPUS_BR_APPS_DIR"/*.desktop)
    eval "$restore_nullglob"

    for file in "${candidates[@]}"; do
        [[ -e $file ]] || continue
        # A subshell can't add to the list, so this isn't $(add_installed ...).
        add_installed "$file" >/dev/null || true
    done
    for file in "${entries[@]}"; do
        grep -qi opus-br "$file" 2>/dev/null || continue
        program=$(desktop_program "$file") || continue
        [[ $program == /* && -e $program ]] || continue
        add_installed "$program" >/dev/null || continue
        real=$(readlink -f "$program")
        ENTRIES+=("$file")
        ENTRY_TARGETS+=("$real")
    done
}

# The version in an AppImage, from Opus BR itself. It takes FUSE, so it can be unknown.
appimage_version() { # path
    local out
    out=$(env -u APPIMAGE_EXTRACT_AND_RUN timeout 10 "$1" --version </dev/null 2>/dev/null) || true
    [[ $out == "Opus BR "* ]] && printf '%s\n' "${out#Opus BR }" || printf 'unknown version\n'
}

# Refuses what would fail at the end of a long build, or replace something else.
check_can_install() {
    local path
    if (( ${#INSTALLED[@]} == 0 )); then
        case $OPUS_BR_NEW_PATH in
            *[\"\`\$\\%]*)
                echo "opus-br: can't name $OPUS_BR_NEW_PATH in a desktop file; choose another OPUS_BR_INSTALL_PATH" >&2
                return 1 ;;
        esac
        if [[ -e $OPUS_BR_NEW_PATH || -L $OPUS_BR_NEW_PATH ]]; then
            echo "opus-br: $OPUS_BR_NEW_PATH exists and isn't an Opus BR AppImage, so it won't be replaced;" >&2
            echo "      move it, or choose another path with OPUS_BR_INSTALL_PATH" >&2
            return 1
        fi
        path=$(dirname "$OPUS_BR_NEW_PATH")
        mkdir -p "$path" || return 1
        [[ -w $path ]] || { echo "opus-br: can't write to $path" >&2; return 1; }
    fi
    for path in "${INSTALLED[@]}"; do
        [[ -w $(dirname "$path") ]] || { echo "opus-br: can't write to $(dirname "$path"), so $path can't be updated" >&2; return 1; }
    done
}

# Through a new file, so nothing is left half written, and a running Opus BR isn't in the way.
put_appimage() { # new, destination
    local part=$2.part.$$
    if ! cp "$1" "$part" || ! chmod 755 "$part" || ! mv -f "$part" "$2"; then
        rm -f "$part"
        echo "opus-br: couldn't write $2" >&2
        return 1
    fi
}

write_desktop_entry() { # program
    local exec=$1 part=$OPUS_BR_OWN_ENTRY.part.$$ line
    [[ $exec == *' '* ]] && exec="\"$exec\""
    mkdir -p "$OPUS_BR_APPS_DIR" "$OPUS_BR_ICON_THEME/scalable/apps"
    while IFS= read -r line; do
        case $line in
            Exec=opus-br*) printf 'Exec=%s%s\n' "$exec" "${line#Exec=opus-br}" ;;
            *) printf '%s\n' "$line" ;;
        esac
    done <"$OPUS_BR_SOURCE_ROOT/data/io.github.mikepadiernos.opus-br.desktop" >"$part"
    chmod 644 "$part"
    mv -f "$part" "$OPUS_BR_OWN_ENTRY"
    install -m644 "$OPUS_BR_SOURCE_ROOT/data/io.github.mikepadiernos.opus-br.svg" "$OPUS_BR_ICON_THEME/scalable/apps/"
}

# Tells the desktop about the new files. Each of these is only on some systems, and
# none of them is required: the desktop would find out by itself, only later.
refresh_desktop() {
    {
        command -v update-desktop-database && update-desktop-database -q "$OPUS_BR_APPS_DIR"
        [[ -f $OPUS_BR_ICON_THEME/icon-theme.cache ]] && gtk-update-icon-cache -q -t -f "$OPUS_BR_ICON_THEME"
        command -v kbuildsycoca6 && kbuildsycoca6
    } </dev/null >/dev/null 2>&1 || true
}

# Needs find_installed to have run.
install_opus_br() { # new AppImage
    local new=$1 path own_target='' i
    check_can_install || return 1

    if (( ${#INSTALLED[@]} == 0 )); then
        put_appimage "$new" "$OPUS_BR_NEW_PATH" || return 1
        INSTALLED=("$OPUS_BR_NEW_PATH")
        printf 'Installed %s\n' "$OPUS_BR_NEW_PATH"
    else
        for path in "${INSTALLED[@]}"; do
            put_appimage "$new" "$path" || return 1
            printf 'Replaced %s\n' "$path"
        done
    fi

    # A desktop file from another tool, like AppImageLauncher, still starts the right
    # file, and a second one of ours would only list Opus BR twice.
    for i in "${!ENTRIES[@]}"; do
        [[ ${ENTRIES[$i]} == "$OPUS_BR_OWN_ENTRY" ]] && own_target=${ENTRY_TARGETS[$i]}
    done
    if [[ -n $own_target || ${#ENTRIES[@]} == 0 ]]; then
        write_desktop_entry "${own_target:-${INSTALLED[0]}}"
        printf 'Wrote %s\n' "$OPUS_BR_OWN_ENTRY"
    else
        printf 'Left the existing desktop file alone: %s\n' "${ENTRIES[0]}"
    fi
    refresh_desktop
    printf 'Opus BR can now be chosen as the default browser in the system settings. A running Opus BR updates when restarted.\n'
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
    set -euo pipefail
    if [[ $# != 1 || ! -f $1 ]]; then
        echo "usage: $0 <opus-br.AppImage>" >&2
        exit 2
    fi
    new=$(readlink -f "$1")
    is_opus_br_appimage "$new" || { echo "opus-br: $1 isn't an Opus BR AppImage" >&2; exit 1; }
    find_installed
    install_opus_br "$new"
fi
