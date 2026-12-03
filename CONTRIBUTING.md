# 加わり方

## コードを書かない人
[アイデアを書く](https://github.com/nagata1634/koma/issues/new/choose)だけで十分です。欲しい駒、見た目の感想、翻訳、分かりにくい説明の指摘も歓迎です。

## 作る人（3 分で動く）
```sh
git clone https://github.com/nagata1634/koma && cd koma
./koma new my-clock ~/src     # ひな形（動く時計）
./koma try ~/src/my-clock     # 窓で試す
./koma check ~/src/my-clock   # 壊れていないか見る
./koma core ~/src/my-clock    # koma を新しくしたら、マス目の計算（sizeName など）を写し直す
./koma pack ~/src/my-clock    # KDE Store・GitHub Releases に出す .plasmoid
```
駒は**自分のリポジトリ**に置きます（Vim の拡張と同じ。koma に送る必要はありません）。見本は [koma-weather](https://github.com/nagata1634/koma-weather) などの 4 つで、`build.sh` と自動試験の形をそのまま真似できます。
QML を直して、もう一度 `try` するだけです。組み立て（コンパイル）は要りません。土台の改造も、`core/` だけ取り出して別の物を作るのも自由です（MIT）。

### 自分のデスクトップを汚さずに試す（Podman）
```sh
podman build -t koma-dev dev                                   # 初回だけ（約 700MB の取得）
dev/run ./koma check template                                  # qmllint つきの検査
GPU=1 dev/run dev/shot template 512 256 dev/out/a.png          # 画面を出さずに画像にする
```
中で別の Plasma が動きます。渡すのはこのフォルダ（と隣の kwin-halfsnap）だけで、通信は切ってあります。`GPU=1` は描画装置だけを渡します（KWin が使います）。

- [PIECES.md](PIECES.md) の 5 つは相談の出発点で、守らないと載せない、というものではありません
- 言語も道具も自由です。大きさに応じた出し方も作者が決めます

## カタログに載せる
`catalog/<id>.json` を 1 つ足し（見本は `catalog/halfsnap.json`）、`node catalog/check.js` をして Pull Request へ。プログラムは自分の場所に置いたままで構いません。載っていることは安全の保証ではありません。

個人の趣味なので、返事は遅いことがあります。

**English:** No code needed for ideas (open an issue). To make a piece: `./koma new`, edit the QML, `./koma try`; `./koma pack` for the store. Keep it in your own repository (examples: koma-weather, koma-health, koma-market, koma-rss). Fork freely (MIT). List it by adding one `catalog/<id>.json`.
