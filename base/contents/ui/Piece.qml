// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// 駒 1 つの入れ物。半透明の板の上に駒を載せ、並べ替え中だけ、つかんで動かす・右下で大きさを変える。
import QtQuick
import org.kde.kirigami as Kirigami
import "code/core.js" as Core

Item {
    id: piece
    required property var base
    required property string pieceId
    required property var applet
    property alias holder: holder
    property bool held: false

    function put(r) { x = r.x; y = r.y; width = r.width; height = r.height }
    function mine() { return base.items.find(t => t.id === pieceId) }

    Behavior on x { enabled: !piece.held; NumberAnimation { duration: Kirigami.Units.shortDuration } }
    Behavior on y { enabled: !piece.held; NumberAnimation { duration: Kirigami.Units.shortDuration } }

    Rectangle {
        anchors.fill: parent
        radius: 12
        color: Qt.alpha(Kirigami.Theme.backgroundColor, 0.72)
    }
    Item {
        id: holder
        anchors.fill: parent
        anchors.margins: Kirigami.Units.smallSpacing
        clip: true
    }
    // 駒が読み込めなかったら、この 1 枚だけに出す
    Text {
        anchors.centerIn: parent
        width: parent.width - 16
        visible: !holder.children.length
        wrapMode: Text.Wrap
        horizontalAlignment: Text.AlignHCenter
        color: Kirigami.Theme.negativeTextColor
        text: i18n("この駒を開けません")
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
    Rectangle {
        visible: piece.base.editing
        width: 20; height: 20; radius: 10
        anchors { right: parent.right; bottom: parent.bottom; margins: 4 }
        color: Kirigami.Theme.highlightColor
        MouseArea {
            anchors.fill: parent
            anchors.margins: -6
            cursorShape: Qt.SizeFDiagCursor
            property point from
            onPressed: mouse => { piece.held = true; from = mapToItem(piece.parent, mouse.x, mouse.y) }
            onPositionChanged: mouse => {
                const p = mapToItem(piece.parent, mouse.x, mouse.y)
                piece.width = Math.max(40, piece.width + p.x - from.x)
                piece.height = Math.max(40, piece.height + p.y - from.y)
                from = p
            }
            onReleased: {
                const t = piece.mine(), c = piece.base.cells.cell
                piece.held = false
                piece.base.change(piece.pieceId, t.col, t.row, Math.max(1, Math.round(piece.width / c)), Math.max(1, Math.round(piece.height / c)))
            }
            onCanceled: { piece.held = false; piece.base.arrange() }
        }
    }
    Rectangle {
        visible: piece.base.editing
        width: 22; height: 22; radius: 11
        anchors { right: parent.right; top: parent.top; margins: 4 }
        color: Kirigami.Theme.negativeTextColor
        Text { anchors.centerIn: parent; text: "×"; color: "white" }
        MouseArea { anchors.fill: parent; onClicked: piece.applet.internalAction("remove").trigger() }
    }
}
