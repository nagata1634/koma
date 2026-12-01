.pragma library
.import "core.js" as Core
// SPDX-License-Identifier: MIT
// 駒を動かしたときの並びの決め方。空いていればそこへ。1 つの駒の上なら入れ替え。それ以外は動かさない（null）。

function change(cells, items, id, col, row, w, h) {
    const me = items.find(t => t.id === id)
    if (!me || w < 1 || h < 1 || col < 0 || row < 0 || col + w > cells.cols || row + h > cells.rows) return null
    const others = items.filter(t => t.id !== id)
    const moved = { id: id, col: col, row: row, w: w, h: h }
    const hit = others.filter(t => col < t.col + t.w && t.col < col + w && row < t.row + t.h && t.row < row + h)
    if (!hit.length) return others.concat([moved])
    // 大きさを変えたときは入れ替えない
    if (hit.length > 1 || w !== me.w || h !== me.h) return null
    const rest = others.filter(t => t !== hit[0])
    const back = { id: hit[0].id, col: me.col, row: me.row, w: hit[0].w, h: hit[0].h }
    if (!Core.free(cells, rest.concat([moved]), back.col, back.row, back.w, back.h)) return null
    return rest.concat([moved, back])
}
