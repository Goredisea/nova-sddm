import QtQuick

/*
 * Reloj del greeter: hora grande y fecha debajo.
 * SPDX-License-Identifier: MIT
 */

Column {
    id: root

    property color ink
    property color muted
    property bool use24h: true

    spacing: 4

    readonly property date now: new Date()

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: time.text = root.formatTime()
    }

    Text {
        id: time
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.formatTime()
        color: root.ink
        font.pixelSize: 64
        font.weight: Font.Light
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: Qt.formatDate(root.now, Locale.LongFormat)
        color: root.muted
        font.pixelSize: 15
        font.capitalization: Font.Capitalize
    }

    function formatTime() {
        return Qt.formatTime(new Date(), root.use24h ? "HH:mm" : "h:mm AP")
    }
}
