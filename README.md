# koma

A desktop for KDE Plasma 6 that is a **grid**. Widgets — “pieces” — snap into it like a puzzle, in seven fixed shapes.

**Guide with pictures: <https://nagata1634.github.io/koma/>** ・ Specification for developers: [docs/SPEC.md](docs/SPEC.md)
・ Rules for pieces: [PIECES.md](PIECES.md) ・ 日本語は下にあります（[日本語](#日本語)）

![koma desktop](docs/img/desktop.jpg)

| Package | What it is |
|---|---|
| **Koma** (this repository) | The grid desktop (a Plasma containment), the grid math, the rules and tools for pieces. Any Plasma widget can be placed on it |
| [Koma Weather](https://github.com/nagata1634/koma-weather) | Weather whose main message changes with its size. No key |
| [Koma Health](https://github.com/nagata1634/koma-health) | Battery, CPU temperature and load, memory, disk space, network speed |
| [Koma Market](https://github.com/nagata1634/koma-market) | Exchange rates (no key); world index closes with your own EODHD key; news from feeds you choose. Values only, no advice |
| [Koma RSS](https://github.com/nagata1634/koma-rss) | Headlines from feeds you add |
| [Half Snap](https://github.com/nagata1634/kwin-halfsnap) | Optional KWin script: snaps windows to the same grid |

Pieces live in their own repositories, like Vim plugins: anyone can make one in their own place and list it in the
[catalog](https://nagata1634.github.io/koma/catalog/). The four above are made the same way.

## Install

From the [KDE Store](https://store.kde.org/p/2383378): right-click the desktop → Add or Manage Widgets… → Get New Widgets… → search “Koma”.
Install **Koma** and the pieces you want, then right-click → Desktop and Wallpaper… → Layout: **Koma**.

Or download the `.plasmoid` files from [Releases](https://github.com/nagata1634/koma/releases):
`kpackagetool6 -t Plasma/Applet -i koma-desktop-1.2.plasmoid`.

## Grid

The cell size is automatic (112–152 px, least space left at the edges). To fix columns × rows per screen:
`./koma grid 1108x1969=9x16` (writes to the koma desktop and Half Snap together; `./koma grid auto` to undo).

## Make a piece (3 minutes)

```sh
./koma new my-clock ~/src     # template (a working clock), with the grid math copied in
./koma try ~/src/my-clock     # try it in a window
./koma check ~/src/my-clock   # lint
./koma core ~/src/my-clock    # refresh the grid math after updating koma (--check to only compare)
./koma pack ~/src/my-clock    # the .plasmoid for KDE Store / GitHub Releases
```
See [CONTRIBUTING.md](CONTRIBUTING.md). Pieces by others are listed in the [catalog](https://nagata1634.github.io/koma/catalog/).

## Folders and tests

| Folder | Contents |
|---|---|
| `core/` | Grid math and the saved layout (copied into the desktop by `base/build.sh`, into pieces by `./koma core`) |
| `base/` | The desktop |
| `screens/` | Which screen is which (watch only) |
| `koma`, `template/` | Tool to make pieces, and the template |
| `catalog/`, `docs/` | Catalog and the guide site |
| `dev/` | Podman container: a headless Plasma for tests and screenshots (sibling `../koma-*` piece repositories are mounted read-only) |

Tests: `node core/test.js`, `cd screens && python3 test_roles.py`, the rest as in `.github/workflows/test.yml`.
Store file of the desktop: `./make-archives.sh` → `dist/`. Releasing (koma and pieces, semi-automatic): [docs/RELEASING.md](docs/RELEASING.md).

License: MIT. A hobby project; replies may be slow.

---

## 日本語

KDE Plasma 6 のデスクトップを**マス目**にします。ウィジェット（**駒**）を、決まった 7 種の大きさでパズルのように並べます。

**使い方（画像つき）: <https://nagata1634.github.io/koma/>** ・ 作る人向けの決まり: [docs/SPEC.md](docs/SPEC.md) ・ 駒の約束: [PIECES.md](PIECES.md)

| もの | 中身 |
|---|---|
| **コマ**（このリポジトリ） | マス目のデスクトップ・マス目の計算・駒の約束と道具。普通の Plasma のウィジェットも置ける |
| [天気の駒](https://github.com/nagata1634/koma-weather) | 大きさごとに主役が変わる天気。鍵なし |
| [調子の駒](https://github.com/nagata1634/koma-health) | 電池・CPU の温度と使用率・メモリ・ディスクの空き・ネットの速さ |
| [市況の駒](https://github.com/nagata1634/koma-market) | 為替（鍵なし）・自分の EODHD の鍵で世界の指数の終値・選んだ配信のニュース。値だけで助言はしない |
| [見出しの駒](https://github.com/nagata1634/koma-rss) | 自分で入れた配信の見出し |
| [Half Snap](https://github.com/nagata1634/kwin-halfsnap) | 入れなくてもよい KWin の拡張。窓を同じマス目に寄せる |

入れ方（[KDE Store](https://store.kde.org/p/2383378)）: デスクトップを右クリック →「ウィジェットを追加・管理」→「新しいウィジェットを入手」で「Koma」を探し、**Koma** と使いたい駒を入れる。
そのあと右クリック →「デスクトップと壁紙」→ レイアウトで「コマ」を選ぶ。[リリース](https://github.com/nagata1634/koma/releases)の `.plasmoid` を `kpackagetool6 -t Plasma/Applet -i` で入れても同じです。

マス目は自動（112〜152px で端の余りが一番少ないもの）。画面ごとに列・行を決めるには `./koma grid 1108x1969=9x16`（デスクトップと Half Snap の両方に書く。`./koma grid auto` で自動に戻す）。

駒は Vim の拡張のように、それぞれのリポジトリに置きます。誰でも自分の場所で作り、[カタログ](https://nagata1634.github.io/koma/catalog/)に載せられます（上の 4 つも同じ作り方）。

駒を作る: `./koma new my-clock ~/src` → `./koma try ~/src/my-clock`。`./koma core`（マス目の計算を写し直す）・`./koma pack`（ストア用のファイル）。詳しくは [CONTRIBUTING.md](CONTRIBUTING.md)。ほかの人の駒は[カタログ](https://nagata1634.github.io/koma/catalog/)。

許諾: MIT。個人の趣味なので、返事は遅いことがあります。
