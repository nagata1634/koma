// SPDX-License-Identifier: MIT
// 本物のマウスの動きで、駒を動かす・大きさを変える・消す。土台は決め方だけ本物を使う
import QtQuick
import QtTest
import "../contents/ui"
import "../contents/ui/code/core.js" as Core
import "../contents/ui/code/Arrange.js" as Arrange

Item {
    id: top_
    width: 1280; height: 720
    QtObject {
        id: board
        property var cells: Core.grid({ x: 0, y: 0, width: 1280, height: 720 })
        property bool editing: true
        property real panelOpacity: 0.7
        property var items: []
        property var made: ({})
        property int saves: 0
        function arrange() { for (const t of items) if (!made[t.id].held) made[t.id].put(Core.rect(cells, t.col, t.row, t.w, t.h, 16)) }
        function change(id, col, row, w, h) {
            const n = Arrange.change(cells, items, id, col, row, w, h)
            if (n) { items = n; saves++ }
            arrange()
        }
    }
    Component { id: piece; Piece { base: board } }
    Component {
        id: fake
        QtObject {
            property int effectiveBackgroundHints: 1
            property string pluginName: "x"
            property int removed: 0
            function internalAction(name) { const me = this; return { trigger: () => { if (name === "remove") me.removed++ } } }
        }
    }
    TestCase {
        name: "Piece"
        when: windowShown
        property var applets: ({})
        function i18n(t) { return t }
        function init() {
            for (const k in board.made) board.made[k].destroy()
            board.made = {}; board.saves = 0; board.editing = true
            board.items = [{ id: "a", col: 0, row: 0, w: 2, h: 2 }, { id: "b", col: 4, row: 0, w: 2, h: 2 }, { id: "c", col: 7, row: 2, w: 1, h: 1 }]
            for (const t of board.items) { applets[t.id] = fake.createObject(top_); board.made[t.id] = piece.createObject(top_, { pieceId: t.id, applet: applets[t.id] }) }
            board.arrange(); wait(400)
        }
        function at(id) { const t = board.items.find(t => t.id === id); return [t.col, t.row, t.w, t.h].join() }
        function dragPiece(id, x, y, dx, dy) {
            const p = board.made[id], sx = p.x, sy = p.y
            mousePress(top_, sx + x, sy + y)
            for (let i = 1; i <= 10; i++) { mouseMove(top_, sx + x + dx * i / 10, sy + y + dy * i / 10); wait(5) }
            mouseRelease(top_, sx + x + dx, sy + y + dy); wait(400)
        }
        function test_move() {
            const c = board.cells.cell
            dragPiece("a", 60, 60, c * 2 + 20, c * 2 - 15)
            compare(at("a"), "2,2,2,2"); compare(board.saves, 1)
            const r = Core.rect(board.cells, 2, 2, 2, 2, 16); fuzzyCompare(board.made.a.x, r.x, 1); fuzzyCompare(board.made.a.y, r.y, 1)
        }
        function test_outside_is_clamped() { dragPiece("a", 60, 60, 5000, 5000); compare(at("a"), [board.cells.cols - 2, board.cells.rows - 2, 2, 2].join()) }
        function test_swap() { dragPiece("a", 60, 60, board.cells.cell * 4, 0); compare(at("a"), "4,0,2,2"); compare(at("b"), "0,0,2,2") }
        function test_no_room_goes_back() { dragPiece("a", 60, 60, board.cells.cell * 3 + 2, 0); verify(["0,0,2,2", "3,0,2,2"].includes(at("a"))); const r = board.items.find(t => t.id === "a"); fuzzyCompare(board.made.a.x, Core.rect(board.cells, r.col, r.row, 2, 2, 16).x, 1) }
        function test_resize() {
            const p = board.made.a, c = board.cells.cell
            dragPiece("a", p.width - 14, p.height - 14, c, c)
            compare(at("a"), "0,0,3,3")
            dragPiece("a", board.made.a.width - 14, board.made.a.height - 14, -c * 5, -c * 5); compare(at("a"), "0,0,1,1")
        }
        function test_resize_blocked() { const p = board.made.a; dragPiece("a", p.width - 14, p.height - 14, board.cells.cell * 3, 0); compare(at("a"), "0,0,2,2"); fuzzyCompare(board.made.a.width, board.cells.cell * 2 - 16, 1) }
        function test_remove() { const p = board.made.b; mouseClick(top_, p.x + p.width - 14, p.y + 14); compare(applets.b.removed, 1); compare(applets.a.removed, 0) }
        function test_not_editing() { board.editing = false; wait(50); dragPiece("a", 60, 60, board.cells.cell * 2, 0); compare(at("a"), "0,0,2,2"); compare(board.saves, 0) }
    }
}
