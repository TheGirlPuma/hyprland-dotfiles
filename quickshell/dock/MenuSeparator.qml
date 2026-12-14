import QtQuick

Item {
    width: parent ? parent.width : 200
    height: 11

    Rectangle {
        anchors.centerIn: parent
        width: parent.width - 16
        height: 1
        color: Qt.rgba(1, 1, 1, 0.12)
    }
}
