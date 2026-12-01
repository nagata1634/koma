# koma（コマ）

デスクトップを**マス目**にして、決まった大きさのウィジェット（**駒**）をパズルのように並べるための、小さなプログラムの集まりです。KDE Plasma 6 向け。

**試作の段階です。** 土台（デスクトップ）は、画面なしの環境でだけ試しています。

| フォルダ | 中身 | 状態 |
|---|---|---|
| `core/` | マス目の計算と、置き場の記録 | 試験あり |
| `base/` | 駒を並べる土台（デスクトップ）。普通の Plasma のウィジェットも、ほかの作者のものも置ける | 試作 |
| `pieces/` | 駒（天気・見出し・市況・調子） |  試作 |
| `screens/` | どの画面を何番にするかの判定と見張り（はじめは何も変えない） | 試験あり |
| `weather/` | 世界の天気を読んで形をそろえる（[取得元](weather/README.md)） | 試験あり（通信あり） |
| `koma`・`template/` | 駒を作る道具と、動くひな形 | |
| `catalog/`・`docs/` | [カタログ](https://nagata1634.github.io/koma/) | |

- **3 分で駒を作る: [CONTRIBUTING.md](CONTRIBUTING.md)**（`./koma new my-clock`）。コードを書かない人の参加口もあります
- 駒の約束は [PIECES.md](PIECES.md)（5 つだけ）
- 窓を同じマス目に寄せる [Half Snap](https://github.com/nagata1634/kwin-halfsnap)

試験: `node core/test.js` / `cd screens && python3 test_roles.py`

許諾: MIT。KDE の部品を使う土台を足すときは、その部分だけ GPL になることがあります。

---

**English (short):** Small programs for a desktop grid on KDE Plasma 6: fixed-size widgets ("pieces") placed like a puzzle. Early stage; the desktop itself is not here yet. The Japanese text is authoritative. A hobby project, so replies may be slow.
