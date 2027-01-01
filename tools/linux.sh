#!/usr/bin/env bash
# Puts what codeblood is built, tested and drawn with on a Linux without it: tools/linux.sh. Made for Ubuntu 24.04 with sudo or as root,
# so for GitHub and for sessions in the cloud. What is there already is left as it is, so it can be run again at any time.
set -euo pipefail

BLOOD=0.0.30
BLOOD_SHA=634709a5df3dcea0b6922ad6d48c426cfe92987f1457c4a13e678ab4915cf1ab
WGPU=v29.0.1.1
WGPU_SHA=95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a

[ "$(uname -sm)" = "Linux x86_64" ] || { echo "This is for Linux on x86_64. On a Mac: tools/install.sh" >&2; exit 1; }
root() { if [ "$(id -u)" = 0 ]; then "$@"; else sudo "$@"; fi; }
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
home=/opt/codeblood-tools

# Ubuntu's own Clang is too old for the window: it knows no #embed.
packages=(clang-19 lld-19 llvm-19 libwayland-dev libfreetype-dev libharfbuzz-dev libfontconfig-dev libxkbcommon-dev libxkbcommon-x11-dev libxcb1-dev libxcb-randr0-dev unzip)
# A graphics card in software, for tools/shots.sh. The tests draw nothing.
[ -n "${CI:-}" ] || packages+=(mesa-vulkan-drivers)
if ! dpkg -s "${packages[@]}" >/dev/null 2>&1; then
    root apt-get update -qq || true
    root env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq --no-install-recommends "${packages[@]}" >/dev/null
fi

if [ ! -e "$home/wgpu-$WGPU" ]; then
    curl -fsSL -o "$work/wgpu.zip" "https://github.com/gfx-rs/wgpu-native/releases/download/$WGPU/wgpu-linux-x86_64-release.zip"
    echo "$WGPU_SHA  $work/wgpu.zip" | sha256sum -c - >/dev/null
    unzip -q "$work/wgpu.zip" -d "$work/wgpu"
    root mkdir -p /usr/local/include/webgpu "$home"
    root cp "$work"/wgpu/include/webgpu/*.h /usr/local/include/webgpu/
    root cp "$work/wgpu/lib/libwgpu_native.so" /usr/local/lib/
    root ldconfig
    root touch "$home/wgpu-$WGPU"
fi

if [ ! -x "$home/blood-$BLOOD/blood" ]; then
    file="blood-$BLOOD-linux-x86_64.tar.gz"
    curl -fsSL -o "$work/$file" "https://github.com/anomalyco/blood/releases/download/v$BLOOD/$file"
    echo "$BLOOD_SHA  $work/$file" | sha256sum -c - >/dev/null
    mkdir "$work/blood"
    tar -xzf "$work/$file" -C "$work/blood"
    root rm -rf "$home/blood-$BLOOD"
    root mkdir -p "$home"
    root cp -R "$work/blood" "$home/blood-$BLOOD"
fi

# Blood looks for a program called `clang`. Only Blood is to find this one, so it is not put before Ubuntu's for everybody else.
root mkdir -p "$home/clang"
for t in clang clang++ lld ld.lld llc llvm-ar; do root ln -sfn "/usr/bin/$t-19" "$home/clang/$t"; done
printf '#!/bin/sh\nPATH="%s:$PATH" exec "%s" "$@"\n' "$home/clang" "$home/blood-$BLOOD/blood" > "$work/run"
root install -m 755 "$work/run" /usr/local/bin/blood
echo "blood $BLOOD is ready: $(command -v blood)"
