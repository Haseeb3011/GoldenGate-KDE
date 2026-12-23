// GoldenGate: KDE's own MenuSeparator, inset to line up with the items' text.
// SPDX-License-Identifier: GPL-3.0-or-later
import QtQuick
import org.kde.desktop as Desktop
import org.kde.kirigami as Kirigami

Desktop.MenuSeparator {
    horizontalPadding: 11
    verticalPadding: 5
    contentItem: Kirigami.Separator { implicitWidth: Kirigami.Units.gridUnit * 8 }
}
