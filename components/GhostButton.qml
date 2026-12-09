import QtQuick
import QtQuick.Controls

/*
 * Botón discreto para acciones secundarias (lista de usuarios, volver...).
 * SPDX-License-Identifier: MIT
 */

Button {
    id: root

    property color ink
    property color accent
    property color muted
    property bool light: false
    property bool compact: false

    focusPolicy: Qt.StrongFocus
    leftPadding: compact ? 10 : 14
    rightPadding: compact ? 10 : 14
    topPadding: compact ? 6 : 8
    bottomPadding: compact ? 6 : 8

    background: Rectangle {
        radius: 11
        color: root.activeFocus ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.18)
                                : (root.hovered ? (root.light ? "#12000000" : "#14ffffff") : "transparent")
        border.width: 1
        border.color: root.activeFocus ? root.accent
                                       : (root.light ? "#22000000" : "#22ffffff")
    }

    contentItem: Text {
        text: root.text
        color: root.ink
        font.pixelSize: root.compact ? 12 : 13
        font.bold: false
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
    }
}
