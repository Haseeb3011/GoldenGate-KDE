// Plasma components sliders in the selected Plasma style (normal, focused, disabled, vertical).
// Run with qml6 inside the nested session, see plasma-slider.sh.
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

Rectangle {
    id: win
    width: 520; height: 330
    color: Kirigami.Theme.backgroundColor
    Column {
        anchors.fill: parent; anchors.margins: 28; spacing: 18
        PC3.Label { text: "Volume" }
        PC3.Slider { id: a; width: parent.width; from: 0; to: 100; value: 40 }
        PC3.Label { text: "Keyboard focus" }
        PC3.Slider { id: b; focus: true; width: parent.width; from: 0; to: 100; value: 60 }
        PC3.Label { text: "Disabled" }
        PC3.Slider { width: parent.width; from: 0; to: 100; value: 30; enabled: false }
        Row {
            spacing: 40
            PC3.Slider { orientation: Qt.Vertical; height: 90; from: 0; to: 100; value: 50 }
            PC3.Slider { id: v; orientation: Qt.Vertical; height: 90; from: 0; to: 100; value: 70 }
        }
    }
}
