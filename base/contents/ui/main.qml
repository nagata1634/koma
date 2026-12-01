// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// 土台: マス目に駒を並べる。計算は core、置き場は設定に記録する。駒には何も伝えない（大きさだけが決まる）。
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "code/core.js" as Core
import "code/Arrange.js" as Arrange

ContainmentItem {
    id: root

    readonly property rect work: availableScreenRect
    readonly property var cells: work.width > 0 ? Core.grid({ x: work.x, y: work.y, width: work.width, height: work.height }) : null
    readonly property string shape: cells ? cells.cols + "x" + cells.rows : ""
    readonly property bool editing: Plasmoid.containment.corona?.editMode ?? false
    readonly property real panelOpacity: Plasmoid.configuration.opacity / 100
    property bool ready: false
    Connections {
        target: Plasmoid.configuration
        function onValueChanged(key) { if (key === "gap") root.arrange() }
    }
    property var items: []    // いまの並び [{id, col, row, w, h}]
    property var waiting: []  // 入りきらない駒（消さずに隠しておく）
    property var absent: []   // 記録にあるが今は開かれていない駒（外れたウィジェットが戻ったときのため、置き場を残す）
    property var fresh: []    // 足したばかりで、まだ置いていない駒
    property var pieces: ({}) // id → Piece
    property string broken: "" // 読めなかった記録があるとき

    function piecesIds() { return Object.keys(pieces) }

    /** 設定から読む。壊れていれば控え。どちらも読めないなら空だが、書き込みはしない */
    function screens() {
        const text = Plasmoid.configuration.layout
        if (!text) return {}
        const now = Core.readLayout(text)
        if (now) { broken = ""; return now }
        const before = Core.readLayout(Plasmoid.configuration.layoutBackup)
        broken = before ? "記録が壊れていたので、前の控えで並べました" : "記録が読めません。並びは保存しません"
        return before || null
    }
    function load() {
        if (!cells || !ready) return
        const all = screens() || {}
        let known = all[shape]?.items
        let stored = known
        if (!known) {
            // このマス目は初めて。一番新しい別の形から引き継ぐ
            const other = Object.keys(all).pop()
            known = other ? all[other].items : []
        }
        const ids = piecesIds()
        const result = Core.carry(known.filter(t => ids.includes(t.id)), cells)
        absent = known.filter(t => !ids.includes(t.id))
        items = result.items
        waiting = result.out
        arrange()
        // 記録に無い駒は、中身の大きさが決まるのを少し待ってから置く
        fresh = ids.filter(id => !items.some(t => t.id === id) && !waiting.some(t => t.id === id))
        // 広い所で開いてから測る（狭いと、アイコンだけの見た目になって大きさが分からない）
        for (const id of fresh) pieces[id].put({ x: work.x, y: work.y, width: 6 * cells.cell, height: 6 * cells.cell })
        if (fresh.length) settle.restart()
    }
    /** 中身の大きさから、ちょうどよいマス数を決める。分からなければ 2×2 */
    function cellsFor(id) {
        const want = pieces[id].wanted()
        const gap = Plasmoid.configuration.gap
        // 少し足りないだけなら、縮めて収める方がすき間ができない（4 分の 1 マスまで）
        const count = (size, limit) => size > 0 ? Math.max(1, Math.min(limit, Math.ceil((size + gap) / cells.cell - 0.25))) : Math.min(2, limit)
        return { w: count(want.width, Math.min(6, cells.cols)), h: count(want.height, Math.min(6, cells.rows)) }
    }
    function placeFresh() {
        for (const id of fresh) {
            if (!pieces[id]) continue
            const n = cellsFor(id)
            add(id, n.w, n.h)
        }
        fresh = []
        arrange()
        save()
    }
    Timer { id: settle; interval: 900; onTriggered: root.placeFresh() }
    function add(id, w, h) {
        // 空きに入らなければ小さくしてみる。それでも無ければ隠しておく
        const sizes = [[w, h], [Math.min(w, 2), Math.min(h, 2)], [Math.min(w, 2), 1], [1, 1]]
        for (const [sw, sh] of sizes) {
            const p = Core.firstFree(cells, items, sw, sh)
            if (p) {
                items = items.concat([{ id: id, col: p.col, row: p.row, w: sw, h: sh }])
                return
            }
        }
        waiting = waiting.concat([{ id: id, col: 0, row: 0, w: w, h: h }])
    }
    function arrange() {
        for (const id of piecesIds()) {
            const t = items.find(t => t.id === id)
            const piece = pieces[id]
            piece.visible = !!t
            if (t && !piece.held) piece.put(Core.rect(cells, t.col, t.row, t.w, t.h, Plasmoid.configuration.gap))
        }
    }
    function save() {
        const all = screens()
        if (!all || !cells) return // 読めない記録を空で上書きしない
        const text = Core.writeLayout(Object.assign({}, all, { [shape]: { cols: cells.cols, rows: cells.rows, items: items.concat(waiting, absent) } }))
        if (text === Plasmoid.configuration.layout) return
        if (Core.readLayout(Plasmoid.configuration.layout)) Plasmoid.configuration.layoutBackup = Plasmoid.configuration.layout
        Plasmoid.configuration.layout = text
    }
    /** 動かす・大きさを変える。決め方は Arrange.js（置けなければ null で、元へ戻る） */
    function change(id, col, row, w, h) {
        const next = Arrange.change(cells, items, id, col, row, w, h)
        if (next) {
            items = next
            save()
        }
        arrange()
    }

    function addApplet(applet) {
        const id = String(applet.id)
        if (pieces[id]) return
        const piece = pieceComponent.createObject(layer, { pieceId: id, applet: applet })
        pieces = Object.assign({}, pieces, { [id]: piece })
        const item = root.itemFor(applet)
        if (item) {
            item.parent = piece.holder
            item.anchors.fill = piece.holder
            item.visible = true
        }
        if (ready) load()
    }
    function removeApplet(applet) {
        const id = String(applet.id)
        const rest = Object.assign({}, pieces)
        rest[id]?.destroy()
        delete rest[id]
        pieces = rest
        items = items.filter(t => t.id !== id)
        fresh = fresh.filter(i => i !== id)
        waiting = waiting.filter(t => t.id !== id)
        absent = absent.filter(t => t.id !== id)
        save()
    }

    onCellsChanged: load()
    Component.onCompleted: {
        for (const applet of Plasmoid.applets) addApplet(applet)
        ready = true
        load()
    }
    Connections {
        target: Plasmoid
        function onAppletAdded(applet) { root.addApplet(applet) }
        function onAppletRemoved(applet) { root.removeApplet(applet) }
    }
    DropArea {
        anchors.fill: parent
        onDropped: drop => root.processMimeData(drop, drop.x, drop.y)
    }

    // 並べ替え中だけ、マス目を見せる
    Repeater {
        model: root.editing && root.cells ? root.cells.cols * root.cells.rows : 0
        Rectangle {
            required property int index
            readonly property var r: Core.rect(root.cells, index % root.cells.cols, Math.floor(index / root.cells.cols), 1, 1, Plasmoid.configuration.gap)
            x: r.x; y: r.y; width: r.width; height: r.height
            radius: Kirigami.Units.cornerRadius
            color: Qt.alpha(Kirigami.Theme.textColor, 0.08)
            border.color: Qt.alpha(Kirigami.Theme.textColor, 0.25)
        }
    }
    Item {
        id: layer
        anchors.fill: parent
    }
    // 知らせ（駒に重ならないよう、上に板を敷いて出す）
    Rectangle {
        visible: note.text !== ""
        z: 1
        x: root.work.x + (root.work.width - width) / 2
        y: root.work.y + 8
        width: note.implicitWidth + 24
        height: note.implicitHeight + 12
        radius: height / 2
        color: Kirigami.Theme.backgroundColor
        border.color: Kirigami.Theme.negativeTextColor
        Text {
            id: note
            anchors.centerIn: parent
            text: root.broken || (root.waiting.length && root.editing ? i18n("入りきらない駒 %1 個", root.waiting.length) : "")
            color: Kirigami.Theme.negativeTextColor
        }
    }
    Component {
        id: pieceComponent
        Piece { base: root }
    }
}
