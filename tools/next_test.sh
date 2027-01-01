#!/usr/bin/env bash
# Tries tools/next.sh with a RELEASE.md of its own.
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkdir "$dir/tools"
cp "$here/next.sh" "$dir/tools/"
is() {
    local want=$1 got
    shift
    got=$("$dir/tools/next.sh" "$@")
    [ "$got" = "$want" ] || { echo "next.sh $* said \"$got\" and not \"$want\"." >&2; exit 1; }
}
written() { printf '%s\n\n- Something\n' "$1" > "$dir/RELEASE.md"; }

is "" v0.2.0
is 0.1.100 v0.1.99 patch
is 0.10.0 v0.9.3 minor
is 1.0.0 v0.2.5 major
written "# v0.2.0"
is 0.2.0 v0.1.41
is "" v0.2.0
is "" v0.10.0
is 0.1.42 v0.1.41 patch
written "v0.3.0"
for wrong in "v0.2.0" "nightly patch" "v0.2.0 huge"; do
    read -ra words <<<"$wrong"
    if "$dir/tools/next.sh" "${words[@]}" 2>/dev/null; then echo "next.sh took $wrong." >&2; exit 1; fi
done
