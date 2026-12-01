#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# 天気の駒に weather/ のプログラムを写す（--check は写しが古くないか見るだけ）
set -euo pipefail
cd "$(dirname "$0")/.."
bad=0
for f in common advice cli weather jma open_meteo nws bright_sky met_norway; do
  to="pieces/weather/contents/bin/$f.py"
  if [ "${1:-}" = --check ]; then cmp -s "weather/$f.py" "$to" || { echo "古い: $to"; bad=1; }; else cp "weather/$f.py" "$to"; fi
done
[ "${1:-}" = --check ] && [ $bad = 0 ] && echo "写しは最新"
exit $bad
