// Runder Milchglas-Knopf mit Beschriftung darunter (wie am macOS-Login)

import QtQuick

Column {
    id: button

    property string icon
    property string label
    signal clicked

    spacing: 8

    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        width: 44
        height: 44
        radius: 22
        color: area.pressed ? Qt.rgba(1, 1, 1, 0.3)
             : area.containsMouse ? Qt.rgba(1, 1, 1, 0.2)
             : Qt.rgba(26 / 255, 27 / 255, 38 / 255, 0.4)
        border.width: 1
        border.color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.15)
        Behavior on color { ColorAnimation { duration: 120 } }

        Text {
            anchors.centerIn: parent
            text: button.icon
            color: "white"
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 20
        }
        MouseArea {
            id: area
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: button.clicked()
        }
    }

    Text {
        anchors.horizontalCenter: parent.horizontalCenter
        text: button.label
        color: Qt.rgba(1, 1, 1, 0.8)
        font.family: "Inter"
        font.pixelSize: 12
    }
}
