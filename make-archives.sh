#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# KDE Store / GitHub Releases 用のアーカイブを dist/ に作る: koma-desktop-<版>.plasmoid と koma-<駒>-<版>.plasmoid
# どれも kpackagetool6 -t Plasma/Applet -i <ファイル> で入る。試験・作るための道具は入れない
set -euo pipefail
cd "$(dirname "$0")"; top="$PWD"
base/build.sh >/dev/null && pieces/build.sh >/dev/null
rm -rf dist && mkdir -p dist
pack() { # <フォルダ> <名前>
  local v; v="$(python3 -I -c 'import json,sys;print(json.load(open(sys.argv[1]))["KPlugin"]["Version"])' "$1/metadata.json")"
  (cd "$1" && zip -qr "$top/dist/$2-$v.plasmoid" metadata.json contents -x '*/__pycache__/*' '*.pyc')
  echo "dist/$2-$v.plasmoid"
}
pack base koma-desktop
for d in pieces/*/; do d="${d%/}"; pack "$d" "koma-$(basename "$d")"; done
