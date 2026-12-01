#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# core をそのまま写す（--check は写しが古くないか見るだけ）
set -euo pipefail
cd "$(dirname "$0")"
out=contents/ui/code/core.js
new="$(printf '.pragma library\n// base/build.sh が作る。直すのは core/\n'; cat ../core/grid.js ../core/layout.js)"
if [ "${1:-}" = --check ]; then [ "$new" = "$(cat "$out")" ] && echo "写しは最新"; exit; fi
printf '%s\n' "$new" > "$out"
