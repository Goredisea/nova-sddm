import QtQuick
import QtQuick.Controls

/*
 * Botón de icono con tooltip, usado por la barra de energía.
 * SPDX-License-Identifier: MIT
 */

Rectangle {
    id: root

    property string source
    property string tip

    width: 44
    height: 44
    radius: 14

    color: hover.hovered && root.enabled ? "#20ffffff" : "#12ffffff"
    border.width: 1
    border.color: hover.hovered && root.enabled ? "#33ffffff" : "#1cffffff"
    opacity: root.enabled ? 1 : 0.35

    signal clicked()

    Image {
        anchors.centerIn: parent
        source: root.source
        sourceSize: Qt.size(20, 20)
        opacity: 0.92
    }

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.enabled) {
                root.clicked()
            }
        }
    }

    ToolTip.visible: hover.hovered
    ToolTip.text: root.tip
    ToolTip.delay: 500
}
