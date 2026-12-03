// SPDX-License-Identifier: MIT
// 見出しの一覧。この 24 時間の分をスクロールで見られる（日時の無い記事も出す）。触らずに 1 分半たつと先頭に戻る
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
    readonly property var day: {
        const since = list.feedWidget.now.getTime() - 24 * 3600 * 1000
        return list.items.filter(i => !i.at || new Date(i.at).getTime() >= since)
    }
    property double touched: 0
    Timer { interval: 15000; repeat: true; running: true; onTriggered: if (list.touched && !flick.moving && Date.now() - list.touched > 90000) { list.touched = 0; flick.contentY = 0 } }
    Flickable {
        id: flick
        anchors.fill: parent
        contentWidth: width
        contentHeight: column.height
        boundsBehavior: Flickable.StopAtBounds
        onMovementStarted: list.touched = Date.now()
        onMovementEnded: list.touched = Date.now()
        Column {
            id: column
            width: flick.width
            Repeater {
                model: list.day.length ? list.day : list.items.slice(0, 1)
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
}
