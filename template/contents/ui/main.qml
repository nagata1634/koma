// SPDX-License-Identifier: MIT
// 駒の最小の形。大きさは自分の縦横から見るだけ。土台がなくても普通のウィジェットとして動く。
import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation

    property date now: new Date()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    fullRepresentation: Item {
        // 小さいときの主役は時刻。広ければ日付も出す
        readonly property bool roomy: height >= Kirigami.Units.gridUnit * 8

        Column {
            anchors.centerIn: parent
            width: parent.width
            PC.Label {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatTime(root.now, "HH:mm")
                font.pixelSize: Math.max(12, Math.min(root.height / 2, root.width / 4))
                fontSizeMode: Text.HorizontalFit
            }
            PC.Label {
                width: parent.width
                visible: parent.parent.roomy
                horizontalAlignment: Text.AlignHCenter
                text: Qt.formatDate(root.now, Qt.locale(), Locale.LongFormat)
                font.pixelSize: Math.max(Kirigami.Theme.defaultFont.pixelSize, Math.min(root.height / 14, root.width / 18))
                elide: Text.ElideRight
            }
        }
    }
}
