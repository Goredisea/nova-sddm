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

    Text {
        id: time
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.formatTime()
        color: root.ink
        font.pixelSize: 64
        font.weight: Font.Light
    }

    Text {
        id: date
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.formatDate()
        color: root.muted
        font.pixelSize: 15
        font.capitalization: Font.Capitalize
    }

    // Despierta en el cambio de minuto, no cada segundo.
    Timer {
        id: tick
        running: true
        repeat: false
        interval: 1000

        onTriggered: {
            root.refresh()
            interval = 60000 - (Date.now() % 60000) + 100
            restart()
        }
    }

    function formatTime(d) {
        return Qt.formatTime(d || new Date(), root.use24h ? "HH:mm" : "h:mm AP")
    }

    function formatDate(d) {
        return Qt.formatDate(d || new Date(), Locale.LongFormat)
    }

    function refresh() {
        const ahora = new Date()
        const hora = root.formatTime(ahora)
        if (time.text !== hora) {
            time.text = hora
        }
        const fecha = root.formatDate(ahora)
        if (date.text !== fecha) {
            date.text = fecha
        }
    }
}
