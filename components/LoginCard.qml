import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/*
 * Tarjeta de inicio de sesión de Nova.
 * SPDX-License-Identifier: MIT
 */

Rectangle {
    id: root

    property color accent
    property color accentAlt
    property color ink
    property color muted
    property bool capsLock: false
    property bool numLock: false
    property string message: ""
    property bool busy: false

    signal loginRequested(string user, string password)

    radius: 28
    color: "#b80d0a20"
    border.width: 1
    border.color: "#1fffffff"

    implicitHeight: layout.implicitHeight + 64

    transform: Translate { id: shakeShift }

    function showMessage(text) {
        root.message = text
        root.busy = false
    }

    function clearMessage() {
        root.message = ""
        root.busy = false
    }

    function clearPassword() {
        passField.text = ""
        passField.forceActiveFocus()
    }

    function focusFirst() {
        if (userField.text.length > 0) {
            passField.forceActiveFocus()
        } else {
            userField.forceActiveFocus()
        }
    }

    function submit() {
        if (root.busy) {
            return
        }
        root.busy = true
        root.loginRequested(userField.text.trim(), passField.text)
    }

    function shake() {
        shakeAnimation.restart()
    }

    SequentialAnimation {
        id: shakeAnimation

        NumberAnimation { target: shakeShift; property: "x"; to: -12; duration: 55; easing.type: Easing.OutQuad }
        NumberAnimation { target: shakeShift; property: "x"; to: 10; duration: 55; easing.type: Easing.InOutQuad }
        NumberAnimation { target: shakeShift; property: "x"; to: -8; duration: 55; easing.type: Easing.InOutQuad }
        NumberAnimation { target: shakeShift; property: "x"; to: 6; duration: 55; easing.type: Easing.InOutQuad }
        NumberAnimation { target: shakeShift; property: "x"; to: 0; duration: 70; easing.type: Easing.OutQuad }
    }

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: 32
        spacing: 16

        // Avatar con la inicial del usuario
        Rectangle {
            Layout.alignment: Qt.AlignHCenter
            Layout.preferredWidth: 76
            Layout.preferredHeight: 76
            radius: width / 2

            gradient: Gradient {
                GradientStop { position: 0.0; color: root.accent }
                GradientStop { position: 1.0; color: root.accentAlt }
            }

            Text {
                anchors.centerIn: parent
                text: (userField.text || userModel.lastUser || "?").charAt(0).toUpperCase()
                color: "#ffffff"
                font.pixelSize: 34
                font.bold: true
            }

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: userField.forceActiveFocus()
            }
        }

        Text {
            Layout.alignment: Qt.AlignHCenter
            text: userModel.lastUser ? "Hola de nuevo, " + userModel.lastUser : "Bienvenido"
            color: root.muted
            font.pixelSize: 15
        }

        TextField {
            id: userField

            Layout.fillWidth: true
            Layout.topMargin: 6

            text: userModel.lastUser
            placeholderText: "Usuario"
            placeholderTextColor: Qt.rgba(0.72, 0.70, 0.84, 0.55)
            color: root.ink
            font.pixelSize: 16
            selectByMouse: true
            horizontalAlignment: Qt.AlignLeft
            leftPadding: 18
            rightPadding: 18
            implicitHeight: 52

            background: Rectangle {
                radius: 14
                color: "#12ffffff"
                border.width: 1
                border.color: userField.activeFocus ? root.accent : "#24ffffff"

                Behavior on border.color {
                    ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                }
            }

            onAccepted: passField.forceActiveFocus()

            Keys.onDownPressed: passField.forceActiveFocus()
            Keys.onEscapePressed: {
                passField.text = ""
                root.clearMessage()
            }
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: 52

            TextField {
                id: passField

                anchors.fill: parent

                placeholderText: "Contraseña"
                placeholderTextColor: Qt.rgba(0.72, 0.70, 0.84, 0.55)
                echoMode: TextInput.Password
                color: root.ink
                font.pixelSize: 16
                selectByMouse: true
                leftPadding: 18
                rightPadding: 84
                passwordCharacter: "•"

                background: Rectangle {
                    radius: 14
                    color: "#12ffffff"
                    border.width: 1
                    border.color: passField.activeFocus ? root.accent : "#24ffffff"

                    Behavior on border.color {
                        ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }
                }

                onAccepted: root.submit()

                Keys.onEscapePressed: {
                    text = ""
                    root.clearMessage()
                }
            }

            Rectangle {
                id: revealButton

                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 70
                height: 40
                radius: 10
                color: revealArea.containsMouse ? "#1affffff" : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: passField.echoMode === TextInput.Password ? "Ver" : "Ocultar"
                    color: root.muted
                    font.pixelSize: 12
                }

                MouseArea {
                    id: revealArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: passField.echoMode = passField.echoMode === TextInput.Password
                                                      ? TextInput.Normal : TextInput.Password
                }
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.capsLock
            text: "Bloq Mayús está activado"
            color: "#ffd479"
            font.pixelSize: 12
        }

        Text {
            Layout.fillWidth: true
            visible: root.numLock
            text: "Bloq Num está activado"
            color: "#ffd479"
            font.pixelSize: 12
        }

        Rectangle {
            id: loginButton

            Layout.fillWidth: true
            Layout.topMargin: 2
            Layout.preferredHeight: 50
            radius: 14
            opacity: root.busy ? 0.6 : (loginArea.containsMouse ? 0.92 : 1)

            Behavior on opacity {
                NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
            }

            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: root.accent }
                GradientStop { position: 1.0; color: root.accentAlt }
            }

            Text {
                anchors.centerIn: parent
                text: root.busy ? "Entrando…" : "Entrar"
                color: "#ffffff"
                font.pixelSize: 16
                font.bold: true
            }

            MouseArea {
                id: loginArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.submit()
            }
        }

        Text {
            Layout.fillWidth: true
            visible: root.message.length > 0
            text: root.message
            color: "#ff8fb1"
            font.pixelSize: 13
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
    }
}
