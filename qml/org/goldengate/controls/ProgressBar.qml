// One progress bar everywhere: a 6px capsule, as in the GoldenGate Plasma style.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Templates as T
import org.kde.kirigami as Kirigami

T.ProgressBar {
    id: control

    implicitWidth: 250
    implicitHeight: implicitContentHeight + topPadding + bottomPadding
    verticalPadding: Kirigami.Units.smallSpacing

    background: null

    contentItem: Item {
        implicitHeight: 6
        clip: false

        Rectangle { // track
            id: track
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width
            height: 6
            radius: 3
            color: Qt.alpha(Kirigami.Theme.textColor, 0.14)
            clip: true

            Rectangle {
                id: fill
                height: parent.height
                radius: parent.radius
                // grey in a window behind, as in macOS (D-39)
                color: control.Window.active ? Kirigami.Theme.highlightColor : Qt.alpha(Kirigami.Theme.textColor, 0.34)
                width: control.indeterminate ? track.width * 0.3
                                             : Math.max(control.position > 0 ? height : 0, track.width * control.position)
                x: control.indeterminate ? busy.at * (track.width - width)
                   : (control.mirrored ? track.width - width : 0)

                QtObject {
                    id: busy
                    property real at: 0
                }
                SequentialAnimation {
                    running: control.indeterminate && control.visible && Kirigami.Units.longDuration > 1
                    loops: Animation.Infinite
                    NumberAnimation { target: busy; property: "at"; from: 0; to: 1; duration: 1100; easing.type: Easing.InOutSine }
                    NumberAnimation { target: busy; property: "at"; from: 1; to: 0; duration: 1100; easing.type: Easing.InOutSine }
                }
            }
        }
    }
}
