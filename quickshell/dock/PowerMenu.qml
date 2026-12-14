// Power-Menü wie das Apple-Menü: klappt unter dem Power-Symbol in Waybar auf.
// Öffnen/Schließen: qs -c dock ipc call power toggle

import QtQuick
import Quickshell
import Quickshell.Io

Popover {
    id: menu

    namespace: "qs-power"
    cardWidth: 250

    property color textColor: "#F5F5F7"
    property color accent: "#BF5AF2"

    // Neustart/Ausschalten/Abmelden brauchen einen zweiten Klick
    property string confirming: ""
    onOpenChanged: confirming = ""

    function run(label, command, confirm) {
        if (confirm && confirming !== label) {
            confirming = label;
            return;
        }
        open = false;
        Quickshell.execDetached(command);
    }

    IpcHandler {
        target: "power"

        function toggle(): void {
            menu.open = !menu.open;
        }
    }

    MenuRow {
        icon: "󰌾"
        label: "Bildschirm sperren"
        textColor: menu.textColor
        accent: menu.accent
        onClicked: menu.run(label, ["sh", "-c", "pidof hyprlock || hyprlock"], false)
    }
    MenuSeparator {}
    MenuRow {
        icon: "󰤄"
        label: "Ruhezustand"
        textColor: menu.textColor
        accent: menu.accent
        onClicked: menu.run(label, ["systemctl", "suspend"], false)
    }
    MenuRow {
        icon: "󰜉"
        label: danger ? "Zum Bestätigen nochmal klicken" : "Neu starten …"
        danger: menu.confirming === "reboot"
        textColor: menu.textColor
        accent: menu.accent
        onClicked: menu.run("reboot", ["systemctl", "reboot"], true)
    }
    MenuRow {
        icon: "󰐥"
        label: danger ? "Zum Bestätigen nochmal klicken" : "Ausschalten …"
        danger: menu.confirming === "poweroff"
        textColor: menu.textColor
        accent: menu.accent
        onClicked: menu.run("poweroff", ["systemctl", "poweroff"], true)
    }
    MenuSeparator {}
    MenuRow {
        icon: "󰍃"
        label: danger ? "Zum Bestätigen nochmal klicken" : "Abmelden …"
        danger: menu.confirming === "logout"
        textColor: menu.textColor
        accent: menu.accent
        onClicked: menu.run("logout", ["hyprctl", "dispatch", "hl.dsp.exit()"], true)
    }
}
