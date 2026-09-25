// Ton-Menü: Lautstärke + Ausgabegerät wählen, ohne pavucontrol zu öffnen.
// Öffnen/Schließen: qs -c dock ipc call audio toggle

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Popover {
    id: menu

    namespace: "qs-audio"
    cardWidth: 320

    property color textColor: "#c0caf5"
    property color accent: "#7aa2f7"

    readonly property var sinks: Pipewire.nodes.values.filter(n => n.isSink && !n.isStream && n.audio)
    readonly property var current: Pipewire.defaultAudioSink
    readonly property real maxVolume: 1.5

    // Nur verfolgte Nodes liefern Lautstärke & Stummschaltung
    PwObjectTracker {
        objects: menu.sinks
    }

    IpcHandler {
        target: "audio"

        function toggle(): void {
            menu.open = !menu.open;
        }
    }

    MenuHeader {
        text: "Ton"
        textColor: menu.textColor
        font.pixelSize: 13
    }

    // Lautstärke
    Item {
        width: parent.width
        height: 34

        Text {
            id: speaker
            anchors.verticalCenter: parent.verticalCenter
            x: 10
            width: 22
            text: menu.current && menu.current.audio && menu.current.audio.muted ? "󰝟" : "󰕾"
            color: menu.textColor
            font.family: "JetBrainsMono Nerd Font"
            font.pixelSize: 16
            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                onClicked: if (menu.current && menu.current.audio) menu.current.audio.muted = !menu.current.audio.muted
            }
        }

        Rectangle {
            id: track
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: speaker.right
            anchors.leftMargin: 6
            anchors.right: percent.left
            anchors.rightMargin: 10
            height: 6
            radius: 3
            color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.16)

            readonly property real value: menu.current && menu.current.audio ? Math.min(menu.current.audio.volume / menu.maxVolume, 1) : 0

            Rectangle {
                width: Math.max(parent.height, parent.width * track.value)
                height: parent.height
                radius: parent.radius
                color: menu.accent
            }

            Rectangle {
                x: parent.width * track.value - width / 2
                anchors.verticalCenter: parent.verticalCenter
                width: 16
                height: 16
                radius: 8
                color: "#ffffff"
                border.width: 1
                border.color: Qt.rgba(0, 0, 0, 0.2)
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -8
                function setFrom(mx) {
                    if (!menu.current || !menu.current.audio)
                        return;
                    const v = Math.max(0, Math.min(1, (mx - 8) / track.width));
                    menu.current.audio.muted = false;
                    menu.current.audio.volume = v * menu.maxVolume;
                }
                onPressed: mouse => setFrom(mouse.x)
                onPositionChanged: mouse => { if (pressed) setFrom(mouse.x) }
                onWheel: wheel => {
                    if (!menu.current || !menu.current.audio)
                        return;
                    const step = wheel.angleDelta.y > 0 ? 0.05 : -0.05;
                    menu.current.audio.volume = Math.max(0, Math.min(menu.maxVolume, menu.current.audio.volume + step));
                }
            }
        }

        Text {
            id: percent
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 10
            width: 38
            horizontalAlignment: Text.AlignRight
            text: menu.current && menu.current.audio ? Math.round(menu.current.audio.volume * 100) + " %" : ""
            color: menu.textColor
            font.family: "Inter"
            font.pixelSize: 12
        }
    }

    MenuSeparator {}

    MenuHeader {
        text: "Ausgabe"
        textColor: "#9aa5ce"
    }

    Repeater {
        model: menu.sinks

        delegate: MenuRow {
            required property var modelData
            label: modelData.description || modelData.nickname || modelData.name
            checked: menu.current === modelData
            icon: ""
            textColor: menu.textColor
            accent: menu.accent
            onClicked: Pipewire.preferredDefaultAudioSink = modelData
        }
    }

    MenuSeparator {}

    MenuRow {
        icon: "󰒓"
        label: "Toneinstellungen …"
        textColor: menu.textColor
        accent: menu.accent
        onClicked: {
            menu.open = false;
            Quickshell.execDetached(["pavucontrol"]);
        }
    }
}
