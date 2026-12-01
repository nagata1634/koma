# 駒を載せる

1. [PIECES.md](PIECES.md) を読む（5 つだけ。普通の Plasma のウィジェットで構いません）
2. `catalog/<id>.json` を 1 つ足す（`catalog/halfsnap.json` が見本。駒は `"type": "piece"` と `"sizes": ["2x1"]`）
3. `node catalog/check.js` を実行して、`docs/catalog.json` も一緒に Pull Request へ

載せるのは名前・説明・配布元の URL だけです。プログラムそのものは、あなたのリポジトリや KDE Store に置いてください。載っていることは、安全を保証しません。

個人の趣味なので、返事は遅いことがあります。

**English:** add one `catalog/<id>.json`, run `node catalog/check.js`, open a pull request. Listing is not an endorsement.
