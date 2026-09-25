// Power-Menü wie das Apple-Menü: klappt unter dem Power-Symbol in Waybar auf.
// Öffnen/Schließen: qs -c dock ipc call power toggle

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

Scope {
    id: menu

    property string screenName: "DP-1"
    property color textColor: "#c0caf5"
    property color accent: "#7aa2f7"
    property color danger: "#f7768e"

    property bool open: false
    // Neustart/Ausschalten brauchen einen zweiten Klick
    property string confirming: ""

    function toggle() {
        confirming = "";
        open = !open;
    }

    function run(action) {
        if (action.confirm && confirming !== action.label) {
            confirming = action.label;
            return;
        }
        open = false;
        Quickshell.execDetached(action.command);
    }

    readonly property var actions: [
        { icon: "󰌾", label: "Bildschirm sperren", command: ["sh", "-c", "pidof hyprlock || hyprlock"] },
        { separator: true },
        { icon: "󰤄", label: "Ruhezustand", command: ["systemctl", "suspend"] },
        { icon: "󰜉", label: "Neu starten …", command: ["systemctl", "reboot"], confirm: true },
        { icon: "󰐥", label: "Ausschalten …", command: ["systemctl", "poweroff"], confirm: true },
        { separator: true },
        { icon: "󰍃", label: "Abmelden …", command: ["hyprctl", "dispatch", "exit"], confirm: true }
    ]

    IpcHandler {
        target: "power"

        function toggle(): void {
            menu.toggle();
        }
    }

    PanelWindow {
        id: win

        screen: Quickshell.screens.find(s => s.name === menu.screenName) ?? null
        visible: menu.open || card.opacity > 0

        anchors {
            top: true
            bottom: true
            left: true
            right: true
        }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-power"
        WlrLayershell.keyboardFocus: menu.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        // Klick daneben schließt
        MouseArea {
            anchors.fill: parent
            onClicked: menu.open = false
        }

        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: menu.open = false
        }

        Rectangle {
            id: card

            anchors.top: parent.top
            anchors.right: parent.right
            anchors.topMargin: 32
            anchors.rightMargin: 8
            width: 250
            height: column.implicitHeight + 12
            radius: 12
            color: Qt.rgba(26 / 255, 27 / 255, 38 / 255, 0.72)
            border.width: 1
            border.color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.14)

            opacity: menu.open ? 1 : 0
            scale: menu.open ? 1 : 0.96
            transformOrigin: Item.TopRight
            Behavior on opacity {
                NumberAnimation {
                    duration: menu.open ? 140 : 180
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

                Repeater {
                    model: menu.actions

                    delegate: Item {
                        id: row

                        required property var modelData
                        readonly property bool isConfirming: menu.confirming === modelData.label

                        width: column.width
                        height: modelData.separator ? 11 : 30

                        Rectangle {
                            visible: row.modelData.separator === true
                            anchors.centerIn: parent
                            width: parent.width - 16
                            height: 1
                            color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.12)
                        }

                        Rectangle {
                            visible: !row.modelData.separator
                            anchors.fill: parent
                            radius: 6
                            color: row.isConfirming ? menu.danger : (hover.containsMouse ? menu.accent : "transparent")

                            Text {
                                id: glyph
                                anchors.verticalCenter: parent.verticalCenter
                                x: 10
                                width: 22
                                text: row.modelData.icon ?? ""
                                color: hover.containsMouse || row.isConfirming ? "#1a1b26" : menu.textColor
                                font.family: "JetBrainsMono Nerd Font"
                                font.pixelSize: 15
                            }

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: glyph.right
                                anchors.leftMargin: 6
                                text: row.isConfirming ? "Zum Bestätigen nochmal klicken" : (row.modelData.label ?? "")
                                color: hover.containsMouse || row.isConfirming ? "#1a1b26" : menu.textColor
                                font.family: "Inter"
                                font.pixelSize: 13
                                font.weight: row.isConfirming ? Font.DemiBold : Font.Normal
                            }

                            MouseArea {
                                id: hover
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: menu.run(row.modelData)
                            }
                        }
                    }
                }
            }
        }
    }
}
