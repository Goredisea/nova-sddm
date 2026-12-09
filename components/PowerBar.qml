import QtQuick

/*
 * Acciones de energía del greeter.
 * SPDX-License-Identifier: MIT
 */

Row {
    id: root

    property color accent: "#ff5fa2"
    property bool light: false

    spacing: 6

    function icon(name) {
        return Qt.resolvedUrl("../assets/icons/" + name + (root.light ? "-dark" : "") + ".svg")
    }

    IconButton {
        source: root.icon("sleep")
        tip: qsTr("Suspend")
        accent: root.accent
        light: root.light
        enabled: sddm.canSuspend
        onClicked: sddm.suspend()
    }

    IconButton {
        source: root.icon("hibernate")
        tip: qsTr("Hibernate")
        accent: root.accent
        light: root.light
        enabled: sddm.canHibernate
        onClicked: sddm.hibernate()
    }

    IconButton {
        source: root.icon("reboot")
        tip: qsTr("Restart")
        accent: root.accent
        light: root.light
        enabled: sddm.canReboot
        onClicked: sddm.reboot()
    }

    IconButton {
        source: root.icon("power")
        tip: qsTr("Shut down")
        accent: root.accent
        light: root.light
        enabled: sddm.canPowerOff
        onClicked: sddm.powerOff()
    }
}
