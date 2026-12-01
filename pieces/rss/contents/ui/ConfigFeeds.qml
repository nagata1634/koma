// SPDX-License-Identifier: MIT
import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: page
    property string cfg_feeds
    readonly property var feeds: { try { return JSON.parse(cfg_feeds) } catch (e) { return [] } }
    function save(list) { cfg_feeds = JSON.stringify(list) }
    ColumnLayout {
        QQC2.Label { Layout.fillWidth: true; wrapMode: Text.Wrap; text: i18n("RSS・Atom のアドレス（https）を足します。配信元の利用条件は、それぞれの場所で確かめてください。") }
        Repeater {
            model: page.feeds
            RowLayout {
                required property var modelData
                required property int index
                QQC2.Label { text: modelData.name; Layout.preferredWidth: Kirigami.Units.gridUnit * 8; elide: Text.ElideRight }
                QQC2.Label { text: modelData.url; Layout.fillWidth: true; elide: Text.ElideMiddle; opacity: 0.7 }
                QQC2.Button { icon.name: "go-up"; enabled: index > 0; onClicked: { const l = page.feeds.slice(); l.splice(index - 1, 0, l.splice(index, 1)[0]); page.save(l) } }
                QQC2.Button { icon.name: "list-remove"; onClicked: page.save(page.feeds.filter((f, i) => i !== index)) }
            }
        }
        RowLayout {
            QQC2.TextField { id: name; placeholderText: i18n("名前"); Layout.preferredWidth: Kirigami.Units.gridUnit * 8 }
            QQC2.TextField { id: url; placeholderText: "https://"; Layout.fillWidth: true; inputMethodHints: Qt.ImhUrlCharactersOnly; onAccepted: add.clicked() }
            QQC2.Button {
                id: add
                text: i18n("足す")
                enabled: /^https:\/\/[^\s"'<>]+$/.test(url.text.trim()) && page.feeds.length < 12
                onClicked: if (enabled) {
                    const u = url.text.trim()
                    page.save(page.feeds.filter(f => f.url !== u).concat([{ name: name.text.trim() || u.split("/")[2], url: u }]))
                    name.clear(); url.clear()
                }
            }
        }
    }
}
