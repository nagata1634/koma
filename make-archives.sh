#!/usr/bin/env bash
# SPDX-License-Identifier: MIT
# KDE Store / GitHub Releases 用のデスクトップのアーカイブを dist/ に作る: koma-desktop-<版>.plasmoid
# kpackagetool6 -t Plasma/Applet -i <ファイル> で入る。駒はそれぞれのリポジトリ（koma-weather など）で ./koma pack
set -euo pipefail
cd "$(dirname "$0")"
base/build.sh >/dev/null
rm -rf dist && mkdir -p dist
f="$(./koma pack base dist)"
v="$(python3 -I -c 'import json,sys;print(json.load(open(sys.argv[1]))["KPlugin"]["Version"])' base/metadata.json)"
mv "$f" "dist/koma-desktop-$v.plasmoid" && echo "dist/koma-desktop-$v.plasmoid"
