import QtQuick

/*
 * Acciones de energía del greeter.
 * SPDX-License-Identifier: MIT
 */

Row {
    id: root

    spacing: 8

    IconButton {
        source: Qt.resolvedUrl("../assets/icons/sleep.svg")
        tip: "Suspender"
        enabled: sddm.canSuspend
        onClicked: sddm.suspend()
    }

    IconButton {
        source: Qt.resolvedUrl("../assets/icons/hibernate.svg")
        tip: "Hibernar"
        enabled: sddm.canHibernate
        onClicked: sddm.hibernate()
    }

    IconButton {
        source: Qt.resolvedUrl("../assets/icons/reboot.svg")
        tip: "Reiniciar"
        enabled: sddm.canReboot
        onClicked: sddm.reboot()
    }

    IconButton {
        source: Qt.resolvedUrl("../assets/icons/power.svg")
        tip: "Apagar"
        enabled: sddm.canPowerOff
        onClicked: sddm.powerOff()
    }
}
