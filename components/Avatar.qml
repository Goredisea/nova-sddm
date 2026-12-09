import QtQuick

/*
 * Avatar circular: usa la foto del usuario si existe y, si no, la inicial
 * sobre el degradado de Nova. El recorte circular se hace con Canvas para
 * funcionar también cuando Qt Quick cae al renderizador por software.
 * SPDX-License-Identifier: MIT
 */

Item {
    id: root

    property string avatarSource: ""
    property string userName: ""
    property color accent
    property color accentAlt
    property int size: 76

    width: size
    height: size

    // SDDM usa /usr/share/sddm/faces/.face.icon como comodín: en ese caso
    // preferimos la inicial para mantener la estética del tema.
    readonly property bool hasPhoto: avatarSource.length > 0
                                       && !avatarSource.endsWith("/faces/.face.icon")

    readonly property bool photoReady: hasPhoto && faceImage.status === Image.Ready

    Rectangle {
        id: fallback

        anchors.fill: parent
        radius: width / 2
        visible: !root.photoReady

        gradient: Gradient {
            GradientStop { position: 0.0; color: root.accent }
            GradientStop { position: 1.0; color: root.accentAlt }
        }

        Text {
            anchors.centerIn: parent
            visible: root.userName.length > 0
            text: (root.userName || "?").charAt(0).toUpperCase()
            color: "#ffffff"
            font.pixelSize: Math.round(root.size * 0.45)
            font.bold: true
        }

        Image {
            anchors.centerIn: parent
            visible: root.userName.length === 0
            source: "../assets/icons/user.svg"
            sourceSize: Qt.size(Math.round(root.size * 0.42), Math.round(root.size * 0.42))
            width: Math.round(root.size * 0.42)
            height: width
        }
    }

    Image {
        id: faceImage

        // Sin width/height ni sourceSize: Canvas.drawImage necesita la imagen
        // a su tamaño natural para poder recortarla.
        source: root.hasPhoto ? root.avatarSource : ""
        asynchronous: true
        cache: true
        visible: false
    }

    Canvas {
        id: faceCanvas

        anchors.fill: parent
        visible: root.photoReady
        antialiasing: true

        onPaint: {
            const ctx = getContext("2d")
            ctx.clearRect(0, 0, width, height)
            if (!root.photoReady) {
                return
            }
            const iw = faceImage.implicitWidth
            const ih = faceImage.implicitHeight
            if (iw <= 0 || ih <= 0) {
                return
            }
            const side = Math.min(iw, ih)
            ctx.save()
            ctx.beginPath()
            ctx.arc(width / 2, height / 2, Math.min(width, height) / 2, 0, Math.PI * 2)
            ctx.closePath()
            ctx.clip()
            ctx.drawImage(faceImage,
                          (iw - side) / 2, (ih - side) / 2, side, side,
                          0, 0, width, height)
            ctx.restore()
        }

        Connections {
            target: faceImage
            function onStatusChanged() { faceCanvas.requestPaint() }
        }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
    }

    Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: "transparent"
        border.width: 1
        border.color: Qt.rgba(1, 1, 1, 0.18)
    }
}
