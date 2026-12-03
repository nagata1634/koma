// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// 駒 1 つの入れ物。半透明の板の上に駒を載せ、並べ替え中だけ、つかんで動かす・左上・左下・右下の丸で大きさを変える（7 種だけ）・右上の×で外す。
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.core as PlasmaCore
import org.kde.kirigami as Kirigami
import "code/core.js" as Core

Item {
    id: piece
    required property var base
    required property string pieceId
    required property var applet
    property alias holder: holder
    property bool held: false
    readonly property real minScale: 0.4 // これより小さくすると読めない。足りない分は切れる
    readonly property bool failed: !holder.content || holder.content.errorInformation !== undefined
    readonly property alias fitScale: holder.fitScale
    // 背景は要らないと言うウィジェット（時計など）には板を敷かない
    readonly property bool plain: (applet.effectiveBackgroundHints & (PlasmaCore.Types.StandardBackground | PlasmaCore.Types.TranslucentBackground)) === 0

    function put(r) { x = r.x; y = r.y; width = r.width; height = r.height }
    /** 作者が決めた大きさ（分からなければ 0）。情報ファイルの sizes が先、次に本来の大きさ、最小の大きさ */
    function wanted() {
        const item = holder.content
        if (!item || failed) return { width: 0, height: 0 }
        const cell = base.cells.cell
        const first = String(declared()).match(/^(\d{1,2})x(\d{1,2})$/)
        if (first) return { width: first[1] * cell - 16, height: first[2] * cell - 16 }
        const full = item.fullRepresentationItem ?? item
        const pick = (pref, implicit, min) => Math.max(pref > 0 && isFinite(pref) ? pref : implicit > 0 ? implicit : 0, min > 0 ? min : 0)
        return {
            width: pick(Math.max(item.Layout.preferredWidth, full.Layout.preferredWidth), full.implicitWidth, Math.max(item.Layout.minimumWidth, full.Layout.minimumWidth)),
            height: pick(Math.max(item.Layout.preferredHeight, full.Layout.preferredHeight), full.implicitHeight, Math.max(item.Layout.minimumHeight, full.Layout.minimumHeight)),
        }
    }
    function declared() { return allowed()[0] ?? "" }
    /** 駒が使えると言った大きさ（7 種のうち。情報ファイルの X-Koma.sizes）。書いていなければ [] ＝全部 */
    function allowed() {
        try { return Core.knownSizes(applet.metaData.rawData["X-Koma"].sizes) } catch (e) { return [] }
    }
    function mine() { return base.items.find(t => t.id === pieceId) }

    Behavior on x { enabled: !piece.held; NumberAnimation { duration: Kirigami.Units.shortDuration } }
    Behavior on y { enabled: !piece.held; NumberAnimation { duration: Kirigami.Units.shortDuration } }

    Rectangle {
        anchors.fill: parent
        radius: 12
        visible: !piece.plain || piece.failed || piece.base.editing
        color: Qt.alpha(Kirigami.Theme.backgroundColor, piece.plain && !piece.failed ? 0.3 : piece.base.panelOpacity)
    }
    // どのウィジェットもマス目の大きさに入れる。それより小さくできない作りなら、中身ごと縮める
    Item {
        id: frame
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        clip: true
        visible: !piece.failed
        Item {
            id: holder
            readonly property Item content: children.length ? children[0] : null
            readonly property real needWidth: content ? Math.max(0, content.Layout.minimumWidth) : 0
            readonly property real needHeight: content ? Math.max(0, content.Layout.minimumHeight) : 0
            // 中身の最小の大きさは、置いた大きさで変わることがある。縮める割合は落ち着いてから 1 回だけ決め直す
            property real fitScale: 1
            function refit() {
                const w = needWidth > frame.width + 1 ? frame.width / needWidth : 1
                const h = needHeight > frame.height + 1 ? frame.height / needHeight : 1
                fitScale = Math.max(piece.minScale, Math.min(1, w, h))
            }
            onNeedWidthChanged: Qt.callLater(refit)
            onNeedHeightChanged: Qt.callLater(refit)
            onContentChanged: Qt.callLater(refit)
            Connections {
                target: frame
                function onWidthChanged() { Qt.callLater(holder.refit) }
                function onHeightChanged() { Qt.callLater(holder.refit) }
            }
            width: frame.width / fitScale
            height: frame.height / fitScale
            scale: fitScale
            transformOrigin: Item.TopLeft
        }
    }
    // 駒が読み込めなかったら、この 1 枚だけに出す
    Text {
        anchors.centerIn: parent
        width: parent.width - 16
        visible: piece.failed
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        color: Kirigami.Theme.negativeTextColor
        text: i18n("この駒を開けません") + "\n" + piece.applet.pluginName
    }

    MouseArea {
        anchors.fill: parent
        visible: piece.base.editing
        cursorShape: Qt.SizeAllCursor
        drag.target: piece
        drag.threshold: 4
        onPressed: piece.held = true
        onReleased: {
            const t = piece.mine()
            const to = Core.cellAt(piece.base.cells, piece.x, piece.y, t.w, t.h)
            piece.held = false
            piece.base.change(piece.pieceId, to.col, to.row, t.w, t.h)
        }
        onCanceled: { piece.held = false; piece.base.arrange() }
    }
    // 大きさを変える丸は 3 か所（左上・左下・右下）。右上は外す「×」。反対の角は動かさない
    component Grip: Rectangle {
        id: grip
        property bool atLeft: false
        property bool atTop: false
        visible: piece.base.editing
        width: 20; height: 20; radius: 10
        x: atLeft ? 4 : piece.width - width - 4
        y: atTop ? 4 : piece.height - height - 4
        color: Kirigami.Theme.highlightColor
        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: grip.atLeft === grip.atTop ? Qt.SizeFDiagCursor : Qt.SizeBDiagCursor
            property point from
            onPressed: mouse => { piece.held = true; from = mapToItem(piece.parent, mouse.x, mouse.y) }
            onPositionChanged: mouse => {
                const p = mapToItem(piece.parent, mouse.x, mouse.y), dx = p.x - from.x, dy = p.y - from.y
                if (grip.atLeft) { const w = Math.max(40, piece.width - dx); piece.x += piece.width - w; piece.width = w }
                else piece.width = Math.max(40, piece.width + dx)
                if (grip.atTop) { const h = Math.max(40, piece.height - dy); piece.y += piece.height - h; piece.height = h }
                else piece.height = Math.max(40, piece.height + dy)
                from = p
            }
            onReleased: {
                const t = piece.mine(), c = piece.base.cells.cell
                piece.held = false
                // 大きさは 7 種のうち駒が使えるものだけ。引いた大きさに一番近い種類に吸い付く
                const n = Core.nearestSize(piece.width / c, piece.height / c, piece.base.cells.cols, piece.base.cells.rows, piece.allowed())
                const col = grip.atLeft ? t.col + t.w - n.w : t.col
                const row = grip.atTop ? t.row + t.h - n.h : t.row
                piece.base.change(piece.pieceId, Math.max(0, col), Math.max(0, row), n.w, n.h)
            }
            onCanceled: { piece.held = false; piece.base.arrange() }
        }
    }
    Grip { atLeft: true; atTop: true }
    Grip { atLeft: true; atTop: false }
    Grip { atLeft: false; atTop: false }
    Rectangle {
        visible: piece.base.editing
        width: 22; height: 22; radius: 11
        anchors { right: parent.right; top: parent.top; margins: 4 }
        color: Kirigami.Theme.negativeTextColor
        Text { anchors.centerIn: parent; text: "×"; color: "white" }
        MouseArea { anchors.fill: parent; onClicked: piece.applet.internalAction("remove").trigger() }
    }
}
