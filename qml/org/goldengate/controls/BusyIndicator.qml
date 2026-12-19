// One spinner everywhere: eight spokes that step round once a second, as in the GoldenGate Plasma style.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

T.BusyIndicator {
    id: control

    implicitWidth: implicitContentWidth + leftPadding + rightPadding
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    padding: 0
    hoverEnabled: false

    contentItem: Item {
        id: dial

        readonly property real radius: Math.min(width, height) / 2
        property int step: 0

        implicitWidth: Kirigami.Units.gridUnit * 2
        implicitHeight: implicitWidth
        visible: control.running

        // no ticking while hidden or with animations turned off
        readonly property bool ticking: visible && Window.visibility !== Window.Hidden && Kirigami.Units.longDuration > 1

        Timer {
            interval: 125
            repeat: true
            running: dial.ticking
            onTriggered: dial.step = (dial.step + 1) % 8
        }

        Repeater {
            model: 8

            Rectangle {
                required property int index

                x: dial.width / 2 - width / 2
                y: dial.height / 2 - dial.radius
                width: dial.radius * 0.25
                height: dial.radius * 0.625
                radius: width / 2
                color: Kirigami.Theme.textColor
                opacity: [1, 0.12, 0.25, 0.38, 0.5, 0.63, 0.75, 0.88][(index - dial.step + 8) % 8]
                antialiasing: true
                transform: Rotation {
                    origin.x: dial.radius * 0.125
                    origin.y: dial.radius
                    angle: index * 45
                }
            }
        }
    }
}
