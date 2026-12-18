// GoldenGate: KDE's own Switch with the macOS-style indicator swapped in.
// Only the public `indicator` property is overridden, so everything else
// (mnemonics, layout, focus, a11y) keeps following the installed qqc2-desktop-style.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.desktop as Desktop

Desktop.Switch {
    id: control

    indicator: GGSwitchIndicator {
        x: if (control.contentItem !== null && control.contentItem.width > 0) {
            return control.mirrored ? control.width - width - control.rightPadding
                                    : control.leftPadding
        } else {
            return control.leftPadding + (control.availableWidth - width) / 2
        }
        y: control.topPadding + Math.round((control.availableHeight - height) / 2)
        control: control
    }
}
