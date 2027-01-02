#!/usr/bin/env bash
# All that has to pass before a pull request, at the same time, in one to two minutes: tools/check.sh. GitHub runs this too.
# While you work, `blood test FOLDER` in app takes a few seconds.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
cd "$here/../app"
names=(check test lint size scripts)
run() {
    # Each has a store of its own. In one they share, a test run gives up when another of them writes there: "superseded K2 test run".
    export BLOOD_DB=${XDG_CACHE_HOME:-$HOME/.cache}/codeblood-check/$(pwd -P | cksum | cut -d ' ' -f 1)-$1
    mkdir -p "$BLOOD_DB"
    case $1 in
        check) blood check ;;
        # A test that waits for ever would else hold everything.
        test) timeout 400 blood test ;;
        lint) "$here/lint.sh" ;;
        size) "$here/size.sh" ;;
        scripts) "$here/next_test.sh" && "$here/land_test.sh" && "$here/bundle.sh" --parts ;;
    esac
}
pids=()
for name in "${names[@]}"; do run "$name" >"$work/$name" 2>&1 & pids+=($!); done
bad=0
for i in "${!names[@]}"; do
    name=${names[$i]}
    if wait "${pids[$i]}"; then echo "ok: $name"; else bad=1; echo "FAILED: $name"; fi
    # When one line is refused, so is each test that gets to it. What was wrong comes first then.
    grep -vE '^ok: check$|: same as above$| unprepared$' "$work/$name" | head -n 80 || true
done
exit $bad
