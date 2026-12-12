// WLAN-Menü wie bei macOS: WLAN an/aus, Netze wählen, Passwort direkt eingeben.
// Öffnen/Schließen: qs -c dock ipc call network toggle

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Popover {
    id: menu

    namespace: "qs-network"
    cardWidth: 320

    property color textColor: "#c0caf5"
    property color accent: "#7aa2f7"

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired) ?? null
    readonly property var networks: wifi ? wifi.networks.values : []
    readonly property var current: networks.find(n => n.connected) ?? null
    readonly property var others: networks
        .filter(n => !n.connected && n.name !== "")
        .sort((a, b) => (b.known - a.known) || (b.signalStrength - a.signalStrength))

    // Netz, für das gerade das Passwortfeld offen ist
    property var pskTarget: null
    property string failedName: ""

    onOpenChanged: if (!open) pskTarget = null

    // Nur scannen, solange das Menü offen ist
    Binding {
        target: menu.wifi
        property: "scannerEnabled"
        value: menu.open
        when: menu.wifi !== null
    }

    IpcHandler {
        target: "network"

        function toggle(): void {
            menu.open = !menu.open;
        }
    }

    function strengthIcon(s) {
        const v = s > 1 ? s / 100 : s;
        return v > 0.75 ? "󰤨" : v > 0.5 ? "󰤥" : v > 0.25 ? "󰤢" : "󰤟";
    }

    function isSecured(n) {
        return n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe;
    }

    function choose(n) {
        failedName = "";
        if (n.known || !isSecured(n)) {
            pskTarget = null;
            n.connect();
        } else {
            pskTarget = pskTarget === n ? null : n;
        }
    }

    Instantiator {
        model: menu.networks
        delegate: Connections {
            required property var modelData
            target: modelData
            function onConnectionFailed(reason) {
                menu.failedName = modelData.name;
                if (reason === ConnectionFailReason.NoSecrets)
                    menu.pskTarget = modelData;
            }
        }
    }

    // Kopfzeile: WLAN + Schalter
    Item {
        width: parent.width
        height: 34

        Text {
            anchors.verticalCenter: parent.verticalCenter
            x: 10
            text: "WLAN"
            color: menu.textColor
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        Rectangle {
            id: toggle
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 10
            width: 34
            height: 20
            radius: 10
            color: Networking.wifiEnabled ? menu.accent : Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.2)
            Behavior on color { ColorAnimation { duration: 150 } }

            Rectangle {
                width: 16
                height: 16
                radius: 8
                y: 2
                x: Networking.wifiEnabled ? parent.width - width - 2 : 2
                color: "#ffffff"
                Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            }

            MouseArea {
                anchors.fill: parent
                anchors.margins: -4
                onClicked: Networking.wifiEnabled = !Networking.wifiEnabled
            }
        }
    }

    // Verbundenes Netz
    Column {
        width: parent.width
        visible: menu.current !== null || (menu.wired && menu.wired.connected)

        MenuSeparator {}

        NetRow {
            visible: menu.wired !== null && menu.wired.connected
            icon: "󰈀"
            label: "Ethernet"
            active: true
        }

        NetRow {
            visible: menu.current !== null
            icon: menu.current ? menu.strengthIcon(menu.current.signalStrength) : ""
            label: menu.current ? menu.current.name : ""
            active: true
            secured: menu.current ? menu.isSecured(menu.current) : false
            hint: "Trennen"
            onClicked: menu.current.disconnect()
        }
    }

    // Weitere Netze
    Column {
        width: parent.width
        visible: Networking.wifiEnabled && menu.others.length > 0

        MenuSeparator {}

        MenuHeader {
            text: "Andere Netzwerke"
            textColor: "#9aa5ce"
        }

        Repeater {
            model: menu.others

            delegate: Column {
                id: entry
                required property var modelData
                width: parent.width

                NetRow {
                    icon: menu.strengthIcon(entry.modelData.signalStrength)
                    label: entry.modelData.name
                    secured: menu.isSecured(entry.modelData)
                    busy: entry.modelData.state === ConnectionState.Connecting
                    failed: menu.failedName === entry.modelData.name
                    onClicked: menu.choose(entry.modelData)
                }

                // Passwortfeld klappt unter dem Netz auf
                Item {
                    width: parent.width
                    height: visible ? 38 : 0
                    visible: menu.pskTarget === entry.modelData
                    onVisibleChanged: if (visible) psk.forceActiveFocus()

                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        anchors.topMargin: 3
                        anchors.bottomMargin: 5
                        radius: 6
                        color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.08)
                        border.width: 1
                        border.color: psk.activeFocus ? menu.accent : Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.2)

                        TextInput {
                            id: psk
                            anchors.fill: parent
                            anchors.leftMargin: 10
                            anchors.rightMargin: 10
                            verticalAlignment: TextInput.AlignVCenter
                            echoMode: TextInput.Password
                            color: menu.textColor
                            selectionColor: menu.accent
                            font.family: "Inter"
                            font.pixelSize: 13
                            clip: true

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                visible: psk.text === ""
                                text: "Passwort – Enter zum Verbinden"
                                color: "#565f89"
                                font: psk.font
                            }

                            Keys.onReturnPressed: submit()
                            Keys.onEnterPressed: submit()
                            Keys.onEscapePressed: menu.pskTarget = null

                            function submit() {
                                if (text.length < 8)
                                    return;
                                menu.failedName = "";
                                entry.modelData.connectWithPsk(text);
                                text = "";
                                menu.pskTarget = null;
                            }
                        }
                    }
                }
            }
        }
    }

    MenuSeparator {}

    MenuRow {
        icon: "󰒓"
        label: "Netzwerkeinstellungen …"
        textColor: menu.textColor
        accent: menu.accent
        onClicked: {
            menu.open = false;
            Quickshell.execDetached(["kitty", "--class", "nmtui", "-e", "nmtui"]);
        }
    }

    // Zeile für ein Netz: Signal links, Name, Schloss/Status rechts
    component NetRow: Rectangle {
        id: row

        property string icon: ""
        property string label: ""
        property string hint: ""
        property bool active: false
        property bool secured: false
        property bool busy: false
        property bool failed: false

        signal clicked

        readonly property color fg: mouse.containsMouse ? "#1a1b26" : menu.textColor

        width: parent ? parent.width : 200
        height: 30
        radius: 6
        color: mouse.containsMouse ? menu.accent : "transparent"

        Rectangle {
            id: badge
            anchors.verticalCenter: parent.verticalCenter
            x: 6
            width: 22
            height: 22
            radius: 11
            color: row.active ? menu.accent : Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.14)

            Text {
                anchors.centerIn: parent
                text: row.icon
                color: row.active ? "#1a1b26" : row.fg
                font.family: "JetBrainsMono Nerd Font"
                font.pixelSize: 13
            }
        }

        Text {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: badge.right
            anchors.leftMargin: 8
            anchors.right: status.left
            anchors.rightMargin: 8
            elide: Text.ElideRight
            text: row.label
            color: row.fg
            font.family: "Inter"
            font.pixelSize: 13
            font.weight: row.active ? Font.DemiBold : Font.Normal
        }

        Text {
            id: status
            anchors.verticalCenter: parent.verticalCenter
            anchors.right: parent.right
            anchors.rightMargin: 10
            text: row.busy ? "verbinde …"
                : row.failed ? "fehlgeschlagen"
                : (mouse.containsMouse && row.hint !== "") ? row.hint
                : row.secured ? "󰌾" : ""
            color: row.failed && !mouse.containsMouse ? "#f7768e" : row.fg
            font.family: row.secured && !row.busy && !row.failed && !(mouse.containsMouse && row.hint !== "") ? "JetBrainsMono Nerd Font" : "Inter"
            font.pixelSize: 12
            opacity: 0.8
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            onClicked: row.clicked()
        }
    }
}
