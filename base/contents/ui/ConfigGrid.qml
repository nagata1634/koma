// SPDX-License-Identifier: MIT
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_gap: gap.value
    property alias cfg_opacity: opacity.value
    Kirigami.FormLayout {
        QQC2.SpinBox { id: gap; Kirigami.FormData.label: i18n("駒のすき間:"); from: 0; to: 48; stepSize: 4 }
        QQC2.Slider { id: opacity; Kirigami.FormData.label: i18n("板の濃さ:"); from: 0; to: 100; stepSize: 5 }
    }
}
