// Aufklappendes Menü unter der Waybar (oben rechts), schließt bei Esc oder Klick daneben.

import QtQuick
import Quickshell
import Quickshell.Wayland

Scope {
    id: pop

    property string screenName: "DP-1"
    property string namespace: "qs-popover"
    property int cardWidth: 250
    property int rightMargin: 8
    property bool open: false

    default property alias content: column.data

    PanelWindow {
        screen: Quickshell.screens.find(s => s.name === pop.screenName) ?? null
        visible: pop.open || card.opacity > 0

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: pop.namespace
        WlrLayershell.keyboardFocus: pop.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        MouseArea {
            anchors.fill: parent
            onClicked: pop.open = false
        }

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: pop.open = false
        }

        Rectangle {
            id: card

            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 32
            anchors.rightMargin: pop.rightMargin
            width: pop.cardWidth
            height: column.implicitHeight + 12
            radius: 12
            color: Qt.rgba(26 / 255, 27 / 255, 38 / 255, 0.72)
            border.width: 1
            border.color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.14)

            opacity: pop.open ? 1 : 0
            scale: pop.open ? 1 : 0.96
            transformOrigin: Item.TopRight
            Behavior on opacity {
                NumberAnimation {
                    duration: pop.open ? 140 : 180
                    easing.type: Easing.OutCubic
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            // Klicks auf die Karte nicht als "daneben" werten
            MouseArea {
                anchors.fill: parent
            }

            Column {
                id: column
                anchors.fill: parent
                anchors.margins: 6
                spacing: 0
            }
        }
    }
}
