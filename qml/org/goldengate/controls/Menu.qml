// GoldenGate: KDE's own Menu with a rounder, macOS-style surface and GoldenGate's items.
// Only public properties are set, so everything else follows the installed qqc2-desktop-style.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.desktop as Desktop
import org.kde.kirigami as Kirigami

Desktop.Menu {
    id: control

    horizontalPadding: 5
    verticalPadding: 5
    delegate: MenuItem {}

    background: Kirigami.ShadowedRectangle {
        radius: 12
        implicitWidth: Kirigami.Units.gridUnit * 8
        color: Kirigami.Theme.backgroundColor
        border.color: Kirigami.ColorUtils.linearInterpolation(Kirigami.Theme.backgroundColor, Kirigami.Theme.textColor,
                                                              Kirigami.Theme.frameContrast ?? 0.2)
        border.width: 1
        shadow.yOffset: 4
        shadow.color: Qt.rgba(0, 0, 0, 0.3)
        shadow.size: 14
    }
}
