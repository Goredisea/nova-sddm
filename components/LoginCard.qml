import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

/*
 * Tarjeta de inicio de sesión de Nova: formulario, avatares y lista de
 * usuarios, con avisos de Bloq Mayús / Bloq Num y accesibilidad.
 * SPDX-License-Identifier: MIT
 */

Rectangle {
    id: root

    property color accent
    property color accentAlt
    property color ink
    property color muted
    property color warningColor: "#ffd479"
    property color errorColor: "#ff8fb1"
    property bool light: false
    property bool capsLock: false
    property bool numLock: false
    property bool showUserList: true
    property bool pickingUser: false
    property string message: ""
    property bool busy: false
    property int busyTimeout: 20000

    readonly property bool rtl: Qt.application.layoutDirection === Qt.RightToLeft
    readonly property string currentUser: userField.text.length > 0 ? userField.text : userModel.lastUser

    // Iconos de usuario indexados por nombre. El Repeater invisible de abajo
    // rellena el mapa para poder mostrar la foto también en la cabecera.
    property var userIcons: ({})
    readonly property string currentAvatar: userIcons[currentUser] !== undefined
                                           ? userIcons[currentUser] : ""

    signal loginRequested(string user, string password)

    function cacheIcon(name, icon) {
        const copy = Object.assign({}, root.userIcons)
        copy[name] = icon
        root.userIcons = copy
    }

    radius: 28
    color: light ? Qt.rgba(0.98, 0.97, 1.0, 0.94) : Qt.rgba(0.051, 0.039, 0.125, 0.78)
    border.width: 1
    border.color: light ? Qt.rgba(0.10, 0.06, 0.20, 0.12) : Qt.rgba(1, 1, 1, 0.12)

    implicitHeight: layout.implicitHeight + 64

    Accessible.role: Accessible.Pane
    Accessible.name: qsTr("Login")
    Accessible.description: qsTr("Sign in to your desktop session")

    transform: Translate { id: shakeShift }

    function showMessage(text) {
        root.message = text
        root.busy = false
        if (text.length > 0) {
            root.announce(text)
        }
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
        if (root.pickingUser) {
            userList.forceActiveFocus()
        } else if (userField.text.length > 0) {
            passField.forceActiveFocus()
        } else {
            userField.forceActiveFocus()
        }
    }

    function submit() {
        if (root.busy) {
            return
        }
        const user = userField.text.trim()
        if (user.length === 0) {
            root.showMessage(qsTr("Enter your username"))
            userField.forceActiveFocus()
            return
        }
        root.message = ""
        root.busy = true
        root.loginRequested(user, passField.text)
    }

    function toggleUsers() {
        if (userModel.count <= 1) {
            return
        }
        root.pickingUser = !root.pickingUser
        root.clearMessage()
        Qt.callLater(function () {
            if (root.pickingUser) {
                userList.currentIndex = Math.max(userModel.lastIndex, 0)
                userList.forceActiveFocus()
            } else {
                userField.forceActiveFocus()
            }
        })
    }

    function selectUser(name) {
        userField.text = name
        root.pickingUser = false
        root.clearMessage()
        Qt.callLater(function () {
            passField.forceActiveFocus()
        })
    }

    function announce(text) {
        if (typeof Accessible !== "undefined" && Accessible.announce) {
            Accessible.announce(text, Accessible.Assertive)
        }
    }

    function shake() {
        shakeAnimation.restart()
    }

    // Si el gestor de sesiones no contesta, no dejamos el botón bloqueado.
    Timer {
        id: busyTimer
        interval: root.busyTimeout
        running: root.busy
        repeat: false
        onTriggered: root.showMessage(qsTr("The session manager is not responding. Try again."))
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
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 14

            Item {
                Layout.preferredWidth: 76
                Layout.preferredHeight: 76

                Avatar {
                    anchors.fill: parent
                    userName: root.currentUser
                    avatarSource: root.currentAvatar
                    accent: root.accent
                    accentAlt: root.accentAlt
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.pickingUser) {
                            root.selectUser(root.currentUser)
                        } else {
                            userField.forceActiveFocus()
                        }
                    }
                }

                Accessible.role: Accessible.Button
                Accessible.name: qsTr("Focus the username field")
                Accessible.focusable: false
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: root.pickingUser ? qsTr("Choose your account")
                                           : (root.currentUser.length > 0
                                              ? qsTr("Welcome back, %1").arg(root.currentUser)
                                              : qsTr("Welcome"))
                    color: root.muted
                    font.pixelSize: 15
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: root.pickingUser
                          ? (userModel.count === 1 ? qsTr("1 account") : qsTr("%1 accounts").arg(userModel.count))
                          : qsTr("Sign in to continue")
                    color: root.muted
                    opacity: 0.72
                    font.pixelSize: 12
                    elide: Text.ElideRight
                }
            }

            GhostButton {
                id: usersButton
                visible: root.showUserList && userModel.count > 1
                text: root.pickingUser ? qsTr("Back") : qsTr("Users")
                compact: true
                ink: root.ink
                accent: root.accent
                muted: root.muted
                light: root.light
                Accessible.name: root.pickingUser ? qsTr("Back to sign in") : qsTr("Show user list")
                onClicked: root.toggleUsers()
            }
        }

        ColumnLayout {
            id: loginForm
            Layout.fillWidth: true
            visible: !root.pickingUser
            spacing: 10

            TextField {
                id: userField

                Layout.fillWidth: true
                Layout.topMargin: 4

                text: userModel.lastUser
                placeholderText: qsTr("Username")
                placeholderTextColor: root.light ? Qt.rgba(0.35, 0.31, 0.46, 0.62)
                                                 : Qt.rgba(0.72, 0.70, 0.84, 0.55)
                color: root.ink
                font.pixelSize: 16
                selectByMouse: true
                leftPadding: 18
                rightPadding: 18
                implicitHeight: 50
                focusPolicy: Qt.StrongFocus

                Accessible.role: Accessible.EditableText
                Accessible.name: qsTr("Username")
                Accessible.description: qsTr("Type your username")

                background: Rectangle {
                    radius: 14
                    color: root.light ? Qt.rgba(1, 1, 1, 0.72) : Qt.rgba(1, 1, 1, 0.07)
                    border.width: 1
                    border.color: userField.activeFocus ? root.accent
                                                        : (root.light ? Qt.rgba(0, 0, 0, 0.14)
                                                                      : Qt.rgba(1, 1, 1, 0.14))

                    Behavior on border.color {
                        ColorAnimation { duration: 140; easing.type: Easing.OutCubic }
                    }
                }

                onAccepted: passField.forceActiveFocus()

                Keys.onDownPressed: passField.forceActiveFocus()
                Keys.onEscapePressed: root.clearMessage()
            }

            Text {
                Layout.fillWidth: true
                visible: root.capsLock && userField.activeFocus
                text: qsTr("Caps Lock is on")
                color: root.warningColor
                font.pixelSize: 12
                Accessible.role: Accessible.AlertMessage
                Accessible.name: text
            }

            Item {
                Layout.fillWidth: true
                implicitHeight: 50

                TextField {
                    id: passField

                    anchors.fill: parent

                    placeholderText: qsTr("Password")
                    placeholderTextColor: root.light ? Qt.rgba(0.35, 0.31, 0.46, 0.62)
                                                     : Qt.rgba(0.72, 0.70, 0.84, 0.55)
                    echoMode: TextInput.Password
                    color: root.ink
                    font.pixelSize: 16
                    selectByMouse: true
                    leftPadding: root.rtl ? 84 : 18
                    rightPadding: root.rtl ? 18 : 84
                    passwordCharacter: "•"
                    focusPolicy: Qt.StrongFocus

                    Accessible.role: Accessible.EditableText
                    Accessible.name: qsTr("Password")
                    Accessible.description: qsTr("Type your password")
                    Accessible.passwordEdit: true

                    background: Rectangle {
                        radius: 14
                        color: root.light ? Qt.rgba(1, 1, 1, 0.72) : Qt.rgba(1, 1, 1, 0.07)
                        border.width: 1
                        border.color: passField.activeFocus ? root.accent
                                                            : (root.light ? Qt.rgba(0, 0, 0, 0.14)
                                                                          : Qt.rgba(1, 1, 1, 0.14))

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

                Button {
                    id: revealButton

                    x: root.rtl ? 6 : parent.width - width - 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 68
                    height: 38
                    text: passField.echoMode === TextInput.Password ? qsTr("Show") : qsTr("Hide")
                    focusPolicy: Qt.StrongFocus

                    Accessible.name: passField.echoMode === TextInput.Password
                                     ? qsTr("Show password") : qsTr("Hide password")

                    onClicked: passField.echoMode = passField.echoMode === TextInput.Password
                                                      ? TextInput.Normal : TextInput.Password

                    background: Rectangle {
                        radius: 10
                        color: revealButton.hovered || revealButton.activeFocus
                               ? (root.light ? Qt.rgba(0, 0, 0, 0.08) : Qt.rgba(1, 1, 1, 0.10))
                               : "transparent"
                        border.width: revealButton.activeFocus ? 1 : 0
                        border.color: root.accent
                    }

                    contentItem: Text {
                        text: revealButton.text
                        color: root.muted
                        font.pixelSize: 12
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            Text {
                Layout.fillWidth: true
                visible: root.capsLock && passField.activeFocus
                text: qsTr("Caps Lock is on")
                color: root.warningColor
                font.pixelSize: 12
                Accessible.role: Accessible.AlertMessage
                Accessible.name: text
            }

            Text {
                Layout.fillWidth: true
                visible: root.numLock && passField.activeFocus
                text: qsTr("Num Lock is on")
                color: root.warningColor
                font.pixelSize: 12
                Accessible.role: Accessible.AlertMessage
                Accessible.name: text
            }

            Button {
                id: loginButton

                Layout.fillWidth: true
                Layout.topMargin: 4
                Layout.preferredHeight: 50

                enabled: !root.busy
                text: root.busy ? qsTr("Signing in…") : qsTr("Sign in")
                focusPolicy: Qt.StrongFocus
                Accessible.name: text

                onClicked: root.submit()

                background: Rectangle {
                    radius: 14
                    opacity: root.busy ? 0.65 : (loginButton.hovered ? 0.92 : 1)

                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: root.accent }
                        GradientStop { position: 1.0; color: root.accentAlt }
                    }

                    Behavior on opacity {
                        NumberAnimation { duration: 120; easing.type: Easing.OutCubic }
                    }
                }

                contentItem: Text {
                    text: loginButton.text
                    color: "#ffffff"
                    font.pixelSize: 16
                    font.bold: true
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            Text {
                id: messageText

                Layout.fillWidth: true
                visible: root.message.length > 0
                text: root.message
                color: root.errorColor
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                Accessible.role: Accessible.AlertMessage
                Accessible.name: root.message
            }
        }

        ColumnLayout {
            id: userPanel
            Layout.fillWidth: true
            visible: root.pickingUser
            spacing: 10

            Rectangle {
                id: listFrame

                Layout.fillWidth: true
                implicitHeight: Math.min(260, userList.contentHeight + 8)
                radius: 16
                color: root.light ? Qt.rgba(1, 1, 1, 0.55) : Qt.rgba(1, 1, 1, 0.05)
                border.width: 1
                border.color: root.light ? Qt.rgba(0, 0, 0, 0.10) : Qt.rgba(1, 1, 1, 0.10)

                ListView {
                    id: userList

                    anchors.fill: parent
                    anchors.margins: 4
                    clip: true
                    model: userModel
                    currentIndex: Math.max(userModel.lastIndex, 0)
                    keyNavigationEnabled: true
                    focus: root.pickingUser
                    activeFocusOnTab: true
                    boundsBehavior: Flickable.StopAtBounds

                    ScrollBar.vertical: ScrollBar {
                        policy: ScrollBar.AsNeeded
                    }

                    delegate: ItemDelegate {
                        id: userRow

                        readonly property string uname: model.name

                        width: ListView.view.width
                        height: 54
                        highlighted: ListView.isCurrentItem
                        onClicked: root.selectUser(userRow.uname)

                        Accessible.role: Accessible.ListItem
                        Accessible.name: (model.realName && model.realName.length > 0)
                                         ? qsTr("%1 (%2)").arg(model.realName).arg(model.name)
                                         : model.name
                        Accessible.selected: userRow.highlighted

                        contentItem: RowLayout {
                            spacing: 12

                            Avatar {
                                Layout.preferredWidth: 34
                                Layout.preferredHeight: 34
                                size: 34
                                userName: model.name
                                avatarSource: model.icon
                                accent: root.accent
                                accentAlt: root.accentAlt
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 0

                                Text {
                                    Layout.fillWidth: true
                                    text: (model.realName && model.realName.length > 0) ? model.realName : model.name
                                    color: root.ink
                                    font.pixelSize: 14
                                    font.bold: true
                                    elide: Text.ElideRight
                                }

                                Text {
                                    Layout.fillWidth: true
                                    visible: model.realName && model.realName.length > 0 && model.realName !== model.name
                                    text: model.name
                                    color: root.muted
                                    font.pixelSize: 11
                                    elide: Text.ElideRight
                                }
                            }

                            Text {
                                visible: userRow.uname === root.currentUser
                                text: "✓"
                                color: root.accent
                                font.pixelSize: 16
                            }
                        }

                        background: Rectangle {
                            radius: 10
                            color: userRow.highlighted ? Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.22)
                                                       : (userRow.hovered ? (root.light ? Qt.rgba(0, 0, 0, 0.05)
                                                                                        : Qt.rgba(1, 1, 1, 0.07))
                                                                          : "transparent")
                        }

                        Keys.onReturnPressed: root.selectUser(userRow.uname)
                        Keys.onEnterPressed: root.selectUser(userRow.uname)
                    }

                    Keys.onReturnPressed: if (currentItem) root.selectUser(currentItem.uname)
                    Keys.onEnterPressed: if (currentItem) root.selectUser(currentItem.uname)
                }
            }

            GhostButton {
                Layout.fillWidth: true
                text: qsTr("Use another account")
                ink: root.ink
                accent: root.accent
                muted: root.muted
                light: root.light
                Accessible.name: qsTr("Type a different username")
                onClicked: {
                    root.pickingUser = false
                    root.clearMessage()
                    Qt.callLater(function () { userField.forceActiveFocus() })
                }
            }
        }
    }

    Repeater {
        model: userModel

        delegate: Item {
            visible: false
            width: 0
            height: 0

            Component.onCompleted: root.cacheIcon(model.name, model.icon)
        }
    }
}
