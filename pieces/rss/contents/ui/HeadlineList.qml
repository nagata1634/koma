// SPDX-License-Identifier: MIT
// 見出しの一覧。入る数だけ出す（流して見るもの。溜めない）
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

Item {
    id: list
    required property var feedWidget
    required property var items
    property bool showFeed: true
    readonly property bool narrow: width < Kirigami.Units.gridUnit * 18
    readonly property real rowHeight: Kirigami.Units.gridUnit * (narrow ? 3.5 : 2.4)
    clip: true
    Column {
        anchors.fill: parent
        Repeater {
            model: list.items.slice(0, Math.max(1, Math.floor(list.height / list.rowHeight)))
            MouseArea {
                required property var modelData
                width: list.width
                height: list.rowHeight
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: list.feedWidget.open(modelData)
                Rectangle { anchors.fill: parent; radius: 4; color: Kirigami.Theme.highlightColor; opacity: parent.containsMouse ? 0.15 : 0 }
                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 4; anchors.rightMargin: 4
                    spacing: 0
                    PC.Label {
                        Layout.fillWidth: true
                        text: modelData.title
                        textFormat: Text.PlainText
                        elide: Text.ElideRight
                        wrapMode: list.narrow ? Text.Wrap : Text.NoWrap
                        maximumLineCount: list.narrow ? 2 : 1
                    }
                    PC.Label {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                        font: Kirigami.Theme.smallFont
                        opacity: 0.65
                        text: [modelData.source || (list.showFeed ? modelData.feed : ""), list.feedWidget.ago(modelData.at)].filter(x => x).join("・")
                    }
                }
            }
        }
    }
}
