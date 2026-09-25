// Eine Zeile im Popover-Menü (Hover blau wie bei macOS)
import QtQuick

Rectangle {
    id: row

    property string icon: ""
    property string label: ""
    property bool checked: false
    property bool danger: false
    property color textColor: "#c0caf5"
    property color accent: "#7aa2f7"
    property color dangerColor: "#f7768e"

    signal clicked

    readonly property bool highlighted: danger || mouse.containsMouse
    readonly property color fg: highlighted ? "#1a1b26" : textColor

    width: parent ? parent.width : 200
    height: 30
    radius: 6
    color: danger ? dangerColor : (mouse.containsMouse ? accent : "transparent")

    Text {
        id: glyph
        anchors.verticalCenter: parent.verticalCenter
        x: 10
        width: 22
        text: row.checked ? "✓" : row.icon
        color: row.fg
        font.family: row.checked ? "Inter" : "JetBrainsMono Nerd Font"
        font.pixelSize: row.checked ? 14 : 15
        font.weight: Font.DemiBold
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        anchors.left: glyph.right
        anchors.leftMargin: 6
        anchors.right: parent.right
        anchors.rightMargin: 10
        elide: Text.ElideRight
        text: row.label
        color: row.fg
        font.family: "Inter"
        font.pixelSize: 13
        font.weight: row.danger || row.checked ? Font.DemiBold : Font.Normal
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        onClicked: row.clicked()
    }
}
