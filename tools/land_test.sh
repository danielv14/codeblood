#!/usr/bin/env bash
# Tries tools/land.sh on a repository of its own, with a GitHub that is only a few files.
set -euo pipefail
land="$(cd "$(dirname "$0")" && pwd -P)/land.sh"
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
fail() { echo "land_test.sh: $*" >&2; cat "$work/said" >&2; exit 1; }
export GIT_AUTHOR_NAME=Claude GIT_AUTHOR_EMAIL=noreply@anthropic.com GIT_COMMITTER_NAME=Claude GIT_COMMITTER_EMAIL=noreply@anthropic.com
export GIT_CONFIG_GLOBAL=/dev/null GIT_CONFIG_SYSTEM=/dev/null

# Answers only what land.sh asks. Every check is green.
mkdir "$work/bin" "$work/pulls"
cat > "$work/bin/gh" <<'GH'
#!/usr/bin/env bash
case "$2" in
    # Somebody else gets to main first, once, while the checks run.
    *check-runs) if [ -e "$PULLS/../first" ]; then git push -q origin "$(cat "$PULLS/../first"):refs/heads/main"; rm "$PULLS/../first"; fi; echo green ;;
    *pulls\?*) ref=${2##*:}; for f in "$PULLS"/*; do IFS=$'\t' read -r state _ has _ < "$f"; if [ "$has $state" = "$ref open" ]; then basename "$f"; fi; done ;;
    *pulls/*) n=${2##*/}; printf '%s\t%s\t%s\n' "$(cut -f1-3 "$PULLS/$n")" "$(git ls-remote origin "refs/pull/$n/head" | cut -f1)" "$(cut -f4 "$PULLS/$n")" ;;
esac
GH
printf '#!/bin/sh\n! grep -rq BROKEN .\n' > "$work/bin/blood"
chmod +x "$work/bin/gh" "$work/bin/blood"
export PATH="$work/bin:$PATH" PULLS="$work/pulls"

git init -q --bare -b main "$work/there"
git init -q -b main "$work/here"
cd "$work/here"
git remote add origin "$work/there"
mkdir app; echo one > app/a; echo one > app/b; git add .; git commit -qm start; git push -q origin main
# A pull request: its number, its file, what the file says then, and how it stands.
pull() {
    git checkout -q -B "b$1" origin/main; echo "$3" > "app/$2"; git add .; git commit -qm "change $2"
    git push -qf origin "HEAD:refs/heads/b$1" "HEAD:refs/pull/$1/head"
    printf '%s\tdanielv14/codeblood\tb%s\tChange %s\n' "${4:-open}" "$1" "$2" > "$PULLS/$1"
}
lands() { "$land" "$@" >"$work/said" 2>&1 || fail "$* should land."; git fetch -q origin main; }
refuses() { local why=$1; shift; if "$land" "$@" >"$work/said" 2>&1; then fail "$* should not land."; fi; grep -q "$why" "$work/said" || fail "$* should say: $why"; }
on_main() { git merge-base --is-ancestor "$1" origin/main; }

pull 1 a two; pull 2 a three; pull 3 c new; pull 4 b draft "open draft"; pull 5 d BROKEN
one=$(git rev-parse b1) two=$(git rev-parse b2) three=$(git rev-parse b3)
git checkout -q b3
refuses "not open, but open draft" 3 4
refuses "don't compile together" 3 5
refuses "something of its own" 1
refuses "only numbers" 3 x
before=$(git rev-parse b3)
# The second doesn't go with the first. It is left out, and the others go in with the commits they have.
lands 1 2 3
grep -q "LEFT OUT #2: app/a" "$work/said" || fail "it should say that 2 was left out."
on_main "$one" && on_main "$three" && ! on_main "$two" || fail "1 and 3 should be on main, and 2 not."
[ "$(git show origin/main:app/a) $(git show origin/main:app/c)" = "two new" ] || fail "main should have what 1 and 3 changed."
[ "$(git rev-parse b3)" = "$before" ] || fail "the branch here should be left as it is."
[ "$(git rev-list --count --first-parent "$one^..origin/main")" = 2 ] || fail "main should have one merge for each."

# Alone, as before, and a main that has moved.
echo four > "$work/message"
refuses "main has moved" "$work/message"
git merge -q --ff-only origin/main
echo four > app/c; git commit -qam "a step"
printf 'open\tdanielv14/codeblood\tb3\tAgain\n' > "$PULLS/3"
lands "$work/message"
[ "$(git log -1 --format=%s origin/main)" = four ] || fail "main should have the one commit."

# Main moves while the checks run. The next round has the same pull requests on top of it, though the branch has the first round.
git checkout -q -B b8 origin/main
pull 8 f new; pull 9 g new; pull 10 h new
git checkout -q b9
git rev-parse b10 > "$work/first"
refuses "main has moved. Run this again" 8 9
lands 8 9
on_main "$(git rev-parse b8)" && on_main "$(git rev-parse b9)" && on_main "$(git rev-parse b10)" || fail "8, 9 and 10 should be on main."
[ "$(git rev-list --count --first-parent "$(git rev-parse b10)..origin/main")" = 2 ] || fail "the first round should not be in the second."

# Somebody else's commit, and somebody else's repository.
GIT_AUTHOR_EMAIL=who@example.com pull 6 e new
refuses "aren't by Claude" 6
pull 7 e new; sed -i.was 's/danielv14/somebody/' "$PULLS/7" && rm "$PULLS/7.was"
refuses "comes from somebody/codeblood" 7
