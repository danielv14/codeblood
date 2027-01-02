#!/usr/bin/env bash
# The version after the release v0.1.41.
#
#   tools/next.sh v0.1.41 patch|minor|major    the next of that kind
#   tools/next.sh v0.1.41 in "release v0.2.0"  the one that this first line of a commit releases, or nothing when it releases none that is newer
set -euo pipefail

stop() { printf '%s\n' "$*" >&2; exit 1; }
number='([0-9]+)\.([0-9]+)\.([0-9]+)'
[[ "${1:-}" =~ ^v$number$ ]] || stop "${1:-Nothing} is not a release such as v0.1.41."
last=${1#v} x=${BASH_REMATCH[1]} y=${BASH_REMATCH[2]} z=${BASH_REMATCH[3]}
case "${2:-}" in
    patch) echo "$x.$y.$((z + 1))" ;;
    minor) echo "$x.$((y + 1)).0" ;;
    major) echo "$((x + 1)).0.0" ;;
    in)
        [[ "${3:-}" =~ ^release\ v$number$ ]] || exit 0
        next=${3#release v}
        if [ "$next" != "$last" ] && [ "$(printf '%s\n' "$last" "$next" | sort -V | tail -n 1)" = "$next" ]; then echo "$next"; fi
        ;;
    *) stop "${2:-Nothing} is not patch, minor or major." ;;
esac
