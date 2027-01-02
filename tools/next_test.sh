#!/usr/bin/env bash
# Tries tools/next.sh.
set -euo pipefail

next="$(cd "$(dirname "$0")" && pwd -P)/next.sh"
is() {
    local want=$1 got
    shift
    got=$("$next" "$@")
    [ "$got" = "$want" ] || { echo "next.sh $* said \"$got\" and not \"$want\"." >&2; exit 1; }
}

is 0.1.100 v0.1.99 patch
is 0.10.0 v0.9.3 minor
is 1.0.0 v0.2.5 major
is 0.2.0 v0.1.41 in "release v0.2.0"
is "" v0.2.0 in "release v0.2.0"
is "" v0.10.0 in "release v0.2.0"
is "" v0.1.41 in "release v0.2.0 again"
is "" v0.1.41 in "tell of v0.2.0 on the site"
is "" v0.1.41 in patch
for wrong in "v0.2.0" "nightly patch" "v0.2.0 huge"; do
    read -ra words <<<"$wrong"
    if "$next" "${words[@]}" 2>/dev/null; then echo "next.sh took $wrong." >&2; exit 1; fi
done
