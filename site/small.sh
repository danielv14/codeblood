#!/usr/bin/env bash
# Takes the small pictures of "Also in its veins" anew, of the app as it is in this folder, over the made-up project of tools/demo:
#
#   ./small.sh            all of them, in a minute and a half
#   ./small.sh search     only that one
#
# `cuts` says what is cut out of each. It changes when the app does, so look at them afterwards. KEEP=DIR keeps the whole windows
# there, to measure in. Needs Python with Pillow, npm, and tools/linux.sh first.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
only=${1:-}
wanted() { [ -z "$only" ] || [ "$only" = "$1" ]; }
work=$(mktemp -d)
trap 'kill $(jobs -p) 2>/dev/null || true; rm -rf "$work"' EXIT
(cd "$here/../app" && blood build --dev -o codeblood codeblood.main) >"$work/log" 2>&1 || { cat "$work/log" >&2; exit 1; }

# The project, with more in it than the demo needs: branches that are worked on, and tools that find something wrong.
export GIT_CONFIG_GLOBAL=/dev/null GIT_AUTHOR_NAME=Alex GIT_AUTHOR_EMAIL=alex@example.com GIT_COMMITTER_NAME=Alex GIT_COMMITTER_EMAIL=alex@example.com
"$here/../tools/demo/repo.sh" "$work/demo"
repo=$work/demo/split-totals
for name in rate-limit receipts-job fix-refunds; do git -C "$work/demo/shop-api" worktree add -q "../$name" -b "$name"; done
# What the tools say is only for the picture of the problems. Their own files aren't shown among the changes.
broken() {
    local tools=$work/tools
    mkdir "$tools"
    (cd "$tools" && npm init -y && npm install --no-audit --no-fund typescript@5 eslint@9 typescript-eslint@8 prettier@3) >"$work/log" 2>&1 || { cat "$work/log" >&2; exit 1; }
    ln -s "$tools/node_modules" "$1/node_modules"
    printf '%s\n' node_modules tsconfig.json eslint.config.js .prettierrc >>"$(git -C "$1" rev-parse --git-common-dir)/info/exclude"
    printf '{ "compilerOptions": { "strict": true, "noEmit": true, "module": "esnext", "moduleResolution": "bundler" }, "include": ["src"] }\n' >"$1/tsconfig.json"
    printf 'import ts from "typescript-eslint"\nexport default ts.config(ts.configs.recommended)\n' >"$1/eslint.config.js"
    printf '{ "semi": false, "printWidth": 120 }\n' >"$1/.prettierrc"
    cat >"$1/src/services/refunds.ts" <<'X'
import { total } from "./invoices/totals"
import type { Line } from "./invoices/lines"

export function refund(lines: Line[], part: string): number {
  const fee = 25
  return  total(lines) * part
}
X
}
# NAME WIDTH HEIGHT STEP...: the same steps in both themes.
take() {
    wanted "$1" || return 0
    local pids=()
    for theme in own latte; do
        CODEBLOOD_HOME="$work/$1-$theme" PATH="$here/../tools/demo:$PATH" timeout 60 "$here/../app/codeblood" --shots "$2" "$3" "open=$repo" "theme=$theme" wait wait "${@:4}" wait "shot=$work/$1-$theme.png" &
        pids+=($!)
    done
    for p in "${pids[@]}"; do wait "$p"; done
}
take branches 1100 700 side=branches wait wait
take pulls 1100 700 side=hub wait wait
take commit 1100 700 side=changes commit-panel "message=Count the sum in one place"
take search 1100 700 side=search search=total wait wait
take editor 900 420 sidebar goto=src/services/payments.ts wait term wait "term-type=PS1='\$ '; clear" term-enter wait "term-type=git status --short" term-enter wait
take fonts 1100 700 settings=fonts
take pointer 1100 700 side=changes "menu-on=file src/services/payments.ts"
if wanted problems; then
    broken "$repo"
    take problems 1100 700 side=problems wait wait wait
fi

[ -z "${KEEP:-}" ] || { mkdir -p "$KEEP" && cp "$work"/*.png "$KEEP"; }
mkdir -p "$here/public/img/small"
python3 - "$work" "$here/public/img/small" <<'P'
import os, sys
from PIL import Image
work, out = sys.argv[1:]
# Where the cut begins, in points from the left and the top. All are as large, as `small` in page.blood says, with two pixels to a point.
W, H = 300, 225
cuts = dict(branches=(52, 30), pulls=(52, 182), commit=(52, 72), search=(52, 76), problems=(52, 76), editor=(48, 101), fonts=(654, 140), pointer=(56, 214))
for name, (x, y) in cuts.items():
    for theme, called in (("own", "dark"), ("latte", "light")):
        file = f"{work}/{name}-{theme}.png"
        if os.path.exists(file):
            Image.open(file).convert("RGB").crop((x * 2, y * 2, (x + W) * 2, (y + H) * 2)).save(f"{out}/{name}-{called}.webp", quality=84, method=6)
P
