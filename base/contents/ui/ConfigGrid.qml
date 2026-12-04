// SPDX-License-Identifier: MIT
import QtQuick.Layouts
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_gap: gap.value
    property alias cfg_opacity: opacity.value
    property alias cfg_bottomReserve: reserve.value
    Kirigami.FormLayout {
        QQC2.SpinBox { id: gap; Kirigami.FormData.label: i18n("駒のすき間:"); from: 0; to: 48; stepSize: 4 }
        QQC2.Slider { id: opacity; Kirigami.FormData.label: i18n("板の濃さ:"); from: 0; to: 100; stepSize: 5 }
        QQC2.SpinBox { id: reserve; Kirigami.FormData.label: i18n("下に空けておく高さ:"); from: 0; to: 400; stepSize: 8 }
        QQC2.Label {
            text: i18n("0 ならパネルに合わせます。大きさを変えるドックを使うときは、いちばん大きくしたときの高さにすると、駒が動きません")
            wrapMode: Text.Wrap
            Layout.maximumWidth: Kirigami.Units.gridUnit * 20
            opacity: 0.7
        }
    }
}
