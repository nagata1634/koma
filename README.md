# koma

A desktop for KDE Plasma 6 that is a **grid**. Widgets — “pieces” — snap into it like a puzzle, in seven fixed shapes.

**Guide with pictures: <https://nagata1634.github.io/koma/>** ・ Specification for developers: [docs/SPEC.md](docs/SPEC.md)
・ Rules for pieces: [PIECES.md](PIECES.md) ・ 日本語は下にあります（[日本語](#日本語)）

![koma desktop](docs/img/desktop.jpg)

| Package | What it is |
|---|---|
| **Koma** (`base/`) | The grid desktop (a Plasma containment). Everything else requires it. Any Plasma widget can be placed on it |
| Koma Weather (`pieces/weather`) | Weather whose main message changes with its size. No key (JMA / NWS / Bright Sky / Open-Meteo, [sources](weather/README.md)) |
| Koma Health (`pieces/health`) | Battery and CPU temperature |
| Koma Market (`pieces/market`) | Exchange rates (no key); world index closes with your own EODHD key. Values only, no advice |
| Koma RSS (`pieces/rss`) | Headlines from feeds you add |
| [Half Snap](https://github.com/nagata1634/kwin-halfsnap) | Optional KWin script: snaps windows to the same grid |

## Install

From the [KDE Store](https://store.kde.org/p/2383378): right-click the desktop → Add or Manage Widgets… → Get New Widgets… → search “Koma”.
Install **Koma** and the pieces you want, then right-click → Desktop and Wallpaper… → Layout: **Koma**.

Or download the `.plasmoid` files from [Releases](https://github.com/nagata1634/koma/releases):
`kpackagetool6 -t Plasma/Applet -i koma-desktop-1.0.plasmoid`.

## Grid

The cell size is automatic (112–152 px, least space left at the edges). To fix columns × rows per screen:
`./koma grid 1108x1969=9x16` (writes to the koma desktop and Half Snap together; `./koma grid auto` to undo).

## Make a piece (3 minutes)

```sh
./koma new my-clock ~/src     # template (a working clock)
./koma try ~/src/my-clock     # try it in a window
./koma check ~/src/my-clock   # lint
```
See [CONTRIBUTING.md](CONTRIBUTING.md). Pieces by others are listed in the [catalog](https://nagata1634.github.io/koma/catalog/).

## Folders and tests

| Folder | Contents |
|---|---|
| `core/` | Grid math and the saved layout (copied into the desktop and pieces by `base/build.sh` / `pieces/build.sh`) |
| `base/` | The desktop |
| `pieces/` | The four pieces |
| `screens/` | Which screen is which (watch only) |
| `weather/` | Weather sources in one shape |
| `koma`, `template/` | Tool to make pieces, and the template |
| `catalog/`, `docs/` | Catalog and the guide site |
| `dev/` | Podman container: a headless Plasma for tests and screenshots |

Tests: `node core/test.js`, `cd screens && python3 test_roles.py`, the rest as in `.github/workflows/test.yml`.
Store files: `./make-archives.sh` → `dist/`.

License: MIT. A hobby project; replies may be slow.

---

## 日本語

KDE Plasma 6 のデスクトップを**マス目**にします。ウィジェット（**駒**）を、決まった 7 種の大きさでパズルのように並べます。

**使い方（画像つき）: <https://nagata1634.github.io/koma/>** ・ 作る人向けの決まり: [docs/SPEC.md](docs/SPEC.md) ・ 駒の約束: [PIECES.md](PIECES.md)

| もの | 中身 |
|---|---|
| **コマ**（`base/`） | マス目のデスクトップ。ほかはすべて、これが前提。普通の Plasma のウィジェットも置ける |
| 天気の駒 | 大きさごとに主役が変わる天気。鍵なし（[取得元](weather/README.md)） |
| 調子の駒 | バッテリーと CPU の温度 |
| 市況の駒 | 為替（鍵なし）と、自分の EODHD の鍵で世界の指数の終値。値だけで助言はしない |
| 見出しの駒 | 自分で入れた配信の見出し |
| [Half Snap](https://github.com/nagata1634/kwin-halfsnap) | 入れなくてもよい KWin の拡張。窓を同じマス目に寄せる |

入れ方（[KDE Store](https://store.kde.org/p/2383378)）: デスクトップを右クリック →「ウィジェットを追加・管理」→「新しいウィジェットを入手」で「Koma」を探し、**Koma** と使いたい駒を入れる。
そのあと右クリック →「デスクトップと壁紙」→ レイアウトで「コマ」を選ぶ。[リリース](https://github.com/nagata1634/koma/releases)の `.plasmoid` を `kpackagetool6 -t Plasma/Applet -i` で入れても同じです。

マス目は自動（112〜152px で端の余りが一番少ないもの）。画面ごとに列・行を決めるには `./koma grid 1108x1969=9x16`（デスクトップと Half Snap の両方に書く。`./koma grid auto` で自動に戻す）。

駒を作る: `./koma new my-clock ~/src` → `./koma try ~/src/my-clock`。詳しくは [CONTRIBUTING.md](CONTRIBUTING.md)。ほかの人の駒は[カタログ](https://nagata1634.github.io/koma/catalog/)。

許諾: MIT。個人の趣味なので、返事は遅いことがあります。
