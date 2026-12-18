// macOS-style switch: a capsule knob inset in the track.
// Same proportions as widgets/switch.svgz in the GoldenGate Plasma style.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

Item {
    id: indicator

    property T.AbstractButton control

    implicitHeight: Kirigami.Units.gridUnit
    implicitWidth: Math.round(implicitHeight * 2.1)
    opacity: control.enabled ? 1 : 0.5

    Kirigami.Theme.colorSet: Kirigami.Theme.View
    Kirigami.Theme.inherit: false

    readonly property real inset: 2
    readonly property real knobHeight: height - inset * 2
    readonly property real knobWidth: Math.round(knobHeight * 1.5)

    Rectangle { // track
        anchors.fill: parent
        radius: height / 2
        color: indicator.control.checked ? Kirigami.Theme.highlightColor
                                         : Qt.alpha(Kirigami.Theme.textColor, 0.22)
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

    Rectangle { // knob shadow
        x: knob.x
        y: knob.y + 1
        width: knob.width
        height: knob.height
        radius: knob.radius
        color: Qt.rgba(0, 0, 0, 0.22)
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
