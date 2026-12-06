import QtQuick
import QtQuick.Layouts

import "components"

/*
 * Nova SDDM — pantalla de inicio de sesión.
 * SPDX-License-Identifier: MIT
 */

Item {
    id: root

    width: 1600
    height: 900

    readonly property color accent: config.AccentColor ? config.AccentColor : "#ff5fa2"
    readonly property color accentAlt: config.AccentColorAlt ? config.AccentColorAlt : "#7c5cff"
    readonly property color ink: config.TextColor ? config.TextColor : "#f5f3ff"
    readonly property color muted: config.MutedColor ? config.MutedColor : "#b9b2d6"
    readonly property bool showClock: config.ShowClock !== "false"
    readonly property bool use24h: config.Clock24h !== "false"

    Rectangle {
        anchors.fill: parent
        color: "#080512"
    }

    // Fondo por pantalla (soporta varios monitores).
    Repeater {
        model: screenModel

        delegate: Item {
            x: geometry.x
            y: geometry.y
            width: geometry.width
            height: geometry.height

            Image {
                anchors.fill: parent
                source: "assets/background.png"
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                cache: true
            }

            Rectangle {
                anchors.fill: parent
                color: "#080512"
                opacity: config.DimBackgroundImage ? parseFloat(config.DimBackgroundImage) : 0.35
            }
        }
    }

    Item {
        id: stage
        anchors.centerIn: parent
        width: 560
        height: content.implicitHeight

        opacity: 0

        Component.onCompleted: entrance.start()

        ParallelAnimation {
            id: entrance
            NumberAnimation { target: stage; property: "opacity"; to: 1; duration: 700; easing.type: Easing.OutCubic }
        }

        Column {
            id: content
            width: parent.width
            spacing: 26

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "N O V A"
                color: root.accent
                font.pixelSize: 22
                font.bold: true
                font.letterSpacing: 6
            }

            Clock {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.showClock
                ink: root.ink
                muted: root.muted
                use24h: root.use24h
            }

            LoginCard {
                id: card
                width: parent.width
                accent: root.accent
                accentAlt: root.accentAlt
                ink: root.ink
                muted: root.muted
                capsLock: keyboard.capsLockState
                numLock: keyboard.numLockState

                onLoginRequested: function (user, password) {
                    card.clearMessage()
                    sddm.login(user, password, sessionPicker.currentIndex)
                }
            }

            RowLayout {
                width: parent.width
                spacing: 12

                SessionPicker {
                    id: sessionPicker
                    Layout.alignment: Qt.AlignVCenter
                    ink: root.ink
                    muted: root.muted
                    accent: root.accent
                    panel: "#1a1230"
                }

                Item { Layout.fillWidth: true }

                PowerBar {
                    visible: config.ShowPowerButtons !== "false"
                }
            }
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            card.showMessage("Usuario o contraseña incorrectos")
            card.shake()
            card.clearPassword()
        }

        function onLoginSucceeded() {
            card.clearMessage()
        }

        function onInformationMessage(text) {
            card.showMessage(text)
        }
    }

    // Enfoca el campo adecuado al arrancar el greeter.
    Timer {
        running: true
        interval: 250
        repeat: false
        onTriggered: card.focusFirst()
    }
}
