#!/usr/bin/env bash
# Takes the pictures in public/img anew, of the app as it is in this folder:
#
#   ./pictures.sh HONO
#
# HONO is a clone of github.com/honojs/hono, with its packages installed and standing on the branch `immutable-headers`: one commit
# that isn't pushed, with what #5855 changed. Needs Python with Pillow, and tools/linux.sh first.
set -euo pipefail
hono=$(cd "${1:?say where Hono is}" && pwd -P)
here=$(cd "$(dirname "$0")" && pwd -P)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
(cd "$here/../app" && blood build --dev -o codeblood codeblood.main)

# NAME WIDTH HEIGHT STEP...: the same steps in both themes.
take() {
    for theme in own latte; do
        CODEBLOOD_HOME="$work/$1-$theme" timeout 100 "$here/../app/codeblood" --shots "$2" "$3" "open=$hono" "theme=$theme" wait wait "${@:4}" wait "shot=$work/$1-$theme.png" &
    done
}
# The first without the packages, or the sign for problems counts those that Hono's own settings give in a clone.
mv "$hono/node_modules" "$work/packages"
take hero 1200 760 columns
wait
mv "$work/packages" "$hono/node_modules"
take changes 1160 600 read wait read
take note 1200 760 hover=300,451 note wait "say=Does the new Response keep the status text? Add a test for that."
wait
take refs 1112 760 "open=$hono src/types.ts:83:14" wait wait refer wait wait ref=112
take graph 1000 1150 side=graph graph wait wait graph-open=src wait sidebar wait graph-fit
wait

python3 - "$work" "$here/public/img" <<'P'
import sys
from PIL import Image
work, out = sys.argv[1:]
# What is cut out of each, as left, top, right and bottom. Then the width and height in words.blood are those of the cut.
cuts = dict(hero=(0, 0, 2400, 1520), changes=(96, 80, 2320, 1160), note=(704, 252, 2400, 1520), refs=(68, 78, 2156, 1290), graph=(330, 720, 1770, 2196))
for name, cut in cuts.items():
    for theme, called in (("own", "dark"), ("latte", "light")):
        i = Image.open(f"{work}/{name}-{theme}.png").convert("RGB").crop(cut)
        i.save(f"{out}/{name}-{called}.webp", quality=82, method=6)
        i.resize((1100, round(1100 * i.height / i.width)), Image.LANCZOS).save(f"{out}/{name}-{called}-1100.webp", quality=82, method=6)
        print(name, called, i.size)
P
