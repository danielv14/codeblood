#!/usr/bin/env bash
# Builds the code that is here and installs that, for whoever works on codeblood. Everybody else gets the latest release, with
# tools/get.sh. `codeblood update` goes back to that.
#
#   tools/install.sh            build and install
#   tools/install.sh --to DIR   put the app in DIR instead of /Applications
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd -P)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
"$here/bundle.sh" "$work"
"$here/get.sh" --from "$work/Codeblood.app" "$@"
