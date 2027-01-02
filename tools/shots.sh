#!/usr/bin/env bash
# Pictures of the app as it is in this folder, without a window and over a made-up project:
#
#   tools/shots.sh side=changes wait shot=/tmp/a.png
#   SIZE=900x620 tools/shots.sh theme=latte side=hub wait shot=/tmp/b.png
#
# The steps are in app/shots.blood. `wait` lets the work before it be done, so put one before each `shot`. REPO=DIR shows another
# project. On Linux, run tools/linux.sh first.
#
# A step sends its message straight to the window. It doesn't show that a pointer would have reached the button: that takes a test
# with `r.turn`.
set -euo pipefail
[ $# -gt 0 ] || { sed -n '2,/^set/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 1; }
here=$(cd "$(dirname "$0")/.." && pwd -P)
size=${SIZE:-1280x800}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
if [ -z "${REPO:-}" ]; then
    "$here/tools/demo/repo.sh" "$work/demo"
    REPO=$work/demo/split-totals
    PATH="$here/tools/demo:$PATH"
fi
# A file that isn't there is no error in the app, only a picture of something else.
for step in "$@"; do
    case "$step" in goto=*|history=*) file=${step#*=}; [ -e "$REPO/$file" ] || { echo "$step: there is no $file in the project, which has:" >&2; git -C "$REPO" ls-files >&2; exit 1; } ;; esac
done
# In `app`, where the fonts are beside it. --dev takes half the time.
(cd "$here/app" && blood build --dev -o codeblood codeblood.main) >"$work/build.log" 2>&1 || { cat "$work/build.log" >&2; exit 1; }
CODEBLOOD_HOME="$work/home" timeout 120 "$here/app/codeblood" --shots "${size%x*}" "${size#*x}" "open=$REPO" wait wait "$@"
