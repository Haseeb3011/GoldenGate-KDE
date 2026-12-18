// GoldenGate: KDE's own SwitchDelegate with the macOS-style indicator swapped in.
// Only the public `indicator` property is overridden; the row background, padding
// and text layout stay whatever the installed qqc2-desktop-style provides.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import QtQuick.Templates as T
import org.kde.desktop as Desktop

Desktop.SwitchDelegate {
    id: controlRoot

    indicator: GGSwitchIndicator {
        x: !controlRoot.mirrored ? controlRoot.horizontalPadding
                                 : controlRoot.width - width - controlRoot.horizontalPadding
        y: controlRoot.topPadding + (controlRoot.display === T.AbstractButton.TextUnderIcon
               ? 0 : (controlRoot.availableHeight - height) / 2)
        control: controlRoot
    }
}
