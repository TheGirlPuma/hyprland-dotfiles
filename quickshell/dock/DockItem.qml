import QtQuick
import Quickshell
import Quickshell.Hyprland

Item {
    id: item

    required property var app
    property string iconName: ""
    property string screenName: ""
    property int baseSize: 48
    property real scaleFactor: 1
    property color accent: "#7aa2f7"
    property color textColor: "#c0caf5"

    signal pinToggled

    readonly property bool running: app.windows.length > 0
    readonly property bool focused: app.windows.some(w => w.activated)
    readonly property string label: app.entry ? app.entry.name : app.id

    width: baseSize * scaleFactor
    height: width

    Behavior on scaleFactor {
        NumberAnimation {
            duration: 110
            easing.type: Easing.OutQuad
        }
    }

    Image {
        id: icon
        anchors.fill: parent
        source: item.iconName.includes("/") ? Qt.resolvedUrl(item.iconName) : Quickshell.iconPath(item.iconName || (item.app.entry ? item.app.entry.icon : item.app.id), "application-x-executable")
        sourceSize.width: item.baseSize * 2
        sourceSize.height: item.baseSize * 2
        smooth: true
        mipmap: true
        transform: Translate {
            id: bounce
        }
        opacity: mouse.pressed ? 0.7 : 1
    }

    // Hüpfen beim Starten wie bei macOS
    SequentialAnimation {
        id: bounceAnim
        loops: 3
        NumberAnimation {
            target: bounce
            property: "y"
            to: -item.baseSize * 0.4
            duration: 280
            easing.type: Easing.OutQuad
        }
        NumberAnimation {
            target: bounce
            property: "y"
            to: 0
            duration: 280
            easing.type: Easing.InQuad
        }
    }

    // Punkt unter laufenden Apps
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.bottom
        anchors.topMargin: 2
        width: 4
        height: 4
        radius: 2
        visible: item.running
        color: item.focused ? item.accent : Qt.rgba(item.textColor.r, item.textColor.g, item.textColor.b, 0.7)
    }

    // Name über dem Icon
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.top
        anchors.bottomMargin: 10
        width: nameText.implicitWidth + 20
        height: nameText.implicitHeight + 10
        radius: 8
        color: Qt.rgba(26 / 255, 27 / 255, 38 / 255, 0.9)
        border.width: 1
        border.color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.14)
        opacity: mouse.containsMouse ? 1 : 0
        visible: opacity > 0
        Behavior on opacity {
            NumberAnimation {
                duration: 120
            }
        }
        Text {
            id: nameText
            anchors.centerIn: parent
            text: item.label
            color: item.textColor
            font.family: "Inter"
            font.pixelSize: 13
        }
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton

        onClicked: event => {
            if (event.button === Qt.RightButton) {
                item.pinToggled();
            } else if (event.button === Qt.MiddleButton || !item.running) {
                item.launch();
            } else {
                item.focusNext();
            }
        }
    }

    // Neue Fenster öffnen auf dem Monitor, dessen Dock geklickt wurde
    function launch() {
        if (screenName)
            Hyprland.dispatch('hl.dsp.focus({ monitor = "' + screenName + '" })');
        if (app.entry)
            app.entry.execute();
        else
            Quickshell.execDetached([app.id]);
        if (!running)
            bounceAnim.restart();
    }

    // Klick auf laufende App: holt sie nach vorne, weitere Klicks gehen durch ihre Fenster
    function focusNext() {
        const wins = app.windows;
        const current = wins.findIndex(w => w.activated);
        show(wins[(current + 1) % wins.length]);
    }

    // Über Hyprland statt Wayland-Aktivierung (die ignoriert Hyprland ohne focus_on_activate).
    // Fenster auf dem anderen Monitor oder minimierte wandern auf den aktuellen Desktop
    // des Monitors, dessen Dock geklickt wurde.
    function show(toplevel) {
        const hypr = Hyprland.toplevels.values.find(t => t.wayland === toplevel);
        if (!hypr) {
            toplevel.activate();
            return;
        }
        const addr = "address:" + (hypr.address.startsWith("0x") ? hypr.address : "0x" + hypr.address);
        const ws = hypr.workspace;
        const minimized = ws && ws.name.startsWith("special:");
        const otherMonitor = hypr.monitor && screenName && hypr.monitor.name !== screenName;
        if (minimized || otherMonitor) {
            const mon = Hyprland.monitors.values.find(m => m.name === screenName) ?? Hyprland.focusedMonitor;
            if (mon && mon.activeWorkspace)
                Hyprland.dispatch('hl.dsp.window.move({ window = "' + addr + '", workspace = "' + mon.activeWorkspace.id + '", follow = false })');
        }
        Hyprland.dispatch('hl.dsp.focus({ window = "' + addr + '" })');
    }
}
