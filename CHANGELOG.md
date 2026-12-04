# Changelog / 変更履歴

Newest first. A release is made from the section of its version (`## 1.2`) — see [releasing](https://github.com/nagata1634/koma/blob/main/docs/RELEASING.md).
新しい順。リリースは、その版の見出し（`## 1.2`）の下から作られます。

## 1.2

- The desktop hands its grid to Half Snap (1.1 or later), so window edges land on exactly the lines the pieces use, and a change to the grid needs only a koma update.
- デスクトップが自分のマス目を Half Snap（1.1 以降）に渡す。窓の端が駒とまったく同じ線に揃い、マス目の決まりが変わっても koma の更新だけで済む。
- Store kit: the build command gets the koma location (KOMA); pictures count as changed only when the picture files change.
- 公開の一式: 作る手順に koma の場所を渡す。画像は画像のファイルが変わったときだけ「変わった」とする。

## 1.1

- Columns and rows are always even (fixed counts are rounded down too). Every piece except 1×1 is an even size, so pieces fill the grid to the edges in steps of 2.
- 列・行は必ず偶数（決めた数が奇数でも切り下げる）。駒は 1x1 以外すべて偶数の大きさなので、2 マス単位で端まで埋まる。
- Setting “space to keep free at the bottom” (0 = follow the panels, as before). With a dock that changes size or hides when windows overlap, the pieces no longer move.
- 設定「下に空けておく高さ」（0 ならパネルに合わせる＝今まで通り）。大きさを変えるドックや窓で隠れるドックでも、駒が動かない。

## 1.0

- First release: the desktop. Pieces are in their own repositories (koma-weather, koma-health, koma-market, koma-rss).
- 最初の公開版（デスクトップ）。駒はそれぞれのリポジトリにあります。
