// GoldenGate: KDE's own MenuItem with a solid rounded highlight and a plain tick.
// Only public properties are set, so everything else (mnemonics, shortcuts, layout) follows the installed
// qqc2-desktop-style.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.desktop as Desktop
import org.kde.kirigami as Kirigami

Desktop.MenuItem {
    id: control

    // the text colour of the menu this item sits in, whatever colour set that uses
    readonly property color menuTextColor: parent ? parent.Kirigami.Theme.textColor : palette.windowText

    // 24 px as in macOS, taller only when the content needs it
    implicitHeight: visible ? Math.max(24, implicitContentHeight + topPadding + bottomPadding,
                                       implicitIndicatorHeight + topPadding + bottomPadding) : 0
    topPadding: Kirigami.Settings.hasTransientTouchInput ? 8 : 2
    bottomPadding: topPadding
    horizontalPadding: 7

    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.View
    Kirigami.Theme.textColor: highlighted ? palette.highlightedText : menuTextColor

    Binding {
        target: control.contentItem
        property: "opacity"
        value: control.enabled ? 1 : 0.45
    }

    background: Rectangle {
        implicitWidth: Kirigami.Units.gridUnit * 8
        radius: 7
        color: control.highlighted || control.down ? Kirigami.Theme.highlightColor : "transparent"
    }

    // A tick when the item is on, nothing when it is off. Two rounded bars, so no extra Qt module is needed.
    indicator: Item {
        implicitWidth: 16
        implicitHeight: 16
        x: control.mirrored ? control.width - width - control.rightPadding : control.leftPadding
        y: control.topPadding + (control.availableHeight - height) / 2
        visible: control.checkable

        Repeater {
            model: control.checked ? [[4.25, 8.5, 6.9, 12], [6.9, 12, 11.75, 4.5]] : []

            Rectangle {
                required property var modelData
                readonly property real dx: modelData[2] - modelData[0]
                readonly property real dy: modelData[3] - modelData[1]

                x: modelData[0] - height / 2
                y: modelData[1] - height / 2
                width: Math.sqrt(dx * dx + dy * dy) + height
                height: 1.8
                radius: height / 2
                antialiasing: true
                color: control.Kirigami.Theme.textColor
                transform: Rotation {
                    origin.x: 0.9
                    origin.y: 0.9
                    angle: Math.atan2(dy, dx) * 180 / Math.PI
                }
            }
        }
    }
}
