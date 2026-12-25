// Headless load test for the GoldenGate Qt Quick style. Run by goldengate.sh after
// qqc2-desktop-style changes; if this does not load, the style is left off.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Controls

ApplicationWindow {
    visible: true
    width: 200; height: 120
    Column {
        Switch { text: "switch"; checked: true }
        SwitchDelegate { text: "delegate" }
        ProgressBar { value: 0.5 }
        ProgressBar { indeterminate: true }
        BusyIndicator { running: true }
        SpinBox { value: 5 }
    }
    Menu {
        visible: true
        Action { text: "action"; checkable: true; checked: true }
        MenuSeparator {}
        MenuItem { text: "item" }
        Menu { title: "submenu"; Action { text: "action" } }
    }
    Timer { interval: 50; running: true; onTriggered: Qt.quit() }
}
