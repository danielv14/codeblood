#!/usr/bin/env bash
# Tries tools/get.sh on a Mac that has no Codeblood, with a Codeblood.zip and a `curl` that hands it out as the latest release:
# tools/get_test.sh CODEBLOOD_ZIP. It installs in /Applications, so it is for GitHub's machines.
set -euo pipefail

[ -n "${CI:-}" ] || { echo "This replaces the Codeblood in /Applications, so it only runs in CI." >&2; exit 1; }
zip=$1
here=$(cd "$(dirname "$0")" && pwd -P)
fake=$(mktemp -d)
trap 'rm -rf "${fake:?}"' EXIT
fail() { echo "$*" >&2; exit 1; }

ditto -x -k "$zip" "$fake/app"
version=$(plutil -extract CFBundleShortVersionString raw "$fake/app/Codeblood.app/Contents/Info.plist")
sum=$(shasum -a 256 "$zip" | cut -d' ' -f1)
# $1: the tag, $2: the sum that is released with it.
release() {
    cat > "$fake/curl" <<CURL
#!/bin/sh
case "\$*" in *releases/latest) printf '%s' "https://github.com/danielv14/codeblood/releases/tag/$1"; exit ;; esac
while [ \$# -gt 1 ]; do [ "\$1" != -o ] || to=\$2; shift; done
case "\$1" in
    */releases/download/$1/Codeblood.zip) echo fetched >> "$fake/log"; cp "$zip" "\$to" ;;
    */releases/download/$1/Codeblood.zip.sha256) echo "$2  Codeblood.zip" > "\$to" ;;
    *) echo "curl: not expected: \$1" >&2; exit 1 ;;
esac
CURL
    chmod +x "$fake/curl"
}
export PATH="$fake:$PATH"
codeblood="$HOME/.local/bin/codeblood"
app=/Applications/Codeblood.app

# A DW Editor, as the app was called before, and its command.
mkdir -p /Applications/dw.app/Contents "$HOME/.local/bin"
plutil -create xml1 /Applications/dw.app/Contents/Info.plist
plutil -insert CFBundleIdentifier -string dev.dw.editor /Applications/dw.app/Contents/Info.plist
echo '# dev.dw.editor' > "$HOME/.local/bin/dw"

release "v$version" "$sum"
# As the first time: through a pipe.
bash < "$here/get.sh" | tee "$fake/said"
[ "$(tail -n 1 "$fake/said")" = "Codeblood $version is in place." ] || fail "The first installation said something else."
codesign --verify --strict "$app"
[ ! -e /Applications/dw.app ] || fail "The app is still there under its old name."
"$HOME/.local/bin/dw" update | tee "$fake/said"
[ "$(cat "$fake/said")" = "Codeblood $version is already in place." ] || fail "The old command does something else."
"$codeblood" update | tee "$fake/said"
[ "$(cat "$fake/said")" = "Codeblood $version is already in place." ] || fail "The same version was installed again."
[ "$(wc -l < "$fake/log" | tr -d ' ')" = 1 ] || fail "The same version was fetched again."

release v9.9.9 "$sum"
"$codeblood" update
[ "$(wc -l < "$fake/log" | tr -d ' ')" = 2 ] || fail "A new version was not fetched."
codesign --verify --strict "$app"

release v9.9.9 0000
if "$codeblood" update; then fail "A damaged download was installed."; fi
codesign --verify --strict "$app"
echo "All good."
