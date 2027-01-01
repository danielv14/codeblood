#!/usr/bin/env bash
# Puts the branch you are on into main, as CLAUDE.md says under "Merging":
#
#   tools/land.sh FILE    FILE has the message of the commit
#
# It makes one commit by Claude of all that the branch has, on top of main, and pushes that to the branch. Without a pull request it
# stops there: open one and run it again. Then it waits until the checks are green and pushes the same commit to main.
set -euo pipefail
REPO=repos/danielv14/codeblood
stop() { printf 'NOT LANDED: %s\n' "$*" >&2; exit 1; }
[ -s "${1:-}" ] || stop "say which file has the message."
message=$(cat "$1")
cd "$(git rev-parse --show-toplevel)"
branch=$(git branch --show-current)
[ -n "$branch" ] && [ "$branch" != main ] || stop "stand on the branch of the pull request."
[ -z "$(git status --porcelain)" ] || stop "something isn't committed."
git fetch -q origin main
main=$(git rev-parse origin/main)
git merge-base --is-ancestor "$main" HEAD || stop "main has moved. Run: git merge origin/main && tools/check.sh"
! git diff --quiet "$main" HEAD || stop "there is nothing that main doesn't have."
if git ls-files | grep -E '\.(orig|rej)$'; then stop "these are left from a merge."; fi
git diff --check "$main" HEAD -- . ':!.claude/skills/blood' | grep 'conflict marker' && stop "a conflict isn't settled."

export GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com
# The same commit when it is run again, so that its checks still count.
if [ "$(git rev-parse HEAD^)" != "$main" ] || [ "$(git log -1 --format='%ae %ce')" != "$GIT_AUTHOR_EMAIL $GIT_COMMITTER_EMAIL" ] || [ "$(git log -1 --format=%B)" != "$message" ]; then
    git reset -q --soft "$(git commit-tree 'HEAD^{tree}' -p "$main" -F "$1")"
fi
sha=$(git rev-parse HEAD)
there=$(git ls-remote origin "refs/heads/$branch" | cut -f1)
if [ "$there" != "$sha" ]; then
    # Somebody else may have put something there. What we have had ourselves is in the reflog.
    if [ -n "$there" ] && ! git merge-base --is-ancestor "$there" "$main" 2>/dev/null && ! git reflog --format=%H "$branch" | grep "$there" >/dev/null; then stop "$branch on GitHub has $there, which didn't come from here."; fi
    git push -q --force-with-lease="refs/heads/$branch:$there" origin "HEAD:refs/heads/$branch"
fi
pull=$(gh api "$REPO/pulls?state=open&head=danielv14:$branch" --jq '.[0].number // empty')
[ -n "$pull" ] || { echo "PUSHED $sha. Open a pull request for $branch, and run this again."; exit; }

# Nothing is checked when only the news change: test.yml has the rest, and site.yml the site.
tests=$(git diff --name-only "$main" HEAD -- . ':!RELEASE.md')
for _ in $(seq 60); do
    [ -n "$tests" ] || break
    how=$(gh api "$REPO/commits/$sha/check-runs" --jq 'if .total_count == 0 then "none" elif any(.check_runs[]; .status != "completed") then "running" elif all(.check_runs[]; .conclusion == "success" or .conclusion == "skipped") then "green" else "red" end' || echo unknown)
    case $how in green) break ;; red) stop "the checks are red: https://github.com/danielv14/codeblood/pull/$pull/checks" ;; esac
    sleep 10
done
[ -z "$tests" ] || [ "$how" = green ] || stop "the checks are still $how after ten minutes. Look at the pull request, and run this again."

# GitHub refuses a release when main gets other workflows while it is being built.
if ! git diff --quiet "$main" HEAD -- .github/workflows; then
    going=$(gh api "$REPO/actions/workflows/release.yml/runs?per_page=5" --jq '[.workflow_runs[] | select(.status != "completed")] | length')
    [ "$going" = 0 ] || stop "a release is being built, and this changes the workflows. Wait for it, and run this again."
fi
# Refused if main has moved meanwhile, since nothing is forced.
git push -q origin "$sha:refs/heads/main" || stop "main has moved. Run: git merge origin/main && tools/check.sh"
echo "LANDED #$pull as $sha"
