# 加わり方

## コードを書かない人
[アイデアを書く](https://github.com/nagata1634/koma/issues/new/choose)だけで十分です。欲しい駒、見た目の感想、翻訳、分かりにくい説明の指摘も歓迎です。

## 作る人（3 分で動く）
```sh
git clone https://github.com/nagata1634/koma && cd koma
./koma new my-clock ~/src     # ひな形（動く時計）
./koma try ~/src/my-clock     # 窓で試す
./koma check ~/src/my-clock   # 壊れていないか見る
```
QML を直して、もう一度 `try` するだけです。組み立て（コンパイル）は要りません。土台の改造も、`core/` だけ取り出して別の物を作るのも自由です（MIT）。

- [PIECES.md](PIECES.md) の 5 つは相談の出発点で、守らないと載せない、というものではありません
- 言語も道具も自由です。大きさに応じた出し方も作者が決めます

## カタログに載せる
`catalog/<id>.json` を 1 つ足し（見本は `catalog/halfsnap.json`）、`node catalog/check.js` をして Pull Request へ。プログラムは自分の場所に置いたままで構いません。載っていることは安全の保証ではありません。

個人の趣味なので、返事は遅いことがあります。

**English:** No code needed for ideas (open an issue). To make a piece: `./koma new`, edit the QML, `./koma try`. Fork freely (MIT). List it by adding one `catalog/<id>.json`.
