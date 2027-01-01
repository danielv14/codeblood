#!/usr/bin/env bash
# What `blood lint` says of the app and didn't before: tools/lint.sh. What is known and let be is in tools/lint.txt, without the places,
# which move. `tools/lint.sh --keep` writes that file anew, for when something in it is gone or is right as it is.
set -euo pipefail
export LC_ALL=C
here=$(cd "$(dirname "$0")" && pwd -P)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
# It fails as soon as it says anything at all.
(cd "$here/../app" && blood lint) >"$work/all" 2>"$work/err" || true
cat "$work/err" >> "$work/all"
known() { { grep -E ' lint\[' || true; } | sed -E 's/^([^:]+):[0-9]+:[0-9]+: [a-z]+ (lint\[[a-z_]+\] \(.*\)): .*/\1 \2/' | sort; }
if grep -vE '^[^ ]+:[0-9]+:[0-9]+: [a-z]+ lint\[|^(note|ok)|^$' "$work/all"; then echo "blood lint itself failed." >&2; exit 1; fi
known < "$work/all" > "$work/now"
if [ "${1:-}" = --keep ]; then cp "$work/now" "$here/lint.txt"; exit; fi
comm -13 "$here/lint.txt" "$work/now" > "$work/new"
comm -23 "$here/lint.txt" "$work/now" > "$work/gone"
if [ -s "$work/new" ]; then
    echo "New from blood lint:"
    while read -r file what; do grep -F "${what}" "$work/all" | grep "^$file:"; done < "$work/new" | sort -u
    exit 1
fi
if [ -s "$work/gone" ]; then echo "Gone, so take it out with tools/lint.sh --keep:"; cat "$work/gone"; fi
