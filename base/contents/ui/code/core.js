.pragma library
// base/build.sh が作る。直すのは core/
// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// マス目の計算だけ。画面・窓・ウィジェットのことは知らない。入れ物は {x, y, width, height}。
// 端数は最初に捨てる（KWin は 1969.23、Plasma は 1969 と答えるため）。

function area(a) {
    return { x: Math.floor(a.x), y: Math.floor(a.y), width: Math.floor(a.width), height: Math.floor(a.height) };
}

/** 1 マスの大きさと列・行の数。112〜152 のうち余りが一番少ないもの（同じなら 128 に近い方）。狭すぎれば null */
function grid(box) {
    var a = area(box), best = null;
    for (var c = 112; c <= 152; c += 8) {
        var cols = Math.floor(a.width / c), rows = Math.floor(a.height / c);
        if (cols < 2 || rows < 1) continue;
        var score = 1 - cols * rows * c * c / (a.width * a.height) + Math.abs(c - 128) / 2000;
        if (!best || score < best.score - 1e-9) best = { score: score, cell: c, cols: cols, rows: rows };
    }
    if (!best) return null;
    return {
        cell: best.cell, cols: best.cols, rows: best.rows,
        x: a.x + Math.floor((a.width - best.cols * best.cell) / 2),
        y: a.y + Math.floor((a.height - best.rows * best.cell) / 2)
    };
}

/** マスの場所（左上の列・行と、何マスか）→ 画面上の四角。gap は内側に空けるすき間 */
function rect(g, col, row, w, h, gap) {
    var p = (gap || 0) / 2;
    return { x: g.x + col * g.cell + p, y: g.y + row * g.cell + p, width: w * g.cell - 2 * p, height: h * g.cell - 2 * p };
}

/** 画面上の点 → 一番近いマス（はみ出さないように寄せる） */
function cellAt(g, x, y, w, h) {
    function fit(v, max) { return Math.max(0, Math.min(Math.max(0, max), v)); }
    return { col: fit(Math.round((x - g.x) / g.cell), g.cols - w), row: fit(Math.round((y - g.y) / g.cell), g.rows - h) };
}

/** [{col,row,w,h}] の中に置けるか */
function free(g, items, col, row, w, h) {
    if (col < 0 || row < 0 || col + w > g.cols || row + h > g.rows) return false;
    return !items.some(function (i) { return col < i.col + i.w && i.col < col + w && row < i.row + i.h && i.row < row + h; });
}

/** 左上から順に、最初に空いている場所（無ければ null） */
function firstFree(g, items, w, h) {
    for (var row = 0; row + h <= g.rows; row++)
        for (var col = 0; col + w <= g.cols; col++)
            if (free(g, items, col, row, w, h)) return { col: col, row: row };
    return null;
}
// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// 置き場の記録。1 枚の画面ぶん = {cols, rows, items: [{id, col, row, w, h}]}。画素は持たない。大きさの名前も持たない。

/** 文字から読む。壊れていれば null（呼ぶ側は前の控えを使う。空で上書きしない） */
function readLayout(text) {
    var d;
    try { d = JSON.parse(text); } catch (e) { return null; }
    if (!d || d.version !== 1 || !d.screens || typeof d.screens !== "object" || Array.isArray(d.screens)) return null;
    var out = {}, int = function (v, min) { return typeof v === "number" && v === Math.floor(v) && v >= min && v < 1000; };
    for (var name in d.screens) {
        var s = d.screens[name];
        if (!s || !int(s.cols, 1) || !int(s.rows, 1) || !Array.isArray(s.items)) return null;
        for (var i = 0; i < s.items.length; i++) {
            var t = s.items[i];
            if (!t || typeof t.id !== "string" || !t.id || !int(t.col, 0) || !int(t.row, 0) || !int(t.w, 1) || !int(t.h, 1)) return null;
        }
        out[name] = { cols: s.cols, rows: s.rows, items: s.items.map(function (t) { return { id: t.id, col: t.col, row: t.row, w: t.w, h: t.h }; }) };
    }
    return out;
}

function writeLayout(screens) {
    return JSON.stringify({ version: 1, screens: screens });
}

/** 別のマス目へ引き継ぐ。入る物はそのままの場所、ほかは大きい順に左上の空きへ。入らない物は out に返す（消さない） */
function carry(items, g) {
    var kept = [], rest = [], out = [];
    items.forEach(function (t) { (free(g, kept, t.col, t.row, t.w, t.h) ? kept : rest).push(t); });
    rest.sort(function (a, b) { return b.w * b.h - a.w * a.h; }).forEach(function (t) {
        var p = firstFree(g, kept, t.w, t.h);
        if (p) kept.push({ id: t.id, col: p.col, row: p.row, w: t.w, h: t.h });
        else out.push(t);
    });
    return { items: kept, out: out };
}
