// Kleine graue Überschrift im Menü
import QtQuick

Text {
    property color textColor: "#9aa5ce"

    width: parent ? parent.width : 200
    leftPadding: 10
    topPadding: 4
    bottomPadding: 4
    color: textColor
    font.family: "Inter"
    font.pixelSize: 11
    font.weight: Font.DemiBold
}
