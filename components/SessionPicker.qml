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

    model: sessionModel
    textRole: "name"
    currentIndex: Math.max(sessionModel.lastIndex, 0)

    implicitWidth: 250
    implicitHeight: 44
    font.pixelSize: 13

    palette.window: root.panel
    palette.base: root.panel
    palette.text: root.ink
    palette.windowText: root.ink
    palette.button: root.panel
    palette.buttonText: root.ink
    palette.highlight: root.accent
    palette.highlightedText: "#ffffff"
    palette.mid: "#33ffffff"

    contentItem: Text {
        leftPadding: 14
        rightPadding: 34
        text: root.displayText
        color: root.ink
        font: root.font
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
    }

    indicator: Text {
        x: root.width - width - 12
        y: (root.height - height) / 2
        text: "▾"
        color: root.muted
        font.pixelSize: 14
    }

    background: Rectangle {
        radius: 14
        color: "#14ffffff"
        border.width: 1
        border.color: root.activeFocus || root.hovered ? root.accent : "#24ffffff"
    }

    delegate: ItemDelegate {
        id: entry

        width: root.width
        height: 38
        highlighted: root.highlightedIndex === index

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
                                     : (entry.hovered ? "#14ffffff" : "transparent")
        }
    }

    popup: Popup {
        y: root.height + 6
        width: root.width
        padding: 6
        background: Rectangle {
            radius: 14
            color: "#1a1230"
            border.width: 1
            border.color: "#2affffff"
        }
        contentItem: ListView {
            implicitHeight: contentHeight
            model: root.popup.visible ? root.delegateModel : null
            currentIndex: root.highlightedIndex
            clip: true
        }
    }
}
