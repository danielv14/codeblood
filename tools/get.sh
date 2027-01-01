#!/usr/bin/env bash
# Installs the latest release of Codeblood on GitHub, and `codeblood` in ~/.local/bin. The app carries this file, for
# `codeblood update`. The first time:
#
#   curl -fsSL https://raw.githubusercontent.com/danielv14/codeblood/main/tools/get.sh | bash
#
#   --to DIR     put the app in DIR instead of /Applications
#   --from APP   install this one instead of fetching one
#
# The last line it prints is shown in the app.
set -euo pipefail

SITE=https://github.com/danielv14/codeblood/releases
ID=io.github.danielv14.codeblood
NAME=Codeblood
# What it was called before, when it was `dw.app`.
OLD_ID=dev.dw.editor

say() { printf '%s\n' "$*"; }
stop() { printf '%s\n' "$*" >&2; exit 1; }
# A value of an app's Info.plist, or nothing.
info() { if [ -e "$1/Contents/Info.plist" ]; then plutil -extract "$2" raw "$1/Contents/Info.plist" 2>/dev/null || true; fi; }
fetch() { curl -fsSL --proto '=https' --connect-timeout 20 "$@" 2>"$work/wrong"; }

# All of it is read before any of it runs: it may come through a pipe, and it replaces the app that it lies in.
main() {
    local apps=/Applications from="" tag old new bin
    while [ $# -gt 0 ]; do
        case "$1" in
            --to) apps=${2:?"--to needs a folder"}; shift 2 ;;
            --from) from=${2:?"--from needs an app"}; shift 2 ;;
            *) stop "$1 means nothing here. There is --to DIR and --from APP." ;;
        esac
    done

    [ "$(uname -s)" = Darwin ] || stop "This installs a Mac app. On Linux, in app: blood build --release -o codeblood codeblood.main"
    [ "$(uname -m)" = arm64 ] || stop "$NAME needs a Mac with Apple Silicon."
    [ "$(printf '%s\n' 14.4 "$(sw_vers -productVersion)" | sort -V | head -n 1)" = 14.4 ] || stop "$NAME needs macOS 14.4 or later."
    mkdir -p "$apps"
    apps=$(cd "$apps" && pwd -P)
    if [ -e "$apps/$NAME.app" ]; then [ "$(info "$apps/$NAME.app" CFBundleIdentifier)" = "$ID" ] || stop "$apps/$NAME.app is another app. Move it, or use --to."; fi
    old=$(info "$apps/$NAME.app" CFBundleShortVersionString)

    work=$(mktemp -d)
    trap 'rm -rf "${work:?}"' EXIT
    if [ -z "$from" ]; then
        # GitHub sends the one who asks for the latest to its tag. Its API would answer only so often without a login.
        tag=$(fetch -I -o /dev/null -w '%{url_effective}' "$SITE/latest") || stop "GitHub gave no release of $NAME: $(tail -n 1 "$work/wrong")"
        [[ "$tag" == */tag/v* ]] || stop "There is no release of $NAME yet."
        tag=${tag##*/}
        if [ "v$old" = "$tag" ]; then
            command_in "$apps"
            say "$NAME $old is already in place."
            return
        fi
        say "Fetching $NAME ${tag#v}"
        fetch -o "$work/$NAME.zip" "$SITE/download/$tag/$NAME.zip" || stop "$NAME could not be fetched: $(tail -n 1 "$work/wrong")"
        fetch -o "$work/sum" "$SITE/download/$tag/$NAME.zip.sha256" || stop "$NAME could not be fetched: $(tail -n 1 "$work/wrong")"
        [ "$(shasum -a 256 "$work/$NAME.zip" | cut -d' ' -f1)" = "$(cut -d' ' -f1 "$work/sum")" ] || stop "The download of $NAME is damaged. Try again."
        ditto -x -k "$work/$NAME.zip" "$work/new" || stop "The download of $NAME can't be unpacked."
        from="$work/new/$NAME.app"
    fi
    [ "$(info "$from" CFBundleIdentifier)" = "$ID" ] || stop "$from is not $NAME."
    codesign --verify --strict "$from" || stop "$from was changed after it was built."
    new=$(info "$from" CFBundleShortVersionString)

    # The old one goes first when the new one is there in whole.
    if [ -e "$apps/$NAME.app" ]; then mv "$apps/$NAME.app" "$work/old.app" || stop "The old $NAME in $apps can't be moved away, so nothing was changed."; fi
    if ! ditto "$from" "$apps/$NAME.app"; then
        rm -rf "${apps:?}/${NAME:?}.app"
        [ ! -e "$work/old.app" ] || mv "$work/old.app" "$apps/$NAME.app"
        stop "The app could not be put in $apps. What was there before is still there."
    fi
    if is_renamed "$apps"; then take_over "$apps"; fi
    command_in "$apps"

    bin="$HOME/.local/bin"
    case ":${asked_path}:" in *":$bin:"*) ;; *) [ -n "$old" ] || say "Add $bin to your PATH to use \`codeblood\` in a terminal." ;; esac
    if pgrep -xq codeblood; then say "$NAME $new is in place. Choose Restart $NAME in ⌘P to use it."; else say "$NAME $new is in place."; fi
}

# Whether the app is in the folder $1 under the name that it had before.
is_renamed() { [ "$(info "$1/dw.app" CFBundleIdentifier)" = "$OLD_ID" ]; }

# The old app goes to the Trash, also while it runs, and its command `dw` opens this one. What it remembered is taken along by the new
# one when that starts.
take_over() {
    local bin="$HOME/.local/bin"
    mkdir -p "$HOME/.Trash"
    mv "$1/dw.app" "$HOME/.Trash/DW Editor $(date +%Y%m%d%H%M%S).app" || say "$1/dw.app could not be moved to the Trash. $NAME has taken its place, so you can throw it away."
    if grep -q "$OLD_ID" "$bin/dw" 2>/dev/null; then
        printf '#!/bin/sh\n# %s: what the command was called before.\nexec "%s/codeblood" "$@"\n' "$ID" "$bin" > "$work/dw"
        chmod +x "$work/dw"
        mv "$work/dw" "$bin/dw"
    fi
}

# The command `codeblood`, for the app in the folder $1.
command_in() {
    local bin="$HOME/.local/bin"
    mkdir -p "$bin"
    if [ -e "$bin/codeblood" ] && ! grep -q "$ID" "$bin/codeblood" 2>/dev/null; then
        say "$bin/codeblood is something else, so the command \`codeblood\` was not installed."
        return
    fi
    cat > "$work/command" <<COMMAND
#!/bin/sh
# $ID: opens the app, in the window that is there already if there is one.
if [ "\${1:-}" = update ]; then exec "$1/$NAME.app/Contents/Resources/get.sh" --to "$1"; fi
"$1/$NAME.app/Contents/MacOS/codeblood" --ask "\${@:-.}" && exec open "$1/$NAME.app"
COMMAND
    chmod +x "$work/command"
    mv "$work/command" "$bin/codeblood"
}

work=""
asked_path=$PATH
main "$@"
