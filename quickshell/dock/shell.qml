// macOS-artiges Dock für Hyprland (Quickshell)
// Start: qs -c dock  ·  Angeheftete Apps: pinned.json (Rechtsklick heftet an/ab)

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Hyprland

ShellRoot {
    id: root

    // ── Einstellungen ──
    readonly property var dockScreens: ["DP-1", "HDMI-A-1"]
    readonly property string mainScreen: "DP-1"   // Power- und Ton-Menü
    readonly property int iconSize: 52
    readonly property int spacing: 6
    readonly property int pad: 8
    readonly property int separatorWidth: 13
    readonly property real magnification: 0.65   // Icon unter der Maus wird 65 % größer
    readonly property real magnifySigma: 70       // Breite der Vergrößerungswelle in px

    // Eigene Icons pro App (Desktop-ID in Kleinbuchstaben → Icon-Name oder Datei in icons/)
    readonly property var iconOverrides: ({
            "org.kde.dolphin": "icons/folder.png"
        })

    // Tahoe Purple (gleiche Werte wie hypr/lua/colors.lua)
    readonly property color bgColor: Qt.rgba(30 / 255, 30 / 255, 34 / 255, 0.45)
    readonly property color borderColor: Qt.rgba(1, 1, 1, 0.15)
    readonly property color textColor: "#F5F5F7"
    readonly property color accent: "#BF5AF2"

    // ── Angeheftete Apps ──
    property var pinned: []

    FileView {
        id: pinFile
        path: Qt.resolvedUrl("pinned.json").toString().replace("file://", "")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            try {
                root.pinned = JSON.parse(text());
            } catch (e) {
                root.pinned = [];
            }
        }
    }

    function togglePin(app) {
        const list = root.pinned.filter(id => root.keyFor(id) !== app.key);
        if (list.length === root.pinned.length)
            list.push(app.entry ? app.entry.id : app.id);
        pinFile.setText(JSON.stringify(list, null, 2) + "\n");
    }

    // ── Apps: angeheftete + laufende ──
    function entryFor(id) {
        return DesktopEntries.byId(id) ?? DesktopEntries.heuristicLookup(id);
    }

    function keyFor(id) {
        const e = entryFor(id);
        return (e ? e.id : id).toLowerCase();
    }

    readonly property var apps: {
        // Neu berechnen, sobald die App-Einträge (asynchron) geladen sind
        DesktopEntries.applications.values;
        const map = {};
        const list = [];
        for (const id of root.pinned) {
            const k = keyFor(id);
            if (map[k])
                continue;
            map[k] = { key: k, id: id, entry: entryFor(id), pinned: true, windows: [] };
            list.push(map[k]);
        }
        for (const t of ToplevelManager.toplevels.values) {
            if (!t.appId)
                continue;
            const k = keyFor(t.appId);
            if (!map[k]) {
                map[k] = { key: k, id: t.appId, entry: entryFor(t.appId), pinned: false, windows: [] };
                list.push(map[k]);
            }
            map[k].windows.push(t);
        }
        return list;
    }

    readonly property int pinnedCount: apps.filter(a => a.pinned).length
    readonly property bool hasSeparator: pinnedCount > 0 && pinnedCount < apps.length

    // Mitte jedes Icons im unvergrößerten Dock (relativ zum Reihenanfang)
    function baseCenter(index) {
        let x = index * (iconSize + spacing) + iconSize / 2;
        if (hasSeparator && index >= pinnedCount)
            x += separatorWidth + spacing;
        return x;
    }

    readonly property real baseRowWidth: apps.length * iconSize + Math.max(0, apps.length - 1) * spacing + (hasSeparator ? separatorWidth + spacing : 0)

    PowerMenu {
        screenName: root.mainScreen
        textColor: root.textColor
        accent: root.accent
    }

    AudioMenu {
        screenName: root.mainScreen
        textColor: root.textColor
        accent: root.accent
    }

    NetworkMenu {
        screenName: root.mainScreen
        textColor: root.textColor
        accent: root.accent
    }

    Variants {
        model: Quickshell.screens.filter(s => root.dockScreens.includes(s.name))

        PanelWindow {
            id: win

            required property var modelData
            screen: modelData

            anchors {
                bottom: true
                left: true
                right: true
            }
            implicitHeight: 170
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "qs-dock"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

            // Nur Dock bzw. Auslösestreifen fangen die Maus ab, der Rest klickt durch
            mask: Region {
                item: win.revealed ? hitArea : hotzone
            }

            // ── Ein-/Ausblenden ──
            readonly property var hyprMonitor: Hyprland.monitorFor(modelData)
            readonly property var workspace: hyprMonitor ? hyprMonitor.activeWorkspace : null
            readonly property bool workspaceEmpty: workspace ? workspace.toplevels.values.length === 0 : false
            readonly property bool workspaceFullscreen: workspace ? workspace.hasFullscreen : false
            // Die Maske lässt nur Dock bzw. Auslösestreifen durch — jedes Hover im Fenster zählt
            readonly property bool pointerInside: pointer.hovered
            readonly property bool wantShow: !workspaceFullscreen && (pointerInside || workspaceEmpty)

            property bool revealed: false
            onWantShowChanged: {
                if (wantShow) {
                    hideTimer.stop();
                    revealed = true;
                } else {
                    hideTimer.restart();
                }
            }
            Component.onCompleted: revealed = wantShow

            Timer {
                id: hideTimer
                interval: 450
                onTriggered: win.revealed = win.wantShow
            }

            Item {
                id: stage
                anchors.fill: parent

                HoverHandler {
                    id: pointer
                }

                readonly property real baseRowStart: (width - root.baseRowWidth) / 2

                // Auslösestreifen am unteren Rand
                Item {
                    id: hotzone
                    width: root.baseRowWidth + 2 * root.pad + 80
                    height: 3
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                }

                // Bereich, in dem das Dock die Maus hält (inkl. Platz für vergrößerte Icons)
                Item {
                    id: hitArea
                    x: dockBox.x
                    width: dockBox.width
                    y: pointer.hovered ? dockBox.y - root.iconSize * root.magnification - 8 : dockBox.y
                    height: parent.height - y
                }

                Item {
                    id: dockBox
                    width: row.width + 2 * root.pad
                    height: root.iconSize + 2 * root.pad
                    x: (parent.width - width) / 2
                    y: win.revealed ? parent.height - height - 8 : parent.height + 12
                    opacity: win.revealed ? 1 : 0

                    Behavior on y {
                        NumberAnimation {
                            duration: 420
                            easing.type: Easing.OutExpo
                        }
                    }
                    Behavior on opacity {
                        NumberAnimation {
                            duration: 250
                        }
                    }

                    Rectangle {
                        anchors.fill: parent
                        radius: 24
                        color: root.bgColor
                        border.width: 1
                        border.color: root.borderColor
                    }

                    Row {
                        id: row
                        height: root.iconSize
                        spacing: root.spacing
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: root.pad
                        anchors.horizontalCenter: parent.horizontalCenter

                        Repeater {
                            model: root.apps

                            delegate: Row {
                                id: slot

                                required property var modelData
                                required property int index

                                spacing: root.spacing
                                anchors.bottom: parent.bottom

                                // Trenner zwischen angehefteten und nur laufenden Apps
                                Item {
                                    visible: root.hasSeparator && slot.index === root.pinnedCount
                                    width: root.separatorWidth
                                    height: root.iconSize
                                    anchors.bottom: parent.bottom
                                    Rectangle {
                                        anchors.centerIn: parent
                                        width: 1
                                        height: parent.height * 0.7
                                        color: root.borderColor
                                    }
                                }

                                DockItem {
                                    anchors.bottom: parent.bottom
                                    app: slot.modelData
                                    screenName: win.modelData.name
                                    iconName: root.iconOverrides[slot.modelData.key] ?? ""
                                    baseSize: root.iconSize
                                    accent: root.accent
                                    textColor: root.textColor
                                    scaleFactor: {
                                        if (!win.revealed || !pointer.hovered)
                                            return 1;
                                        const center = stage.baseRowStart + root.baseCenter(slot.index);
                                        const d = pointer.point.position.x - center;
                                        return 1 + root.magnification * Math.exp(-(d * d) / (2 * root.magnifySigma * root.magnifySigma));
                                    }
                                    onPinToggled: root.togglePin(slot.modelData)
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
