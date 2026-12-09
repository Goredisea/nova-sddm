import QtQuick
import QtQuick.Controls

/*
 * Botón de icono con tooltip, usado por la barra de energía.
 * SPDX-License-Identifier: MIT
 */

Item {
    id: root

    property string source
    property string tip
    property color accent: "#ff5fa2"
    property bool light: false

    width: 40
    height: 40
    activeFocusOnTab: enabled
    Accessible.role: Accessible.Button
    Accessible.name: root.tip
    Accessible.focusable: enabled
    Accessible.focused: root.activeFocus

    signal clicked()

    Rectangle {
        anchors.fill: parent
        radius: 13

        color: root.activeFocus ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.20)
                                : (hover.hovered && root.enabled ? (root.light ? "#1a000000" : "#20ffffff")
                                                                 : (root.light ? "#0d000000" : "#12ffffff"))
        border.width: 1
        border.color: root.activeFocus ? root.accent
                                       : (hover.hovered && root.enabled ? (root.light ? "#33000000" : "#33ffffff")
                                                                        : (root.light ? "#1f000000" : "#1cffffff"))
        opacity: root.enabled ? 1 : 0.35

        Behavior on color {
            ColorAnimation { duration: 120; easing.type: Easing.OutCubic }
        }

        Image {
            anchors.centerIn: parent
            source: root.source
            sourceSize: Qt.size(20, 20)
            opacity: 0.92
        }
    }

    HoverHandler {
        id: hover
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.activate()
    }

    function activate() {
        if (root.enabled) {
            root.clicked()
        }
    }

    Keys.onReturnPressed: root.activate()
    Keys.onEnterPressed: root.activate()
    Keys.onSpacePressed: root.activate()

    ToolTip.visible: hover.hovered
    ToolTip.text: root.tip
    ToolTip.delay: 500
}
