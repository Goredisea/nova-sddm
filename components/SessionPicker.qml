import QtQuick
import QtQuick.Controls

/*
 * Selector de sesión de escritorio (Wayland/X11/Plasma...).
 * SPDX-License-Identifier: MIT
 */

ComboBox {
    id: root

    property color ink
    property color muted
    property color accent
    property color panel
    property bool light: false

    readonly property bool rtl: Qt.application.layoutDirection === Qt.RightToLeft

    model: sessionModel
    textRole: "name"
    currentIndex: Math.max(sessionModel.lastIndex, 0)

    implicitWidth: 220
    implicitHeight: 40
    font.pixelSize: 13
    focusPolicy: Qt.StrongFocus

    Accessible.role: Accessible.ComboBox
    Accessible.name: qsTr("Desktop session")
    Accessible.description: qsTr("Choose the desktop session to start")

    palette.window: root.panel
    palette.base: root.panel
    palette.text: root.ink
    palette.windowText: root.ink
    palette.button: root.panel
    palette.buttonText: root.ink
    palette.highlight: root.accent
    palette.highlightedText: "#ffffff"
    palette.mid: root.light ? "#33000000" : "#33ffffff"

    contentItem: Text {
        leftPadding: root.rtl ? 34 : 14
        rightPadding: root.rtl ? 14 : 34
        text: root.displayText.length > 0 ? root.displayText : qsTr("Session")
        color: root.ink
        font: root.font
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: Text {
        x: root.rtl ? 12 : root.width - width - 12
        y: (root.height - height) / 2
        text: "▾"
        color: root.muted
        font.pixelSize: 14
    }

    background: Rectangle {
        radius: 13
        color: root.light ? Qt.rgba(1, 1, 1, 0.70) : Qt.rgba(1, 1, 1, 0.08)
        border.width: 1
        border.color: root.activeFocus || root.hovered ? root.accent
                                                       : (root.light ? Qt.rgba(0, 0, 0, 0.14)
                                                                     : Qt.rgba(1, 1, 1, 0.14))

        Behavior on border.color {
            ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
        }
    }

    delegate: ItemDelegate {
        id: entry

        width: root.width
        height: 38
        highlighted: root.highlightedIndex === index

        Accessible.role: Accessible.ListItem
        Accessible.name: model.name
        Accessible.selected: entry.highlighted

        contentItem: Text {
            text: model.name
            color: root.ink
            font.pixelSize: 13
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
        }

        background: Rectangle {
            radius: 10
            color: entry.highlighted ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.25)
                                     : (entry.hovered ? (root.light ? "#14000000" : "#14ffffff") : "transparent")
        }
    }

    popup: Popup {
        y: root.height + 6
        width: root.width
        padding: 6
        background: Rectangle {
            radius: 14
            color: root.light ? "#fbf8ff" : "#1a1230"
            border.width: 1
            border.color: root.light ? "#22000000" : "#2affffff"
        }
        contentItem: ListView {
            implicitHeight: contentHeight
            model: root.popup.visible ? root.delegateModel : null
            currentIndex: root.highlightedIndex
            clip: true
        }
    }
}
