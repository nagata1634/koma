#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# 天気の駒に weather/ のプログラムを、どの駒にも core/grid.js（大きさの 5 種の見分け方）を写す（--check は写しが古くないか見るだけ）
set -euo pipefail
cd "$(dirname "$0")/.."
bad=0
for f in common advice cli weather jma open_meteo nws bright_sky met_norway; do
  to="pieces/weather/contents/bin/$f.py"
  if [ "${1:-}" = --check ]; then cmp -s "weather/$f.py" "$to" || { echo "古い: $to"; bad=1; }; else cp "weather/$f.py" "$to"; fi
done
core="$(printf '.pragma library\n// pieces/build.sh が作る。直すのは core/grid.js\n'; cat core/grid.js)"
for d in pieces/*/; do
  to="$d/contents/ui/code/core.js"
  if [ "${1:-}" = --check ]; then [ "$core" = "$(cat "$to" 2>/dev/null)" ] || { echo "古い: $to"; bad=1; }; else mkdir -p "$(dirname "$to")"; printf '%s\n' "$core" > "$to"; fi
done
[ "${1:-}" = --check ] && [ $bad = 0 ] && echo "写しは最新"
exit $bad
