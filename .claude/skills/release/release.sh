#!/usr/bin/env bash
# All of a release that needs no judgement. SKILL.md says when to run what.
#
#   release.sh look                          what was merged since the last release
#   release.sh publish patch|minor FILE      releases main, with the points in FILE as the news
#   release.sh check FILE                    only says whether the points can be used
#
# It asks GitHub through `gh api`, since `gh pr` and `gh release` are closed to sessions in the cloud.
set -euo pipefail

REPO=repos/danielv14/codeblood
WIDEST=50

say() { printf '%s\n' "$*"; }
stop() { printf '%s\n' "$*" >&2; exit 1; }
cd "$(git -C "$(dirname "$0")" rev-parse --show-toplevel)"
work=$(mktemp -d)
clean() {
    git worktree remove --force "$work/main" 2>/dev/null || true
    rm -rf "$work"
}
trap clean EXIT

# Main as GitHub has it, beside whatever is checked out here.
fetch() {
    git fetch -q origin main --tags
    git worktree add -q --detach "$work/main" origin/main
    last=$(gh api "$REPO/releases/latest" --jq .tag_name)
}

look() {
    fetch
    local files commit pulls seen=" "
    files=$("$work/main/tools/changed.sh" "$last")
    if [ -z "$files" ]; then
        say "NOTHING TO RELEASE: the app is as it was in $last."
        return
    fi
    say "Last release: $last. Next patch: v$("$work/main/tools/next.sh" "$last" patch). Next minor: v$("$work/main/tools/next.sh" "$last" minor)."
    for commit in $(git rev-list --first-parent "$last..origin/main"); do
        pulls=$(gh api "$REPO/commits/$commit/pulls" --jq '.[] | select(.merged_at) | .number')
        if [ -z "$pulls" ]; then git log -1 --format='%n=== %h, without a pull request: %s' "$commit"; fi
        for pull in $pulls; do
            case "$seen" in *" $pull "*) continue ;; esac
            seen="$seen$pull "
            gh api "$REPO/pulls/$pull" --jq '"\n=== #\(.number) \(.title)\n\((.body // "") | gsub("(?s)<!--.*?-->|_Requested by[^\n]*|🤖 Generated.*"; "") | gsub("\r"; "") | .[0:2500])"'
        done
    done
    say ""
    say "=== Files of the app that changed (git diff $last origin/main -- FILE)"
    say "$files"
}

check() {
    [ -s "${1:-}" ] || stop "Say which file has the points."
    local line count=0
    while IFS= read -r line || [ -n "$line" ]; do
        [ -n "$line" ] || continue
        [[ "$line" == "- "?* ]] || stop "Every line is a point that begins with \"- \", and this isn't: $line"
        line=${line#- }
        [ "$(printf %s "$line" | LC_ALL=C.UTF-8 wc -m)" -le "$WIDEST" ] || stop "At most $WIDEST characters fit in the box of the app: $line"
        count=$((count + 1))
    done < "$1"
    [ "$count" -gt 0 ] || stop "There is no point in $1."
}

# The app on main as the tests on Linux last saw it. They don't run for the news or the site.
tested() {
    local sha how
    read -r sha how < <(gh api "$REPO/actions/workflows/test.yml/runs?branch=main&event=push&per_page=1" --jq '.workflow_runs[0] | "\(.head_sha) \(.conclusion)"')
    [ "$how" = success ] || stop "NOT RELEASED: the tests on main are not green, but ${how/null/still running}."
    git -C "$work/main" diff --quiet "$sha" HEAD -- . ':!RELEASE.md' ':!site' || stop "NOT RELEASED: the tests have not run on the latest main yet."
}

publish() {
    local kind=${1:-} file=${2:-} version tag sha run i
    check "$file"
    fetch
    [ -n "$("$work/main/tools/changed.sh" "$last")" ] || stop "NOTHING TO RELEASE: the app is as it was in $last."
    tested
    version=$("$work/main/tools/next.sh" "$last" "${kind:?"Say patch or minor."}")
    tag="v$version"
    { printf '# %s\n\n' "$tag"; grep . "$file"; } > "$work/main/RELEASE.md"
    # It stands there already when that release failed. Only a change starts another.
    if git -C "$work/main" diff --quiet; then echo >> "$work/main/RELEASE.md"; fi
    git -C "$work/main" add RELEASE.md
    # Pushed and not merged: a merge on GitHub would write the private address of the account.
    git -C "$work/main" -c user.name=Claude -c user.email=noreply@anthropic.com commit -qm "release $tag"
    git -C "$work/main" push -q origin HEAD:refs/heads/main || stop "main could not be pushed. If somebody else just did, publish again."
    sha=$(git -C "$work/main" rev-parse HEAD)
    say "GitHub builds $tag, which takes about three minutes, and longer when it has no Mac free."
    for i in $(seq 27); do
        sleep 20
        if [ "$(gh api "$REPO/releases/latest" --jq .tag_name 2>/dev/null)" = "$tag" ]; then
            say "RELEASED: https://github.com/danielv14/codeblood/releases/tag/$tag"
            return
        fi
        run=$(gh api "$REPO/actions/workflows/release.yml/runs?head_sha=$sha" --jq '.workflow_runs[0] | "\(.conclusion) \(.html_url)"' 2>/dev/null || true)
        case "$run" in "null "*|"success "*|"") ;; *) stop "NOT RELEASED: $run" ;; esac
    done
    [ -n "$run" ] || stop "NOT RELEASED: the workflow has not started after nine minutes."
    say "STILL WAITING after nine minutes, most likely for a Mac. Look again later, and don't publish again: ${run#null }"
}

case "${1:-}" in
    look) look ;;
    check) check "${2:-}" ;;
    publish) shift; publish "$@" ;;
    *) stop "release.sh look, check FILE, or publish patch|minor FILE" ;;
esac
