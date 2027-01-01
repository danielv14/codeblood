#!/usr/bin/env bash
# All that has to pass before a pull request, at the same time, in about a minute and a half: tools/check.sh. GitHub runs this too.
# While you work, `blood test FOLDER` in app takes a few seconds.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$here/../app"
names=(check test lint scripts)
run() {
    case $1 in
        check) blood check ;;
        # A test that waits for ever would else hold everything.
        test) timeout 400 blood test ;;
        lint) "$here/lint.sh" ;;
        scripts) "$here/next_test.sh" && "$here/bundle.sh" --parts ;;
    esac
}
pids=()
for name in "${names[@]}"; do run "$name" >"$work/$name" 2>&1 & pids+=($!); done
bad=0
for i in "${!names[@]}"; do
    name=${names[$i]}
    if wait "${pids[$i]}"; then echo "ok: $name"; else bad=1; echo "FAILED: $name"; fi
    grep -v '^ok: check$' "$work/$name" | tail -n 80 || true
done
exit $bad
