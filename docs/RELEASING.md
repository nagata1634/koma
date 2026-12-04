# Releasing (koma and pieces)

Semi-automatic: GitHub makes the release and a to-do issue; the KDE Store page is updated by hand.
The store has no official upload API, and driving its web pages from CI would mean storing the account password
in GitHub. 日本語は下にあります（[日本語](#日本語)）.

## Files in each repository

| File | What |
|---|---|
| `store/store.json` | `id` (KDE Store product number), `gallery` (up to 5 pictures, in order); koma also `metadata`, `build` |
| `store/description.txt` | The store description, exactly as pasted into the store |
| `CHANGELOG.md` | `## 1.2` section per version, newest first |
| `.github/workflows/release.yml` | Calls `store-release.yml` of this repository on a `v*` tag |

`tools/store-kit <repo> --check` (also run by the tests) checks that these exist and that `CHANGELOG.md` has the version in `metadata.json`.

## Steps

1. Change the code. For pieces, refresh the pictures when the look changed: `dev/sizes ../<piece> out/<piece> [conf]`
   in the `dev/` container, then copy them to `store/sizes/`.
2. Raise `Version` in `metadata.json`, add `## <version>` to `CHANGELOG.md`, edit `store/description.txt` if needed. Commit and push.
3. `git tag v<version> && git push origin v<version>`.
4. GitHub builds the `.plasmoid`, makes the release (changes, MD5, numbered pictures, description) and opens an issue
   “KDE Store を <version> に更新” with the steps on the store's edit page. Follow it, then close it.

Do not write `8)` in the store description: the store turns it into an emoticon (it broke `…/p/2383378)` links, 2026-12-04).

---

## 日本語

半自動の公開です。GitHub がリリースと作業票（issue）を作り、KDE Store のページは人が画面で更新します。
ストアには公式のアップロードの窓口が無く、CI に画面を操作させるにはアカウントのパスワードを GitHub に預けることになるためです。

**手順**
1. コードを直す。見た目が変わった駒は、`dev/` のコンテナで `dev/sizes ../<駒> out/<駒> [設定]` を撮り、`store/sizes/` に写す。
2. `metadata.json` の `Version` を上げ、`CHANGELOG.md` に `## <版>` を書く。説明文が変わるなら `store/description.txt` も。コミットして push。
3. `git tag v<版> && git push origin v<版>`。
4. GitHub が `.plasmoid` を作ってリリース（変更点・MD5・番号付きの画像・説明文）し、「KDE Store を <版> に更新」の作業票を立てる。
   票の手順どおりにストアの編集画面で更新し、票を閉じる。

**元にするファイル**: `store/store.json`（ストアの番号・画像の順番）、`store/description.txt`（ストアに貼る説明文）、
`CHANGELOG.md`（版ごとの変更点）、`.github/workflows/release.yml`（タグで koma の共通の流れを呼ぶ）。
`tools/store-kit <リポジトリ> --check`（試験でも動く）が、そろっているかと、`CHANGELOG.md` に今の版があるかを確かめます。

説明文に `8)` と書かない（ストアが顔文字に変え、`…/p/2383378)` のリンクが壊れた。2026-12-04）。
