#!/usr/bin/env bash
# Puts what is in `dist` on codeblood.wernberg.dev, from a computer that is logged in to Cloudflare:
#
#   ./publish.sh look    changes nothing: which account it goes to, and which files are others than those that are out now
#   ./publish.sh go      puts them out, and sees that they are there
#
# CLOUDFLARE_ACCOUNT_ID says which account has the domain. README.md says who is asked, and when.
set -euo pipefail
cd "$(dirname "$0")"
site=${SITE:-https://codeblood.wernberg.dev}
stop() { printf 'NOT PUBLISHED: %s\n' "$*" >&2; exit 1; }
[ -s dist/index.html ] || stop "there is nothing in dist. Run ./build.sh first."
[ -n "${CLOUDFLARE_ACCOUNT_ID:-}" ] || stop "set CLOUDFLARE_ACCOUNT_ID to the account that has the domain. npx wrangler whoami lists them."
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# The files that are others out there. Cloudflare puts a script of its own at the end of a page, so a page is the same when all its
# lines are there. `_headers` is for Cloudflare itself, and is never given out.
others() {
    local file
    (cd dist && find . -type f ! -name '.*' ! -name _headers | sort) | while IFS= read -r file; do
        file=${file#./}
        case "$file" in index.html) at= ;; 404.html) at=nothing-here ;; *) at=$file ;; esac
        curl -sS -m 30 -o "$work/there" -H 'Cache-Control: no-cache' "$site/$at" || { echo "$file"; continue; }
        case "$file" in
            *.html) python3 -c 'import sys; a, b = (open(f, errors="replace").read() for f in sys.argv[1:]); sys.exit(any(l.replace("</body>", "").replace("</html>", "").strip() not in b for l in a.splitlines()))' "dist/$file" "$work/there" || echo "$file" ;;
            *) cmp -s "dist/$file" "$work/there" || echo "$file" ;;
        esac
    done
}

case "${1:-}" in
    look)
        npx --yes wrangler whoami 2>&1 | grep -F "$CLOUDFLARE_ACCOUNT_ID" || stop "this computer isn't logged in to the account $CLOUDFLARE_ACCOUNT_ID."
        others > "$work/others"
        if [ -s "$work/others" ]; then echo "Would change on $site:"; cat "$work/others"; else echo "NOTHING TO PUBLISH: $site has all of it."; fi
        ;;
    go)
        npx --yes wrangler deploy
        # For some seconds Cloudflare still gives out what was there before.
        for _ in $(seq 6); do
            others > "$work/others"
            if [ ! -s "$work/others" ]; then echo "PUBLISHED: $site"; exit; fi
            sleep 5
        done
        cat "$work/others" >&2
        stop "some time after the deploy these files are still others on $site."
        ;;
    *) sed -n '2,/^set/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 1 ;;
esac
