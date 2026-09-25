import QtQuick

Item {
    width: parent ? parent.width : 200
    height: 11

    Rectangle {
        anchors.centerIn: parent
        width: parent.width - 16
        height: 1
        color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.12)
    }
}
