.pragma library
// base/build.sh が作る。直すのは core/
// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// マス目の計算だけ。画面・窓・ウィジェットのことは知らない。入れ物は {x, y, width, height}。
// 端数は最初に捨てる（KWin は 1969.23、Plasma は 1969 と答えるため）。

function area(a) {
    return { x: Math.floor(a.x), y: Math.floor(a.y), width: Math.floor(a.width), height: Math.floor(a.height) };
}

/**
 * 画面ごとに決めた列・行の数。書き方は「1108x1969=9x16, 1969x1108=16x8」（画面全体の大きさ=列x行）。
 * 大きさは 3 まで違っても同じ画面とみなす（倍率 1.3 だと 1107.69 を 1107 とも 1108 とも答えるため）。合う物が無ければ null
 */
function fixedOf(spec, width, height) {
    var found = null;
    String(spec || "").split(",").forEach(function (item) {
        var m = /^\s*(\d+)x(\d+)\s*=\s*(\d+)x(\d+)\s*$/.exec(item);
        if (!m || found) return;
        if (Math.abs(Number(m[1]) - width) <= 3 && Math.abs(Number(m[2]) - height) <= 3)
            found = { cols: Number(m[3]), rows: Number(m[4]) };
    });
    return found && found.cols >= 2 && found.rows >= 1 && found.cols < 100 && found.rows < 100 ? found : null;
}

/** 偶数に切り下げる。駒は 1x1 以外すべて偶数の大きさなので、列・行を偶数にすると 2 マス単位で端まできっちり埋まる（2026-12-04 本人） */
function even(n) {
    return n - n % 2;
}

/**
 * 1 マスの大きさと列・行の数。列・行は必ず偶数（決めた数が奇数でも偶数に切り下げて使う）。
 * 数が決めてあれば（fixed）それに従う。無ければ 112〜152 のうち余りが一番少ないもの（同じなら 128 に近い方）。狭すぎれば null
 */
function grid(box, fixed) {
    var a = area(box), best = null;
    var fc = fixed ? Math.max(2, even(fixed.cols)) : 0, fr = fixed ? Math.max(2, even(fixed.rows)) : 0;
    var size = fixed ? Math.floor(Math.min(a.width / fc, a.height / fr)) : 0;
    if (size >= 48) best = { cell: size, cols: fc, rows: fr };
    // 決めた数が無い（または狭すぎて 1 マスが 48 未満）ときだけ自動で選ぶ
    for (var c = 112; c <= 152 && !(size >= 48); c += 8) {
        var cols = even(Math.floor(a.width / c)), rows = even(Math.floor(a.height / c));
        if (cols < 2 || rows < 2) continue;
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

/** 駒の大きさは 7 種だけ（自由な大きさは認めない。崩れを減らすため。2026-12-02 本人） */
var SIZES = [
    { name: "tiny", w: 1, h: 1 },
    { name: "small", w: 2, h: 2 },
    { name: "medium", w: 4, h: 2 },
    { name: "large", w: 4, h: 4 },
    { name: "wide", w: 6, h: 2 },
    { name: "tall", w: 2, h: 4 },
    { name: "huge", w: 6, h: 4 }
];

/**
 * w×h マスに一番近い種類。画面に入り、駒が使えると言った大きさ（allowed: ["4x2", …]。無ければ全部）だけから選ぶ。
 * 同じ近さなら小さい方。選べるものが無ければ、画面に入る一番小さい種類
 */
function nearestSize(w, h, cols, rows, allowed) {
    var ok = function (s) { return !allowed || !allowed.length || allowed.indexOf(s.w + "x" + s.h) >= 0; };
    var best = null;
    SIZES.forEach(function (s) {
        if (s.w > cols || s.h > rows || !ok(s)) return;
        var d = Math.abs(s.w - w) + Math.abs(s.h - h), area = s.w * s.h;
        if (!best || d < best.d || (d === best.d && area < best.area)) best = { name: s.name, w: s.w, h: s.h, d: d, area: area };
    });
    if (best) return { name: best.name, w: best.w, h: best.h };
    return allowed && allowed.length ? nearestSize(w, h, cols, rows, null) : { name: "tiny", w: 1, h: 1 };
}

/** 7 種の名前に当たる "WxH" だけを残す（駒の情報ファイルの X-Koma.sizes を読むとき） */
function knownSizes(list) {
    return (list || []).filter(function (x) { return SIZES.some(function (s) { return s.w + "x" + s.h === x; }); });
}

/** 駒の中から、自分の箱の大きさ（px）でどの種類か見分ける。縦横の比と、正方形なら広さで */
function sizeName(width, height) {
    if (!(width > 0 && height > 0)) return "small";
    var r = width / height;
    if (r >= 2.6) return "wide";
    if (r >= 1.8) return "medium";
    if (r >= 1.25) return "huge";
    if (r <= 0.75) return "tall";
    var m = Math.min(width, height);
    return m < 165 ? "tiny" : m < 350 ? "small" : "large";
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

/**
 * 並べ直した形を、列の数が同じで全部が入る別の形にも写す（起動のたびに行の数が 1 つずれても、
 * 前の並びが残る。2026-12-02 縦画面で 9x16 で並べた物が、再起動後の 9x15 で古い並びに戻った）
 */
function share(screens, shape, cols, rows, items) {
    var out = {};
    for (var name in screens) out[name] = screens[name];
    out[shape] = { cols: cols, rows: rows, items: items };
    for (var other in out) {
        var s = out[other];
        if (other === shape || s.cols !== cols) continue;
        if (items.every(function (t) { return t.row + t.h <= s.rows; }))
            out[other] = { cols: s.cols, rows: s.rows, items: items.map(function (t) { return { id: t.id, col: t.col, row: t.row, w: t.w, h: t.h }; }) };
    }
    return out;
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
