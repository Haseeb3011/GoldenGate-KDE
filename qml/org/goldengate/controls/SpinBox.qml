// GoldenGate: KDE's own SpinBox with room beside the number. With stacked arrows Kvantum leaves none, so the
// number would sit against the edge of the field (D-40).
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.desktop as Desktop

Desktop.SpinBox {
    id: control

    // The side away from the arrows. Where they are is asked of the style: a mirrored layout does not always move them.
    readonly property bool arrowsRight: up.indicator.x > width / 2
    Binding on leftPadding { value: 9; when: control.arrowsRight }
    Binding on rightPadding { value: 9; when: !control.arrowsRight }
}
