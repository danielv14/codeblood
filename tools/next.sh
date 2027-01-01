#!/usr/bin/env bash
# The version after the release v0.1.41.
#
#   tools/next.sh v0.1.41                      the one in the first line of RELEASE.md, or nothing when that isn't newer
#   tools/next.sh v0.1.41 patch|minor|major    the next of that kind
set -euo pipefail

stop() { printf '%s\n' "$*" >&2; exit 1; }
number='([0-9]+)\.([0-9]+)\.([0-9]+)'
[[ "${1:-}" =~ ^v$number$ ]] || stop "${1:-Nothing} is not a release such as v0.1.41."
last=${1#v} x=${BASH_REMATCH[1]} y=${BASH_REMATCH[2]} z=${BASH_REMATCH[3]}
case "${2:-}" in
    patch) echo "$x.$y.$((z + 1))" ;;
    minor) echo "$x.$((y + 1)).0" ;;
    major) echo "$((x + 1)).0.0" ;;
    "")
        first=$(head -n 1 "$(dirname "$0")/../RELEASE.md" 2>/dev/null || true)
        [ -n "$first" ] || exit 0
        [[ "$first" =~ ^#\ v$number$ ]] || stop "RELEASE.md begins with \"$first\" and not with a version such as \"# v0.2.0\"."
        next=${first#\# v}
        if [ "$next" != "$last" ] && [ "$(printf '%s\n' "$last" "$next" | sort -V | tail -n 1)" = "$next" ]; then echo "$next"; fi
        ;;
    *) stop "$2 is not patch, minor or major." ;;
esac
