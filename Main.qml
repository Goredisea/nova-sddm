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

    LayoutMirroring.enabled: Qt.application.layoutDirection === Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    function configValue(key) {
        var value = config[key]
        return value === undefined || value === null ? "" : String(value)
    }

    function configBool(key, fallback) {
        var value = configValue(key).toLowerCase()
        if (value.length === 0) {
            return fallback
        }
        return value !== "false" && value !== "0" && value !== "no"
    }

    function configColor(key, fallback) {
        var value = config[key]
        return value === undefined || value === null || value === "" ? fallback : value
    }

    readonly property bool light: configBool("LightTheme", false)
    readonly property color accent: configColor("AccentColor", "#ff5fa2")
    readonly property color accentAlt: configColor("AccentColorAlt", "#7c5cff")
    readonly property color ink: configColor("TextColor", light ? "#241b3a" : "#f5f3ff")
    readonly property color muted: configColor("MutedColor", light ? "#5d5378" : "#b9b2d6")
    readonly property color warningColor: configColor("WarningColor", light ? "#8a5a00" : "#ffd479")
    readonly property color errorColor: configColor("ErrorColor", light ? "#c2185b" : "#ff8fb1")

    readonly property bool showClock: configBool("ShowClock", true)
    readonly property bool use24h: configBool("Clock24h", true)
    readonly property bool showPower: configBool("ShowPowerButtons", true)
    readonly property bool showUsers: configBool("ShowUserList", true)
    readonly property bool showKeyboard: configBool("ShowKeyboard", true)
    readonly property bool cropBackground: configBool("ScaleImageCropped", true)

    readonly property string backgroundSource: {
        var path = configValue("Background")
        return path.length > 0 ? path : (light ? "assets/background-light.png" : "assets/background.png")
    }

    readonly property real dimBackground: {
        var value = parseFloat(configValue("DimBackgroundImage"))
        return isNaN(value) ? (light ? 0.18 : 0.35) : Math.max(0, Math.min(1, value))
    }

    // Todo el tema escala junto en pantallas pequeñas y crece un poco en 4K.
    readonly property real uiScale: Math.max(0.70, Math.min(1.10, Math.min(width / 1600, height / 900)))

    Rectangle {
        anchors.fill: parent
        color: root.light ? "#f6f1ff" : "#080512"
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
                source: root.backgroundSource
                fillMode: root.cropBackground ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                asynchronous: true
                cache: true
                smooth: true
            }

            Rectangle {
                anchors.fill: parent
                color: root.light ? "#f6f1ff" : "#080512"
                opacity: root.dimBackground
            }
        }
    }

    Item {
        id: stage
        anchors.centerIn: parent
        width: 560
        height: content.implicitHeight
        scale: root.uiScale

        opacity: 0

        Component.onCompleted: entrance.start()

        ParallelAnimation {
            id: entrance
            NumberAnimation { target: stage; property: "opacity"; to: 1; duration: 700; easing.type: Easing.OutCubic }
        }

        Column {
            id: content
            width: parent.width
            spacing: 24

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: "N O V A"
                color: root.accent
                font.pixelSize: 22
                font.bold: true
                font.letterSpacing: 6
                Accessible.ignored: true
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
                warningColor: root.warningColor
                errorColor: root.errorColor
                light: root.light
                capsLock: keyboard.capsLockState
                numLock: keyboard.numLockState
                showUserList: root.showUsers

                onLoginRequested: function (user, password) {
                    sddm.login(user, password, sessionPicker.currentIndex)
                }
            }

            RowLayout {
                width: parent.width
                spacing: 8

                KeyboardPicker {
                    Layout.alignment: Qt.AlignVCenter
                    ink: root.ink
                    muted: root.muted
                    accent: root.accent
                    light: root.light
                    showKeyboard: root.showKeyboard
                }

                SessionPicker {
                    id: sessionPicker
                    Layout.alignment: Qt.AlignVCenter
                    Layout.preferredWidth: 180
                    Layout.minimumWidth: 150
                    visible: sessionModel.count > 0
                    ink: root.ink
                    muted: root.muted
                    accent: root.accent
                    panel: root.light ? "#fbf8ff" : "#1a1230"
                    light: root.light
                }

                Item { Layout.fillWidth: true }

                PowerBar {
                    Layout.alignment: Qt.AlignVCenter
                    visible: root.showPower
                    accent: root.accent
                    light: root.light
                }
            }
        }
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            card.showMessage(qsTr("Wrong username or password"))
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
        interval: 300
        repeat: false
        onTriggered: card.focusFirst()
    }
}
