#!/usr/bin/env bash
# Which files of the app itself have changed since the release $1: tools/changed.sh v0.1.41. Nothing when none have.
set -euo pipefail

# What ends up in the app, or decides how it is built.
git diff --name-only "${1:?"Say which release it is compared with."}" HEAD -- '*.blood' ':!*_tests.blood' package.lock mac assets fonts licenses tools/bundle.sh tools/get.sh
