# koma — behaviour specification

This file is for people who change the code. It lists the rules koma follows and **why**.
Users read the [guide](https://nagata1634.github.io/koma/) instead. Piece authors start with [PIECES.md](../PIECES.md).
日本語は下にあります（[日本語](#日本語)）。

When you change a rule, change this file in the same commit and add a test (`core/test.js`, `base/test/tst_piece.qml`)
that fails before the change.

## Parts

| Part | Role |
|---|---|
| `core/grid.js` | Grid math, the seven sizes. Pure JavaScript, no Qt. Copied into `base/` by `base/build.sh` and into a piece by `./koma core`; Half Snap builds it in too |
| `core/layout.js` | Reading, writing and carrying over the saved layout |
| `base/` | The desktop (containment `io.github.nagata1634.koma`). Places widgets; tells them nothing except their size |
| pieces | Widgets that follow PIECES.md, each in its own repository (ours: `koma-weather`, `koma-health`, `koma-market`, `koma-rss`). Each works on a normal Plasma desktop too |
| `koma` | Tool for piece authors: `new`, `try`, `check`, `core` (copy the grid math), `pack` (the .plasmoid), `add`, `remove`, `grid` |

## Grid

1. Cell size: tried 112, 120 … 152 px. The one leaving the least uncovered area wins; ties go to the one nearer 128.
   Columns and rows are always **even** (at least 2 × 2). The grid is centred in the screen's available area
   (panels excluded; with `bottomReserve` > 0, that much is kept free at the bottom instead of following the panels).
2. Fixed grids: setting `grids` (desktop) / `Grids` (Half Snap) = `WxH=CxR, …` where `WxH` is the whole screen
   size in logical pixels. Sizes within **3 px** count as the same screen (scale 1.3 reports 1107.69 as 1107 or 1108).
   A fixed grid whose cell would be under 48 px is ignored; odd counts are rounded down to even. `koma grid` writes
   both settings at once.
3. Handing the grid to Half Snap (1.2): each desktop writes the grid it actually uses to kwinrc
   `[Script-halfsnap] Koma_<output>=x,y,cell,cols,rows,screenWidth,screenHeight` (global coordinates) when it changes,
   and asks KWin to reconfigure. Half Snap follows it while the screen size matches, so windows and pieces share the
   very same lines, and a change to the grid rules needs only a koma update.

## Sizes

3. Only seven shapes (columns × rows): tiny 1×1, small 2×2, medium 4×2, large 4×4, wide 6×2, tall 2×4, huge 6×4.
   Free sizes are not allowed — fewer shapes means fewer broken layouts (decided 2026-12-02).
4. A piece declares the shapes it supports in `metadata.json` → `X-Koma.sizes`. The first is used when added.
   Without it, all seven are allowed and the start shape is the one nearest the widget's preferred size.
5. Resizing by hand snaps to the nearest allowed shape that fits on the screen; ties go to the smaller one.
6. Inside a piece, `sizeName(width, height)` tells the shape from the box alone (aspect ratio, then area for squares),
   so a piece never needs to know the grid.
7. A widget whose minimum size is larger than its cells is scaled down (not below 0.4×), never allowed to spill over.

## Arranging (edit mode only)

8. Drag onto free cells → it moves there. Onto exactly one other piece → the two swap (only when moving, never when
   resizing). Anything else → it goes back. Rules in `base/contents/ui/code/Arrange.js`.
9. Handles: top-left, bottom-left, bottom-right resize (the opposite corner stays); top-right × removes.
10. A newly added widget goes to the first free place from the top-left. If its shape does not fit, its smallest allowed
    shape is tried; if that does not fit either it waits hidden, and edit mode shows “N pieces do not fit”.
    **Nothing is ever deleted by the layout.**

## Saved layout

11. Saved per grid shape (`cols x rows`) in the desktop's `layout` setting, with the previous good copy in
    `layoutBackup`. Unreadable data is never overwritten with an empty layout.
12. A shape seen for the first time takes over the newest other shape: pieces that fit keep their place, the rest are
    placed largest first.
13. After arranging, the layout is also copied to other saved shapes with the same columns where everything fits
    (a portrait screen came back as 9×15 instead of 9×16 after a restart and lost its layout, 2026-12-02).
14. Widgets that are in the layout but not open right now keep their place, so a widget that comes back returns home.

## Settings (desktop, group `General`)

| Key | Default | Meaning |
|---|---|---|
| `gap` | 16 | Space between pieces (px) |
| `opacity` | 72 | How solid the piece background is (%) |
| `grids` | empty | Fixed columns × rows per screen (see 2) |
| `bottomReserve` | 0 | Space kept free at the bottom (px); 0 = follow the panels |
| `layout`, `layoutBackup` | — | Saved layout (do not edit by hand) |

## Testing

- `node core/test.js` — grid, sizes, layout.
- `base/test/tst_piece.qml` — real mouse drags on the desktop's piece frame (`qmltestrunner` in the `dev/` container).
- `dev/desktop` — a full headless Plasma in Podman, for screenshots and anything only real Plasma shows.

---

## 日本語

コードを直す人向けの決まりとその理由です。使う人向けの説明は[サイト](https://nagata1634.github.io/koma/)、駒を作る人は [PIECES.md](../PIECES.md) から。
決まりを変えたら、同じコミットでこのファイルも直し、変える前の版では落ちる試験を足してください。

1. 1 マスは 112〜152px（8 刻み）のうち、覆えない広さが一番少ないもの。同じなら 128 に近い方。2 列 1 行以上。パネルを除いた広さの真ん中に置く。
2. 画面ごとに列・行を決められる（`WxH=CxR`、W×H は画面全体の論理 px）。**3px までの違いは同じ画面**（倍率 1.3 で 1107.69 が 1107 にも 1108 にもなる）。1 マスが 48px 未満になる指定は無視。`koma grid` が土台と Half Snap の両方に書く。
3. 大きさは 7 種だけ（最小 1×1・小 2×2・中 4×2・大 4×4・横長 6×2・縦長 2×4・最大 6×4）。崩れを減らすため自由な大きさは認めない（本人 2026-12-02）。
4. 駒は `X-Koma.sizes` で使える大きさを宣言する。最初のものが置いたときの大きさ。無ければ 7 種すべて、最初は本来の大きさに一番近いもの。
5. 手で大きさを変えると、画面に入る使える大きさのうち一番近いものに吸い付く（同じなら小さい方）。
6. 駒の中では `sizeName(幅, 高さ)` で、マス目を知らなくても今の種類が分かる。
7. 最小の大きさがマスより大きいウィジェットは縮めて収める（0.4 倍まで）。はみ出させない。
8. 編集の間だけ動かせる。空きへ落とせば移動、ほかの駒 1 つの上なら入れ替え（大きさ変更では入れ替えない）、それ以外は元へ戻る。
9. 左上・左下・右下の丸で大きさ（反対の角は動かない）、右上の × で外す。
10. 足した駒は左上から最初の空きへ。入らなければ一番小さい使える大きさで、それでも無理なら隠して「入りきらない駒 N 個」と出す。**並びの都合で消すことはしない。**
11. 並びはマス目の形（列x行）ごとに `layout` に記録し、前の良い控えを `layoutBackup` に置く。読めない記録を空で上書きしない。
12. 初めての形は、一番新しい別の形から引き継ぐ（入る物はそのまま、ほかは大きい順）。
13. 並べ替えたら、列が同じで全部入る別の形にも写す（再起動で 9×16 が 9×15 になり古い並びに戻った、12-02）。
14. 記録にあるが今開いていないウィジェットの場所は残す（戻ってきたら元の場所へ）。

設定（`gap` すき間 16・`opacity` 板の濃さ 72・`grids`）と試験は、上の英語の表のとおりです。
