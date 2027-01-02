#!/usr/bin/env bash
# Puts pull requests into main, as CLAUDE.md says under "Merging":
#
#   tools/land.sh FILE          the branch you are on. FILE has the message of the commit
#   tools/land.sh 102 103 104   these together, so that the checks run once for all of them and not once for each
#
# With FILE it makes one commit by Claude of all that the branch has, on top of main, and pushes that to the branch. Without a pull
# request it stops there: open one and run it again. Then it waits until the checks are green and pushes the same commit to main.
#
# With numbers it merges each of them on top of main, in that order, and pushes that to the branch you are on, which is that of one of
# them or has nothing of its own. What doesn't go together with those before it is left out and told of. No other branch is touched:
# GitHub marks them all as merged, since main then has their commits.
set -euo pipefail
REPO=repos/danielv14/codeblood
stop() { printf 'NOT LANDED: %s\n' "$*" >&2; exit 1; }
case "${1:-}" in
    ""|*[!0-9]*) [ -s "${1:-}" ] || stop "say which file has the message, or which pull requests to land together."; message=$(cat "$1"); file=$(realpath "$1") ;;
    *) case "$*" in *[!0-9\ ]*) stop "only numbers of pull requests can stand together." ;; esac; message= ;;
esac
cd "$(git rev-parse --show-toplevel)"
branch=$(git branch --show-current)
[ -n "$branch" ] && [ "$branch" != main ] || stop "stand on the branch of the pull request."
[ -z "$(git status --porcelain)" ] || stop "something isn't committed."
git fetch -q origin main
main=$(git rev-parse origin/main)
export GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com

# That nothing is left from a merge, in the folder $1.
whole() {
    if git -C "$1" ls-files | grep -E '\.(orig|rej)$'; then stop "these are left from a merge."; fi
    if git -C "$1" diff --check "$main" HEAD -- . ':!.claude/skills/blood' | grep 'conflict marker'; then stop "a conflict isn't settled."; fi
}

# One commit of this branch, on top of main.
alone() {
    git merge-base --is-ancestor "$main" HEAD || stop "main has moved. Run: git merge origin/main && tools/check.sh"
    ! git diff --quiet "$main" HEAD || stop "there is nothing that main doesn't have."
    whole .
    # The same commit when it is run again, so that its checks still count.
    if [ "$(git rev-parse HEAD^)" != "$main" ] || [ "$(git log -1 --format='%ae %ce')" != "$GIT_AUTHOR_EMAIL $GIT_COMMITTER_EMAIL" ] || [ "$(git log -1 --format=%B)" != "$message" ]; then
        git reset -q --soft "$(git commit-tree 'HEAD^{tree}' -p "$main" -F "$file")"
    fi
    sha=$(git rev-parse HEAD)
}

# Merges of the pull requests, in a folder beside this one. The same again give the same commits, so that their checks still count.
left=()
together() {
    local number state from ref head title when own='' taken=0
    work=$(mktemp -d)
    trap 'git worktree remove --force "$work/main" 2>/dev/null || true; rm -rf "$work"' EXIT
    git worktree add -q --detach "$work/main" "$main"
    for number in "$@"; do
        IFS=$'\t' read -r state from ref head title < <(gh api "$REPO/pulls/$number" --jq '[.state + (if .draft then " draft" else "" end), .head.repo.full_name // "nowhere", .head.ref, .head.sha, .title] | @tsv') || stop "#$number can't be read."
        git fetch -q origin "refs/pull/$number/head"
        # What is on GitHub may be an earlier round of this, with the others in it.
        if [ "$ref" = "$branch" ]; then head=$(git rev-parse HEAD); own=$number; fi
        if git merge-base --is-ancestor "$head" "$main"; then echo "#$number is in main already."; continue; fi
        [ "$state" = open ] || stop "#$number is not open, but $state."
        [ "$from" = "${REPO#repos/}" ] || stop "#$number comes from $from. Only what was made here is landed by this."
        # A commit by somebody else has an address in it, and this repository is public.
        [ -z "$(git log --format='%ae%n%ce' "$main..$head" | grep -vx "$GIT_AUTHOR_EMAIL")" ] || stop "#$number has commits that aren't by Claude. Run tools/land.sh FILE on its own branch."
        when=$(git log -1 --format=%cI "$head")
        if ! GIT_AUTHOR_DATE=$when GIT_COMMITTER_DATE=$when git -C "$work/main" merge -q --no-ff -m "merge #$number: $title" "$head" >"$work/how" 2>&1; then
            git -C "$work/main" merge --abort 2>/dev/null || true
            left+=("#$number: $(sed -n 's/^CONFLICT.* in //p' "$work/how" | paste -sd ' ')")
            [ "$number" != "$own" ] || stop "#$number is the one of this branch, and doesn't go together with main or those before it: ${left[*]}"
            continue
        fi
        taken=$((taken + 1))
    done
    [ "$taken" -gt 0 ] || stop "none of them can be landed. ${left[*]-}"
    [ -n "$own" ] || git merge-base --is-ancestor HEAD "$main" || stop "$branch has something of its own. Name its pull request too, or stand on another branch."
    whole "$work/main"
    ! git -C "$work/main" diff --quiet "$main" HEAD || stop "there is nothing that main doesn't have."
    # Two may use the same name in files that Git merges without a word. That is known here in half a minute, and on GitHub in four.
    if command -v blood >/dev/null; then (cd "$work/main/app" && blood check) >"$work/how" 2>&1 || { tail -n 30 "$work/how" >&2; stop "they don't compile together."; }; fi
    sha=$(git -C "$work/main" rev-parse HEAD)
}

if [ -n "$message" ]; then alone; else together "$@"; fi
round=refs/landing/$branch
there=$(git ls-remote origin "refs/heads/$branch" | cut -f1)
if [ "$there" != "$sha" ]; then
    # Somebody else may have put something there. What we have had ourselves is in the reflog.
    if [ -n "$there" ] && [ "$there" != "$(git rev-parse -q --verify "$round" || true)" ] && ! git merge-base --is-ancestor "$there" "$main" 2>/dev/null && ! git reflog --format=%H "$branch" | grep "$there" >/dev/null; then stop "$branch on GitHub has $there, which didn't come from here."; fi
    git push -q --force-with-lease="refs/heads/$branch:$there" origin "$sha:refs/heads/$branch"
    git update-ref "$round" "$sha"
fi
pull=$(gh api "$REPO/pulls?state=open&head=danielv14:$branch" --jq '.[0].number // empty')
[ -n "$pull" ] || { echo "PUSHED $sha. Open a pull request for $branch, and run this again."; exit; }

for _ in $(seq 60); do
    how=$(gh api "$REPO/commits/$sha/check-runs" --jq 'if .total_count == 0 then "none" elif any(.check_runs[]; .status != "completed") then "running" elif all(.check_runs[]; .conclusion == "success" or .conclusion == "skipped") then "green" else "red" end' || echo unknown)
    case $how in green) break ;; red) stop "the checks are red: https://github.com/danielv14/codeblood/pull/$pull/checks" ;; esac
    sleep 10
done
[ "$how" = green ] || stop "the checks are still $how after ten minutes. Look at the pull request, and run this again."

# GitHub refuses a release when main gets other workflows while it is being built.
if ! git diff --quiet "$main" "$sha" -- .github/workflows; then
    going=$(gh api "$REPO/actions/workflows/release.yml/runs?per_page=30" --jq '[.workflow_runs[] | select(.status != "completed")] | length')
    [ "$going" = 0 ] || stop "a release is being built, and this changes the workflows. Wait for it, and run this again."
fi
# Refused if main has moved meanwhile, since nothing is forced.
git push -q origin "$sha:refs/heads/main" || stop "main has moved. $([ -n "$message" ] && echo "Run: git merge origin/main && tools/check.sh" || echo "Run this again.")"
if [ -n "$message" ]; then echo "LANDED #$pull as $sha"; else echo "LANDED together as $sha"; fi
for one in ${left[@]+"${left[@]}"}; do echo "LEFT OUT $one"; done
