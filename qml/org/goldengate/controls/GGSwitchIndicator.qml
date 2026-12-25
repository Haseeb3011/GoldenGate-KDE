// macOS-style switch: a capsule knob inset in the track.
// Same proportions as widgets/switch.svgz in the GoldenGate Plasma style.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

Item {
    id: indicator

    property T.AbstractButton control

    implicitHeight: Math.round(Kirigami.Units.gridUnit * 8 / 9)   // 36 by 16 at the default font
    implicitWidth: Math.round(implicitHeight * 2.25)
    opacity: control.enabled ? 1 : 0.5

    Kirigami.Theme.colorSet: Kirigami.Theme.View
    Kirigami.Theme.inherit: false

    readonly property real inset: 1.5
    readonly property real knobHeight: height - inset * 2
    readonly property real knobWidth: Math.round(knobHeight * 1.6)

    Rectangle { // track
        anchors.fill: parent
        radius: height / 2
        // grey in a window behind, as in macOS (D-39)
        color: !indicator.control.checked ? Qt.alpha(Kirigami.Theme.textColor, 0.22)
             : indicator.Window.active ? Kirigami.Theme.highlightColor
             : Qt.alpha(Kirigami.Theme.textColor, 0.34)
        Behavior on color { ColorAnimation { duration: Kirigami.Units.shortDuration } }
    }

    Rectangle { // focus ring
        anchors.fill: parent
        anchors.margins: -2
        radius: height / 2
        color: "transparent"
        border.width: 2
        border.color: Qt.alpha(Kirigami.Theme.highlightColor, 0.6)
        visible: indicator.control.visualFocus
    }

    Rectangle { // knob shadow, soft
        x: knob.x - 1.2
        y: knob.y - 1.2 + 1
        width: knob.width + 2.4
        height: knob.height + 2.4
        radius: height / 2
        color: Qt.rgba(0, 0, 0, 0.035)
    }

    Rectangle { // knob shadow, soft
        x: knob.x - 0.6
        y: knob.y - 0.6 + 0.8
        width: knob.width + 1.2
        height: knob.height + 1.2
        radius: height / 2
        color: Qt.rgba(0, 0, 0, 0.05)
    }

    Rectangle { // knob shadow, soft
        x: knob.x
        y: knob.y + 0.6
        width: knob.width
        height: knob.height
        radius: height / 2
        color: Qt.rgba(0, 0, 0, 0.07)
    }

    Rectangle {
        id: knob
        x: indicator.inset + indicator.control.visualPosition * (indicator.width - width - indicator.inset * 2)
        y: indicator.inset
        width: indicator.knobWidth
        height: indicator.knobHeight
        radius: height / 2
        color: indicator.control.down ? "#e8e8e8" : "#ffffff"

        Behavior on x {
            enabled: !indicator.control.pressed
            SmoothedAnimation { duration: Kirigami.Units.shortDuration }
        }
    }
}
