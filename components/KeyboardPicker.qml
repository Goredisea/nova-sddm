import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/*
 * Indicador y selector de distribución de teclado. Si solo hay una
 * distribución muestra una etiqueta; si hay varias, un menú.
 * SPDX-License-Identifier: MIT
 */

Item {
    id: root

    property color ink
    property color muted
    property color accent
    property bool light: false
    property bool showKeyboard: true

    readonly property var layouts: (typeof keyboard !== "undefined" && keyboard.enabled)
                                   ? keyboard.layouts : []
    readonly property bool multiple: layouts.length > 1
    readonly property var current: (layouts.length > 0
                                    && keyboard.currentLayout >= 0
                                    && keyboard.currentLayout < layouts.length)
                                   ? layouts[keyboard.currentLayout] : null

    readonly property string currentShort: current ? current.shortName.toUpperCase() : ""
    readonly property string currentLong: current ? current.longName : ""

    visible: showKeyboard && layouts.length > 0
    implicitWidth: multiple ? 128 : 52
    implicitHeight: 40
    activeFocusOnTab: multiple

    Accessible.role: multiple ? Accessible.ComboBox : Accessible.StaticText
    Accessible.name: current ? qsTr("Keyboard layout: %1").arg(currentLong) : qsTr("Keyboard layout")
    Accessible.focusable: multiple
    Accessible.focused: activeFocus

    Rectangle {
        anchors.fill: parent
        radius: 13
        color: root.activeFocus ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.20)
                                : (chipArea.containsMouse && root.multiple
                                   ? (root.light ? "#1a000000" : "#20ffffff")
                                   : (root.light ? "#0d000000" : "#12ffffff"))
        border.width: 1
        border.color: root.activeFocus ? root.accent
                                       : (root.light ? "#1f000000" : "#1cffffff")

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: 6

            Text {
                text: root.currentShort
                color: root.ink
                font.pixelSize: 12
                font.bold: true
            }

            Text {
                visible: root.multiple
                text: "▾"
                color: root.muted
                font.pixelSize: 11
            }

            Item { Layout.fillWidth: true }
        }
    }

    MouseArea {
        id: chipArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: root.multiple ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: if (root.multiple) menu.open()
    }

    Keys.onReturnPressed: if (root.multiple) menu.open()
    Keys.onEnterPressed: if (root.multiple) menu.open()
    Keys.onSpacePressed: if (root.multiple) menu.open()

    Popup {
        id: menu

        parent: root
        x: 0
        y: root.height + 6
        width: Math.max(root.width, 210)
        padding: 6
        modal: false
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            radius: 14
            color: root.light ? "#fbf8ff" : "#1a1230"
            border.width: 1
            border.color: root.light ? "#22000000" : "#2affffff"
        }

        contentItem: ListView {
            id: layoutList

            implicitHeight: contentHeight
            model: root.layouts
            currentIndex: Math.max(keyboard.currentLayout, 0)
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            function choose(index) {
                if (index < 0 || index >= root.layouts.length) {
                    return
                }
                keyboard.currentLayout = index
                menu.close()
                root.forceActiveFocus()
            }

            Keys.onReturnPressed: choose(currentIndex)
            Keys.onEnterPressed: choose(currentIndex)
            Keys.onDownPressed: currentIndex = Math.min(currentIndex + 1, count - 1)
            Keys.onUpPressed: currentIndex = Math.max(currentIndex - 1, 0)

            delegate: ItemDelegate {
                id: entry

                width: ListView.view.width
                height: 38
                highlighted: keyboard.currentLayout === index

                Accessible.role: Accessible.ListItem
                Accessible.name: modelData.longName
                Accessible.selected: entry.highlighted

                onClicked: layoutList.choose(index)

                contentItem: RowLayout {
                    spacing: 10

                    Text {
                        text: modelData.shortName.toUpperCase()
                        color: root.accent
                        font.pixelSize: 12
                        font.bold: true
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.longName
                        color: root.ink
                        font.pixelSize: 13
                        elide: Text.ElideRight
                    }

                    Text {
                        visible: keyboard.currentLayout === index
                        text: "✓"
                        color: root.accent
                        font.pixelSize: 14
                    }
                }

                background: Rectangle {
                    radius: 10
                    color: entry.highlighted ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.25)
                                             : (entry.hovered ? (root.light ? "#14000000" : "#14ffffff")
                                                              : "transparent")
                }
            }
        }

        onOpened: {
            layoutList.currentIndex = Math.max(keyboard.currentLayout, 0)
            layoutList.forceActiveFocus()
        }
    }
}
