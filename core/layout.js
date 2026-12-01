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
