// Plasma components sliders in the selected Plasma style: at rest, held, keyboard focus, disabled, vertical.
// Shown by widgets-test/plasma-slider.cpp, which presses the one named "held"; see plasma-slider.sh.
import QtQuick
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami
import org.kde.ksvg as KSvg

Rectangle {
    width: 520; height: 200
    color: Kirigami.Theme.backgroundColor
    component S: PC3.Slider { from: 0; to: 100; value: 55; width: 190 }
    Row {
        anchors.centerIn: parent; spacing: 36
        Column { spacing: 36; anchors.verticalCenter: parent.verticalCenter
            S {}
            S { focus: true }
        }
        Column { spacing: 36; anchors.verticalCenter: parent.verticalCenter
            S { objectName: "held" }
            S { enabled: false }
        }
        S { orientation: Qt.Vertical; width: implicitWidth; height: 120 }
    }
    // the level meter of the volume slider: the filled track once more, in the Selected state, on top
    Item {
        x: 17; y: 180; width: 190; height: 6
        component Fill: KSvg.FrameSvgItem { imagePath: "widgets/slider"; prefix: "groove-highlight"; height: 6 }
        Fill { width: 150 }
        Fill { width: 70; status: KSvg.FrameSvgItem.Selected }
    }
}
