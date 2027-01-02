#!/usr/bin/env bash
# Builds Codeblood.app into a folder: tools/bundle.sh DIR [VERSION]. GitHub does this for a release, and tools/install.sh for the code you have.
# tools/bundle.sh --parts only looks, on any computer, that all it puts in the app is where it takes it from.
set -euo pipefail

NAME=Codeblood
BLOOD=0.0.30
BLOOD_SHA=302e8fa1c7cdf15822870f8c4577eb7fd1f4796f06beedba6f545f2ac55007ed

say() { printf '%s\n' "$*"; }
stop() { printf '%s\n' "$*" >&2; exit 1; }

out=${1:?"Say which folder Codeblood.app is to be put in."}
here=$(cd "$(dirname "$0")/.." && pwd -P)

if [ "$out" = --parts ]; then
    for x in tools/get.sh tools/clang.sh app/package.blood app/main.blood app/licenses app/assets/icon.iconset/icon_512x512@2x.png app/assets/fonts/{nerd-symbols,geist-regular,geist-mono-{regular,medium,half},fira-code-{regular,medium,half}}.ttf; do
        [ -e "$here/$x" ] || stop "tools/bundle.sh takes $x, which isn't there."
    done
    exit
fi

[ "$(uname -s)" = Darwin ] || stop "This builds a Mac app. On Linux, in app: blood build --release -o codeblood codeblood.main"
[ "$(uname -m)" = arm64 ] || stop "Blood needs a Mac with Apple Silicon."
# Blood says that it needs macOS 15, but it works here too.
[ "$(printf '%s\n' 14.4 "$(sw_vers -productVersion)" | sort -V | head -n 1)" = 14.4 ] || stop "This needs macOS 14.4 or later."
xcode-select -p >/dev/null 2>&1 || stop "Install Apple's command line tools first: xcode-select --install"
. "$here/tools/clang.sh"

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT

# A compiler of our own, in the version that this code was written for.
home="$HOME/.local/share/codeblood"
blood="$home/blood-$BLOOD/blood"
if [ ! -x "$blood" ]; then
    say "Fetching Blood $BLOOD"
    file="blood-$BLOOD-macos-arm64.tar.gz"
    curl -fsSL --proto '=https' -o "$work/$file" "https://github.com/anomalyco/blood/releases/download/v$BLOOD/$file"
    echo "$BLOOD_SHA  $work/$file" | shasum -a 256 -c - >/dev/null || stop "The download of Blood is damaged."
    mkdir -p "$home" "$work/blood"
    # Left by a download that was broken off.
    rm -rf "$home/blood-$BLOOD"
    tar -xzf "$work/$file" -C "$work/blood"
    mv "$work/blood" "$home/blood-$BLOOD"
fi

say "Building"
# The oldest macOS that Blood can build for. It says nothing of a lower one, and builds for 15.0.
export MACOSX_DEPLOYMENT_TARGET=14.4
(cd "$here/app" && "$blood" build --release -o "$work/codeblood" codeblood.main)

app="$work/Codeblood.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources/fonts"
# It has to run on a Mac that has none of what it was built with.
others=$(otool -L "$work/codeblood" | sed 1d | awk '{print $1}' | grep -vE '^(/usr/lib|/System)/' || true)
[ -z "$others" ] || stop "The program needs libraries that other Macs don't have: $others"
oldest=$(otool -l "$work/codeblood" | awk '$1 == "minos" {print $2}')
[ "$oldest" = "$MACOSX_DEPLOYMENT_TARGET" ] || stop "The program needs macOS $oldest, not $MACOSX_DEPLOYMENT_TARGET."
cp "$work/codeblood" "$app/MacOS/codeblood"
cp "$here/tools/get.sh" "$app/Resources/get.sh"
cp "$here"/app/assets/fonts/*.ttf "$app/Resources/fonts/"
cp -R "$here/app/licenses" "$app/Resources/licenses"
iconutil -c icns "$here/app/assets/icon.iconset" -o "$app/Resources/icon.icns"
# Without one it is that of the last release, with how many commits came after it as a fourth number.
version=${2:-$(git -C "$here" describe --tags --long --match 'v[0-9]*' 2>/dev/null | sed -E 's/^v(.*)-([0-9]+)-g[0-9a-f]+$/\1.\2/' || true)}
[[ "${version:=0.0.0}" =~ ^[0-9]+(\.[0-9]+)+$ ]] || stop "$version is not a version."
number=$(git -C "$here" rev-list --count HEAD 2>/dev/null || echo 1)
cat > "$app/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundleDevelopmentRegion</key><string>en</string>
  <key>CFBundleExecutable</key><string>codeblood</string>
  <key>CFBundleIdentifier</key><string>io.github.danielv14.codeblood</string>
  <key>CFBundleIconFile</key><string>icon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
  <key>CFBundleShortVersionString</key><string>$version</string>
  <key>CFBundleVersion</key><string>$number</string>
  <key>LSMinimumSystemVersion</key><string>$MACOSX_DEPLOYMENT_TARGET</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.developer-tools</string>
  <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
PLIST
plutil -lint -s "$app/Info.plist"
# Not a signature of Apple's, which costs money and is asked for only when a browser fetched the app. This one says that nothing
# in it was changed since.
codesign --force --sign - --identifier io.github.danielv14.codeblood "$work/Codeblood.app"
codesign --verify --strict "$work/Codeblood.app"
mkdir -p "$out"
ditto "$work/Codeblood.app" "$out/Codeblood.app"
