#!/usr/bin/env bash
# That no file of code is longer than can be read at once: tools/size.sh. Divide one that is by what changes together, not in the
# middle. What is data or comes from others isn't code, so only what is written here is looked at.
set -euo pipefail
MOST=600
cd "$(dirname "$0")/.."
git ls-files -z --cached --others --exclude-standard 'app/*.blood' 'site/*.blood' 'tools/*' ':!tools/lint.txt' | xargs -0 wc -l | awk -v most="$MOST" '
    $2 != "total" && $1 > most { print $2 " has " $1 " lines, and " most " is the most"; bad = 1 }
    END { exit bad }'
