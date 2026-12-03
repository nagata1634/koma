// SPDX-FileCopyrightText: 2026 nagata1634
// SPDX-License-Identifier: MIT
// 見出しの駒。新しい順に流すだけ（既読・通知・本文の保存は無い）。押すと元の記事をブラウザで開く
// 最小=最新の 1 つ / 横長・縦長=一覧 / 大=配信ごと。上の端に配信の名前
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.plasma.plasma5support as P5Support
import org.kde.kirigami as Kirigami
import "code/core.js" as Core

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    property var groups: [] // [{name, items, stale?, error?}]
    property bool loaded: false
    property var now: new Date()
    readonly property var feeds: { try { return JSON.parse(Plasmoid.configuration.feeds) } catch (e) { return [] } }
    readonly property var all: {
        const seen = {}, out = []
        for (const g of groups) for (const i of g.items) if (!seen[i.link] && !seen[i.title]) {
            seen[i.link] = seen[i.title] = true
            out.push(Object.assign({ feed: g.name }, i))
        }
        return out.sort((a, b) => (b.at ?? "") < (a.at ?? "") ? -1 : 1)
    }
    readonly property string problem: {
        const bad = groups.filter(g => g.error).map(g => g.name)
        return bad.length ? i18n("読めません: %1", bad.join("、")) : ""
    }
    onFeedsChanged: refresh()

    // 引数は encodeURIComponent して、シェルの特別な文字を残さない
    function refresh() {
        now = new Date()
        if (!feeds.length) { groups = []; return }
        const program = Qt.resolvedUrl("../bin/rss.py").toString().replace("file://", "")
        runner.connectSource("python3 -B '" + program.replace(/'/g, "'\\''") + "' '" + encodeURIComponent(JSON.stringify(feeds)).replace(/'/g, "%27") + "'")
    }
    P5Support.DataSource {
        id: runner
        engine: "executable"
        onNewData: (source, result) => {
            disconnectSource(source)
            try { root.groups = JSON.parse(result.stdout); root.loaded = true } catch (e) {}
        }
    }
    Timer { interval: 10 * 60 * 1000; running: true; repeat: true; onTriggered: root.refresh() }
    Component.onCompleted: refresh()

    function ago(at) {
        if (!at) return ""
        const min = Math.max(0, Math.round((now - new Date(at)) / 60000))
        return min < 60 ? i18n("%1分前", min) : min < 1440 ? i18n("%1時間前", Math.floor(min / 60)) : i18n("%1日前", Math.floor(min / 1440))
    }
    function open(item) { if (/^https?:\/\//.test(item.link)) Qt.openUrlExternally(item.link) }

    fullRepresentation: Item {
        id: full
        readonly property real gu: Kirigami.Units.gridUnit
        Layout.preferredWidth: gu * 24
        Layout.preferredHeight: gu * 12
        Layout.minimumWidth: gu * 6
        Layout.minimumHeight: gu * 3
        // 大きさは 6 種（最小は無し）。小=最新の 1 件 / 中・横長・縦長=一覧 / 大・最大=配信ごと（配信が 1 つなら一覧）
        readonly property string size: Core.sizeName(width, height)
        readonly property bool tiny: size === "small" || size === "tiny"
        readonly property bool big: (size === "large" || size === "huge") && root.groups.length > 1
        // 上の端に配信の名前（設定で付けた名前）。何の見出しか分かるように。配信ごとに出す「大」では各列の上に出る
        readonly property string heading: root.feeds.map(f => f.name).filter(n => n).join("・")
        readonly property real headingSpace: title.visible ? title.height + Kirigami.Units.smallSpacing : 0
        PC.Label {
            id: title
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: Kirigami.Units.smallSpacing * 2 }
            visible: !full.big && full.heading !== "" && full.height >= full.gu * 4
            text: full.heading
            textFormat: Text.PlainText
            elide: Text.ElideRight
            font.weight: Font.Bold
            color: Kirigami.Theme.highlightColor
        }

        ColumnLayout {
            anchors.centerIn: parent
            width: parent.width - 16
            visible: root.all.length === 0
            PC.Label {
                Layout.fillWidth: true
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                text: !root.feeds.length ? i18n("設定で配信（RSS）のアドレスを足してください") : root.problem ? root.problem + "\n" + i18n("10分ごとに試し直します") : (root.loaded ? i18n("この24時間の見出しはありません") : i18n("読んでいます"))
            }
            PC.Button {
                Layout.alignment: Qt.AlignHCenter
                visible: !root.feeds.length
                icon.name: "configure"
                text: i18n("設定を開く")
                onClicked: Plasmoid.internalAction("configure").trigger()
            }
        }
        // 最小: 最新の 1 つ
        MouseArea {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing * 2
            anchors.topMargin: Kirigami.Units.smallSpacing * 2 + full.headingSpace
            visible: full.tiny && root.all.length > 0
            cursorShape: Qt.PointingHandCursor
            onClicked: root.open(root.all[0])
            ColumnLayout {
                anchors.fill: parent
                spacing: 0
                PC.Label {
                    Layout.fillWidth: true; Layout.fillHeight: true
                    text: root.all[0]?.title ?? ""
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap; elide: Text.ElideRight; maximumLineCount: 3
                    font.weight: Font.DemiBold
                    verticalAlignment: Text.AlignVCenter
                }
                PC.Label {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    font: Kirigami.Theme.smallFont
                    opacity: 0.7
                    text: root.all.length ? [root.all[0].source || root.all[0].feed, root.ago(root.all[0].at)].filter(x => x).join("・") : ""
                }
            }
        }
        // 横長・縦長: 新しい順の一覧
        HeadlineList {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing * 2
            anchors.topMargin: Kirigami.Units.smallSpacing * 2 + full.headingSpace
            visible: !full.tiny && !full.big && root.all.length > 0
            feedWidget: root
            items: root.all
        }
        // 大: 配信ごと
        GridLayout {
            anchors.fill: parent
            anchors.margins: Kirigami.Units.smallSpacing * 2
            visible: full.big && root.all.length > 0
            columns: full.width >= full.gu * 36 ? Math.min(3, root.groups.length) : root.groups.length > 2 && full.width >= full.gu * 24 ? 2 : 1
            columnSpacing: Kirigami.Units.largeSpacing * 2
            rowSpacing: Kirigami.Units.largeSpacing
            Repeater {
                model: full.big ? root.groups.filter(g => g.items.length) : []
                ColumnLayout {
                    required property var modelData
                    Layout.fillWidth: true; Layout.fillHeight: true
                    Layout.preferredWidth: 1; Layout.preferredHeight: 1
                    spacing: 2
                    PC.Label {
                        Layout.fillWidth: true
                        elide: Text.ElideRight
                        text: modelData.name + (modelData.stale ? "（" + i18n("%1分前の控え", modelData.stale) + "）" : "")
                        font.weight: Font.Bold
                        color: Kirigami.Theme.highlightColor
                    }
                    HeadlineList { Layout.fillWidth: true; Layout.fillHeight: true; feedWidget: root; items: modelData.items; showFeed: false }
                }
            }
        }
    }
}
