// SDDM-Login im Stil des Desktops: Tokyo Night, macOS-Sperrbildschirm.
// Uhr oben, Avatar + Passwort-Pille unten, Blur blendet beim ersten Tastendruck ein.
// Testen ohne Abmelden: sddm-greeter-qt6 --test-mode --theme <dieser Ordner>

import QtQuick
import QtQuick.Effects

Rectangle {
    id: root

    // Tokyo Night — gleiche Werte wie hypr/conf.d/colors.conf
    readonly property color bg: "#1a1b26"
    readonly property color text: "#c0caf5"
    readonly property color subtext: "#9aa5ce"
    readonly property color blue: "#7aa2f7"
    readonly property color purple: "#bb9af7"
    readonly property color red: "#f7768e"

    readonly property string uiFont: "Inter"
    readonly property string iconFont: "JetBrainsMono Nerd Font"

    // Erst scharfer Hintergrund, bei Interaktion weichgezeichnet — wie bei macOS
    property bool awake: false
    property int userIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property bool busy: false

    width: 1920
    height: 1080
    color: bg

    function userData(role) {
        return userModel.data(userModel.index(userIndex, 0), role);
    }

    function sessionName() {
        return sessionModel.data(sessionModel.index(sessionIndex, 0), Qt.UserRole + 4) || "";
    }

    function login() {
        if (busy || password.text.length === 0)
            return;
        busy = true;
        sddm.login(userData(Qt.UserRole + 1), password.text, sessionIndex);
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.busy = false;
            password.text = "";
            errorText.visible = true;
            shake.restart();
        }
        function onLoginSucceeded() {
            fadeOut.start();
        }
    }

    // --- Hintergrund ---
    Image {
        id: wallpaper
        anchors.fill: parent
        source: config.background || "background.jpg"
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: 2560
        asynchronous: false
        visible: false
    }

    MultiEffect {
        anchors.fill: parent
        source: wallpaper
        blurEnabled: true
        blurMax: 64
        blur: root.awake ? 0.9 : 0.0
        brightness: root.awake ? -0.12 : 0.0
        saturation: root.awake ? 0.15 : 0.0

        Behavior on blur { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
        Behavior on brightness { NumberAnimation { duration: 450 } }
    }

    // Leichte Abdunklung oben/unten, damit Uhr und Pille lesbar bleiben
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.1, 0.1, 0.15, 0.35) }
            GradientStop { position: 0.4; color: "transparent" }
            GradientStop { position: 0.75; color: "transparent" }
            GradientStop { position: 1.0; color: Qt.rgba(0.1, 0.1, 0.15, 0.45) }
        }
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        onPositionChanged: root.awake = true
        onClicked: {
            root.awake = true;
            password.forceActiveFocus();
        }
    }

    // --- Uhr ---
    Column {
        visible: primaryScreen
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.1
        spacing: 0

        Text {
            id: dateText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Qt.rgba(1, 1, 1, 0.85)
            font.family: root.uiFont
            font.pixelSize: Math.round(root.height * 0.022)
            font.weight: Font.DemiBold
        }
        Text {
            id: timeText
            anchors.horizontalCenter: parent.horizontalCenter
            color: Qt.rgba(1, 1, 1, 0.9)
            font.family: "Inter Display"
            font.pixelSize: Math.round(root.height * 0.13)
            font.weight: Font.Bold
            font.letterSpacing: -2
        }

        Timer {
            interval: 1000
            running: true
            repeat: true
            triggeredOnStart: true
            onTriggered: {
                const now = new Date();
                const de = Qt.locale("de_DE");
                dateText.text = now.toLocaleDateString(de, "dddd, d. MMMM");
                timeText.text = now.toLocaleTimeString(de, "HH:mm");
            }
        }
    }

    // --- Anmeldung ---
    Column {
        id: loginBox
        visible: primaryScreen
        anchors.horizontalCenter: parent.horizontalCenter
        y: parent.height * 0.62
        spacing: 14

        // Avatar: Bild aus FacesDir, sonst Initiale auf Verlauf. Klick wechselt den Nutzer.
        Item {
            width: 96
            height: 96
            anchors.horizontalCenter: parent.horizontalCenter

            Rectangle {
                id: avatarBg
                anchors.fill: parent
                radius: width / 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: root.blue }
                    GradientStop { position: 1.0; color: root.purple }
                }
                border.width: 1
                border.color: Qt.rgba(1, 1, 1, 0.25)

                Text {
                    anchors.centerIn: parent
                    visible: avatarImg.status !== Image.Ready
                    text: (root.userData(Qt.UserRole + 2) || root.userData(Qt.UserRole + 1) || "?").charAt(0).toUpperCase()
                    color: "white"
                    font.family: root.uiFont
                    font.pixelSize: 42
                    font.weight: Font.DemiBold
                }
            }

            Image {
                id: avatarImg
                anchors.fill: parent
                source: root.userData(Qt.UserRole + 4) || ""
                fillMode: Image.PreserveAspectCrop
                visible: false
            }
            Rectangle {
                id: avatarMask
                anchors.fill: parent
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: parent
                source: avatarImg
                visible: avatarImg.status === Image.Ready
                maskEnabled: true
                maskSource: avatarMask
            }

            MouseArea {
                anchors.fill: parent
                enabled: userModel.count > 1
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: {
                    root.userIndex = (root.userIndex + 1) % userModel.count;
                    password.text = "";
                    password.forceActiveFocus();
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.userData(Qt.UserRole + 2) || root.userData(Qt.UserRole + 1) || ""
            color: "white"
            font.family: root.uiFont
            font.pixelSize: 20
            font.weight: Font.DemiBold
        }

        // Passwort-Pille aus Milchglas
        Rectangle {
            id: pill
            width: 260
            height: 36
            radius: height / 2
            anchors.horizontalCenter: parent.horizontalCenter
            color: Qt.rgba(26 / 255, 27 / 255, 38 / 255, 0.45)
            border.width: 1
            border.color: errorText.visible ? Qt.rgba(247 / 255, 118 / 255, 142 / 255, 0.7)
                        : password.activeFocus ? Qt.rgba(122 / 255, 162 / 255, 247 / 255, 0.55)
                        : Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.2)

            Behavior on border.color { ColorAnimation { duration: 150 } }

            transform: Translate { id: shakeX }

            TextInput {
                id: password
                anchors.left: parent.left
                anchors.right: submit.left
                anchors.leftMargin: 16
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                echoMode: TextInput.Password
                passwordCharacter: "●"
                color: "white"
                selectionColor: root.blue
                font.family: root.uiFont
                font.pixelSize: 14
                font.letterSpacing: 1
                clip: true
                focus: true
                enabled: !root.busy

                onTextChanged: {
                    root.awake = true;
                    if (text.length > 0)
                        errorText.visible = false;
                }
                Keys.onReturnPressed: root.login()
                Keys.onEnterPressed: root.login()
                Keys.onEscapePressed: text = ""
                Keys.onPressed: root.awake = true

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: password.text.length === 0
                    text: "Passwort eingeben"
                    color: Qt.rgba(1, 1, 1, 0.55)
                    font.family: root.uiFont
                    font.pixelSize: 14
                }
            }

            // Pfeil-Knopf wie bei macOS, erscheint erst mit Eingabe
            Rectangle {
                id: submit
                width: 26
                height: 26
                radius: 13
                anchors.right: parent.right
                anchors.rightMargin: 5
                anchors.verticalCenter: parent.verticalCenter
                color: submitArea.containsMouse ? Qt.rgba(1, 1, 1, 0.35) : Qt.rgba(1, 1, 1, 0.2)
                opacity: password.text.length > 0 ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 150 } }

                Text {
                    anchors.centerIn: parent
                    text: root.busy ? "󰔟" : "󰁔"
                    color: "white"
                    font.family: root.iconFont
                    font.pixelSize: 15
                }
                MouseArea {
                    id: submitArea
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.login()
                }
            }
        }

        Text {
            id: errorText
            anchors.horizontalCenter: parent.horizontalCenter
            visible: false
            text: "Falsches Passwort"
            color: root.red
            font.family: root.uiFont
            font.pixelSize: 13
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: keyboard.capsLock && !errorText.visible
            text: "󰪛  Feststelltaste aktiv"
            color: Qt.rgba(1, 1, 1, 0.7)
            font.family: root.iconFont
            font.pixelSize: 12
        }
    }

    SequentialAnimation {
        id: shake
        loops: 1
        NumberAnimation { target: shakeX; property: "x"; to: -12; duration: 50 }
        NumberAnimation { target: shakeX; property: "x"; to: 12; duration: 70 }
        NumberAnimation { target: shakeX; property: "x"; to: -8; duration: 60 }
        NumberAnimation { target: shakeX; property: "x"; to: 6; duration: 60 }
        NumberAnimation { target: shakeX; property: "x"; to: 0; duration: 50 }
    }

    // --- Unten: Sitzung links, Energie-Knöpfe mittig ---
    Row {
        visible: primaryScreen
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 36
        spacing: 36

        PowerButton { icon: "󰤄"; label: "Ruhezustand"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
        PowerButton { icon: "󰜉"; label: "Neustart"; visible: sddm.canReboot; onClicked: sddm.reboot() }
        PowerButton { icon: "󰐥"; label: "Ausschalten"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }

    Rectangle {
        visible: primaryScreen && sessionModel.count > 0
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 28
        height: 30
        width: sessionLabel.implicitWidth + 28
        radius: 15
        color: sessionArea.containsMouse ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(26 / 255, 27 / 255, 38 / 255, 0.4)
        border.width: 1
        border.color: Qt.rgba(192 / 255, 202 / 255, 245 / 255, 0.15)

        Text {
            id: sessionLabel
            anchors.centerIn: parent
            text: "  " + root.sessionName()
            color: Qt.rgba(1, 1, 1, 0.85)
            font.family: root.iconFont
            font.pixelSize: 12
        }
        MouseArea {
            id: sessionArea
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.sessionIndex = (root.sessionIndex + 1) % sessionModel.count;
                password.forceActiveFocus();
            }
        }
    }

    Rectangle {
        id: blackout
        anchors.fill: parent
        color: "black"
        opacity: 0
        NumberAnimation on opacity { id: fadeOut; running: false; to: 1; duration: 300 }
    }

    Component.onCompleted: {
        if (primaryScreen)
            password.forceActiveFocus();
    }
}
