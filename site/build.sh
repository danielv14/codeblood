#!/usr/bin/env bash
# Puts the whole site in `dist`.
set -euo pipefail
cd "$(dirname "$0")"
rm -rf dist
cp -R public dist
blood run site.main -- dist
