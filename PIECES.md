# 駒の約束（版 1）

1. 情報ファイル（metadata.json）に、向いている大きさを書く。1 つだけでもよい: `"X-Koma": { "version": 1, "sizes": ["2x1", "4x2"] }`
2. 中身は、自分の縦横から出し方を決める
3. 大きさごとに、主役を 1 つ決める
4. 色と文字は Plasma のテーマから取る
5. 土台がなくても、普通のウィジェットとして動く

足したときは、`sizes` の最初の大きさで置かれる（書いていなければ、ウィジェットが決めた大きさ `Layout.preferredWidth/Height` から土台が決める）。

書いていない大きさに置かれることもある。そのときも壊れないようにする。約束はこれだけ。

## 迷ったときの参考

決まりではありません。どこに置くか迷ったら、Linux に元からあるやり方が使えます。

| こと | 合わせる先 |
|---|---|
| 設定・控え・データの置き場 | XDG Base Directory（`$XDG_CONFIG_HOME`・`$XDG_CACHE_HOME`・`$XDG_DATA_HOME`）。Plasma のウィジェットの設定は KConfig |
| パスワードや鍵 | Secret Service（KWallet・GNOME キーリング）。設定ファイルに書かない |
| 現在地 | デスクトップの位置情報の許可（GeoClue / xdg-desktop-portal）。外へ送るときは丸める |
| 通知・外部リンク | デスクトップ通知、`xdg-open` |
| 部品の名前 | 逆ドメイン（`io.github.<名前>.<駒>`） |
| 翻訳 | gettext（`.po`）。元の言葉は何語でもよい |
| 許諾の書き方 | SPDX（`SPDX-License-Identifier: MIT`）を各ファイルの先頭に |
| 入れる場所 | 利用者の場所（`kpackagetool6`）だけ。`/etc`・`/usr`・管理者の権限を使わない |
| 大きさ | 1 つのことを、小さく |

許諾: この文書とひな形は MIT。
