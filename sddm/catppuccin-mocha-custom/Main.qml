//
// Catppuccin Mocha "Mauveine" greeter
// A bold, readable SDDM theme for the HyprSetup rice.
//

import QtQuick 2.0
import SddmComponents 2.0

import "./components"

Rectangle {
    id: root

    property string sansFont: "Noto Sans"
    property string monoFont: "JetBrainsMono Nerd Font"
    property string displayFont: "JetBrainsMono Nerd Font"

    property color cBase: config.primaryDark ? config.primaryDark : "#11111B"
    property color cMantle: "#181825"
    property color cCrust: "#11111B"
    property color cSurface: config.primaryHue3 ? config.primaryHue3 : "#181825"
    property color cSurface0: "#313244"
    property color cSurface1: "#45475A"
    property color cOverlay: config.primaryShade ? config.primaryShade : "#1E1E2E"
    property color cText: config.normalText ? config.normalText : "#CDD6F4"
    property color cSubtext: "#A6ADC8"
    property color cMuted: "#7F849C"
    property color cLavender: config.accentShade ? config.accentShade : "#CBA6F7"
    property color cPink: config.accentLight ? config.accentLight : "#F5C2E7"
    property color cGreen: config.successText ? config.successText : "#A6E3A1"
    property color cRed: config.failureText ? config.failureText : "#F38BA8"
    property color cYellow: config.warningText ? config.warningText : "#F9E2AF"
    property color cTeal: "#94E2D5"
    property color cPeach: "#FAB387"

    property real uiScale: Math.max(0.72, Math.min(width / 1920, height / 1080))
    property real cardWidth: Math.min(root.width * 0.42, 500 * uiScale)
    property real cardHeight: Math.min(root.height * 0.82, 620 * uiScale)
    property real sideMargin: Math.max(56 * uiScale, root.width * 0.07)

    property date now: new Date()
    property string greeting: {
        var h = root.now.getHours();
        if (h < 5) return "Good night";
        if (h < 12) return "Good morning";
        if (h < 18) return "Good afternoon";
        return "Good evening";
    }
    property bool busy: false
    property string statusKind: "idle" // idle | busy | error | ok | info
    property string displayName: userNameBox.text !== "" ? userNameBox.text : (userModel.lastUser ? userModel.lastUser : "there")

    TextConstants { id: textConstants }

    function setStatus(kind, message, color) {
        root.statusKind = kind;
        statusText.text = message;
        statusText.color = color;
    }

    signal tryLogin()

    onTryLogin: {
        if (root.busy)
            return;

        root.busy = true;
        setStatus("busy", "Authenticating...", cLavender);
        var sessionIndex = (typeof sessionBox.index !== "undefined" && sessionBox.index >= 0) ? sessionBox.index : 0;
        sddm.login(userNameBox.text, passwordBox.text, sessionIndex);
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Connections {
        target: sddm

        onLoginSucceeded: {
            root.busy = false;
            setStatus("ok", textConstants.loginSucceeded, cGreen);
            successFlash.restart();
        }

        onLoginFailed: {
            root.busy = false;
            passwordBox.text = "";
            setStatus("error", textConstants.loginFailed + "  —  try again", cRed);
            errorShake.restart();
            passwordBox.focus = true;
        }

        onInformationMessage: {
            root.busy = false;
            setStatus("info", message, cYellow);
        }
    }

    //
    // Wallpaper
    //
    Background {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }

    //
    // Cinematic scrim (keeps wallpaper visible, UI readable)
    //
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#7A0B0B12" }
            GradientStop { position: 0.35; color: "#A811111B" }
            GradientStop { position: 1.0; color: "#EC0B0B12" }
        }
    }

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: "#CC11111B" }
            GradientStop { position: 0.45; color: "#6611111B" }
            GradientStop { position: 1.0; color: "#2211111B" }
        }
    }

    // Subtle vignette edges
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#33000000" }
            GradientStop { position: 0.5; color: "#00000000" }
            GradientStop { position: 1.0; color: "#66000000" }
        }
    }

    //
    // Ambient glows
    //
    Rectangle {
        width: 760 * uiScale
        height: 760 * uiScale
        x: -260 * uiScale
        y: -320 * uiScale
        radius: width / 2
        color: cLavender
        opacity: 0.11
        SequentialAnimation on opacity {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 0.17; duration: 5200; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.10; duration: 5200; easing.type: Easing.InOutSine }
        }
    }

    Rectangle {
        width: 620 * uiScale
        height: 620 * uiScale
        x: root.width * 0.62
        y: root.height * 0.52
        radius: width / 2
        color: cPink
        opacity: 0.07
        SequentialAnimation on opacity {
            running: true
            loops: Animation.Infinite
            NumberAnimation { to: 0.13; duration: 7000; easing.type: Easing.InOutSine }
            NumberAnimation { to: 0.07; duration: 7000; easing.type: Easing.InOutSine }
        }
    }

    Rectangle {
        width: 280 * uiScale
        height: 280 * uiScale
        x: root.width * 0.42
        y: root.height * 0.12
        radius: width / 2
        color: cTeal
        opacity: 0.05
    }

    //
    // Decorative frame lines (gives "riced" structure)
    //
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 28 * uiScale
        anchors.top: parent.top
        anchors.topMargin: 28 * uiScale
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28 * uiScale
        width: 1
        color: "#22CBA6F7"
    }
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 28 * uiScale
        anchors.top: parent.top
        anchors.topMargin: 28 * uiScale
        width: 42 * uiScale
        height: 1
        color: "#55CBA6F7"
    }
    Rectangle {
        anchors.left: parent.left
        anchors.leftMargin: 28 * uiScale
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28 * uiScale
        width: 42 * uiScale
        height: 1
        color: "#55CBA6F7"
    }

    //
    // Hero / left pane
    //
    Item {
        id: hero
        anchors.left: parent.left
        anchors.leftMargin: root.sideMargin
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -10 * uiScale
        width: Math.min(root.width - root.cardWidth - root.sideMargin * 3, 760 * uiScale)
        height: 520 * uiScale

        // Eyebrow
        Row {
            id: eyebrow
            x: 0; y: 0
            spacing: 12 * uiScale
            Rectangle {
                width: 34 * uiScale; height: 2 * uiScale; radius: 1
                color: cPink
                anchors.verticalCenter: parent.verticalCenter
            }
            Text {
                text: "HYPRLAND  /  ARCH LINUX"
                color: cLavender
                font.family: monoFont
                font.pixelSize: 12 * uiScale
                font.bold: true
                font.letterSpacing: 2.2
            }
        }

        Text {
            id: greetLine
            x: 0; y: 34 * uiScale
            text: root.greeting + ","
            color: cSubtext
            font.family: sansFont
            font.pixelSize: 24 * uiScale
        }

        Text {
            id: nameLine
            x: 0; y: 66 * uiScale
            width: parent.width
            text: root.displayName
            color: cText
            font.family: sansFont
            font.pixelSize: 54 * uiScale
            font.bold: true
            elide: Text.ElideRight
        }

        // Big clock
        Row {
            id: clockRow
            x: -2 * uiScale
            y: 148 * uiScale
            spacing: 14 * uiScale

            Text {
                id: clockText
                text: Qt.formatDateTime(root.now, "hh:mm")
                color: cText
                font.family: displayFont
                font.pixelSize: 118 * uiScale
                font.weight: Font.Light
                style: Text.Normal
            }

            Column {
                anchors.top: parent.top
                anchors.topMargin: 24 * uiScale
                spacing: 4 * uiScale
                Text {
                    text: Qt.formatDateTime(root.now, "ss")
                    color: cMuted
                    font.family: monoFont
                    font.pixelSize: 22 * uiScale
                }
                Text {
                    text: Qt.formatDateTime(root.now, "AP")
                    color: cLavender
                    font.family: monoFont
                    font.pixelSize: 18 * uiScale
                    font.bold: true
                    font.letterSpacing: 1.5
                }
            }
        }

        // Date
        Text {
            x: 0; y: 292 * uiScale
            text: Qt.formatDateTime(root.now, "dddd, MMMM d yyyy")
            color: cText
            font.family: sansFont
            font.pixelSize: 24 * uiScale
        }

        // Accent rule
        Rectangle {
            x: 0; y: 338 * uiScale
            width: Math.min(parent.width * 0.62, 420 * uiScale)
            height: 1
            color: "#33CDD6F4"
            Rectangle {
                width: 84 * uiScale; height: 2; radius: 1
                anchors.verticalCenter: parent.verticalCenter
                color: cLavender
            }
        }

        // Context pills
        Row {
            x: 0; y: 360 * uiScale
            spacing: 10 * uiScale

            Rectangle {
                width: hostLabel.implicitWidth + 24 * uiScale
                height: 30 * uiScale
                radius: 15 * uiScale
                color: "#221E1E2E"
                border.color: "#44CBA6F7"
                border.width: 1
                Text {
                    id: hostLabel
                    anchors.centerIn: parent
                    text: "󰟀  " + sddm.hostName
                    color: cSubtext
                    font.family: monoFont
                    font.pixelSize: 11 * uiScale
                }
            }

            Rectangle {
                width: sessionPill.implicitWidth + 24 * uiScale
                height: 30 * uiScale
                radius: 15 * uiScale
                color: "#221E1E2E"
                border.color: "#44F5C2E7"
                border.width: 1
                Text {
                    id: sessionPill
                    anchors.centerIn: parent
                    text: "󰍹  " + (sessionModel.lastIndex >= 0 ? "session ready" : "session")
                    color: cSubtext
                    font.family: monoFont
                    font.pixelSize: 11 * uiScale
                }
            }
        }

        Text {
            x: 0; y: 416 * uiScale
            text: "authenticate to enter your workspace"
            color: cMuted
            font.family: monoFont
            font.pixelSize: 12 * uiScale
            font.letterSpacing: 0.4
        }
    }

    //
    // Login panel
    //
    Item {
        id: cardWrap
        x: root.width - root.sideMargin - root.cardWidth
        y: (root.height - root.cardHeight) / 2
        width: root.cardWidth
        height: root.cardHeight

        transform: Translate { id: cardShakeX; x: 0 }

        // Shadow / depth
        Rectangle {
            anchors.fill: card
            anchors.margins: -1
            anchors.topMargin: 10 * uiScale
            radius: card.radius + 1
            color: "#66000000"
        }

        Rectangle {
            id: card
            anchors.fill: parent
            radius: 26 * uiScale
            color: "#D4141420"
            border.color: root.statusKind === "error" ? "#88F38BA8" : "#55CBA6F7"
            border.width: 1

            Behavior on border.color { ColorAnimation { duration: 180 } }

            // Top accent line
            Rectangle {
                x: 28 * uiScale; y: 0
                width: parent.width - 56 * uiScale
                height: 2 * uiScale
                radius: 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#00CBA6F7" }
                    GradientStop { position: 0.2; color: cLavender }
                    GradientStop { position: 0.8; color: cPink }
                    GradientStop { position: 1.0; color: "#00F5C2E7" }
                }
                opacity: 0.9
            }

            // Subtle inner panel
            Rectangle {
                anchors.fill: parent
                anchors.margins: 1
                radius: parent.radius - 1
                color: "transparent"
                border.color: "#11FFFFFF"
                border.width: 1
            }

            Column {
                id: cardContent
                anchors.fill: parent
                anchors.leftMargin: 34 * uiScale
                anchors.rightMargin: 34 * uiScale
                anchors.topMargin: 30 * uiScale
                anchors.bottomMargin: 28 * uiScale
                spacing: 0

                // Header
                Item {
                    width: parent.width
                    height: 54 * uiScale

                    Row {
                        spacing: 10 * uiScale
                        anchors.verticalCenter: parent.verticalCenter
                        Rectangle {
                            width: 10 * uiScale; height: 10 * uiScale; radius: 5 * uiScale
                            color: root.busy ? cYellow : (root.statusKind === "error" ? cRed : cGreen)
                            anchors.verticalCenter: parent.verticalCenter
                            SequentialAnimation on opacity {
                                running: root.busy
                                loops: Animation.Infinite
                                NumberAnimation { to: 0.25; duration: 500 }
                                NumberAnimation { to: 1.0; duration: 500 }
                            }
                        }
                        Column {
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 2 * uiScale
                            Text {
                                text: "WELCOME BACK"
                                color: cText
                                font.family: monoFont
                                font.pixelSize: 12 * uiScale
                                font.bold: true
                                font.letterSpacing: 2.0
                            }
                            Text {
                                text: "sign in to " + sddm.hostName
                                color: cMuted
                                font.family: sansFont
                                font.pixelSize: 12 * uiScale
                            }
                        }
                    }

                    Rectangle {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: badgeText.implicitWidth + 20 * uiScale
                        height: 26 * uiScale
                        radius: 13 * uiScale
                        color: "#22CBA6F7"
                        border.color: "#44CBA6F7"
                        border.width: 1
                        Text {
                            id: badgeText
                            anchors.centerIn: parent
                            text: "MOCHA"
                            color: cLavender
                            font.family: monoFont
                            font.pixelSize: 10 * uiScale
                            font.bold: true
                            font.letterSpacing: 1.5
                        }
                    }
                }

                Item { width: 1; height: 22 * uiScale }

                // Username
                Text {
                    text: "USERNAME"
                    color: cSubtext
                    font.family: monoFont
                    font.pixelSize: 11 * uiScale
                    font.bold: true
                    font.letterSpacing: 1.4
                }
                Item { width: 1; height: 8 * uiScale }
                Rectangle {
                    width: parent.width
                    height: 50 * uiScale
                    radius: 12 * uiScale
                    color: "#1A1A25"
                    border.color: userNameBox.focus ? cLavender : "#3A3548"
                    border.width: userNameBox.focus ? 2 : 1
                    Behavior on border.color { ColorAnimation { duration: 120 } }

                    Text {
                        x: 14 * uiScale
                        anchors.verticalCenter: parent.verticalCenter
                        text: ""
                        color: userNameBox.focus ? cLavender : cMuted
                        font.family: monoFont
                        font.pixelSize: 14 * uiScale
                    }

                    TextBox {
                        id: userNameBox
                        anchors.fill: parent
                        anchors.leftMargin: 38 * uiScale
                        anchors.rightMargin: 10 * uiScale
                        anchors.topMargin: 2
                        anchors.bottomMargin: 2
                        color: "transparent"
                        borderColor: "transparent"
                        focusColor: "transparent"
                        hoverColor: "transparent"
                        textColor: cText
                        font.family: sansFont
                        font.pixelSize: 16 * uiScale

                        KeyNavigation.tab: passwordBox
                        KeyNavigation.backtab: loginButton
                        Keys.onReturnPressed: passwordBox.focus = true
                    }
                }

                Item { width: 1; height: 18 * uiScale }

                // Password
                Text {
                    text: "PASSWORD"
                    color: cSubtext
                    font.family: monoFont
                    font.pixelSize: 11 * uiScale
                    font.bold: true
                    font.letterSpacing: 1.4
                }
                Item { width: 1; height: 8 * uiScale }
                Rectangle {
                    width: parent.width
                    height: 50 * uiScale
                    radius: 12 * uiScale
                    color: "#1A1A25"
                    border.color: passwordBox.focus ? cLavender : "#3A3548"
                    border.width: passwordBox.focus ? 2 : 1
                    Behavior on border.color { ColorAnimation { duration: 120 } }

                    Text {
                        x: 14 * uiScale
                        anchors.verticalCenter: parent.verticalCenter
                        text: ""
                        color: passwordBox.focus ? cLavender : cMuted
                        font.family: monoFont
                        font.pixelSize: 14 * uiScale
                    }

                    PasswordBox {
                        id: passwordBox
                        anchors.fill: parent
                        anchors.leftMargin: 38 * uiScale
                        anchors.rightMargin: 10 * uiScale
                        anchors.topMargin: 2
                        anchors.bottomMargin: 2
                        color: "transparent"
                        borderColor: "transparent"
                        focusColor: "transparent"
                        hoverColor: "transparent"
                        textColor: cText
                        font.family: sansFont
                        font.pixelSize: 16 * uiScale
                        focus: true

                        image: "images/ic_warning_white_24px.svg"
                        tooltipEnabled: true
                        tooltipText: textConstants.capslockWarning
                        tooltipFG: cText
                        tooltipBG: "#313244"

                        KeyNavigation.tab: sessionBox
                        KeyNavigation.backtab: userNameBox

                        Keys.onPressed: {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                root.tryLogin();
                                event.accepted = true;
                            }
                        }
                    }
                }

                // Spacer / hint area
                Item {
                    width: parent.width
                    height: 18 * uiScale
                }

                // Session / layout row
                Row {
                    width: parent.width
                    height: 68 * uiScale
                    spacing: 14 * uiScale

                    Item {
                        width: (parent.width - 14 * uiScale) / 2
                        height: parent.height
                        Text {
                            text: "SESSION"
                            color: cSubtext
                            font.family: monoFont
                            font.pixelSize: 10 * uiScale
                            font.bold: true
                            font.letterSpacing: 1.4
                        }
                        ComboBox {
                            id: sessionBox
                            y: 20 * uiScale
                            width: parent.width
                            height: 42 * uiScale
                            model: sessionModel
                            index: sessionModel.lastIndex
                            color: "#1A1A25"
                            borderColor: activeFocus ? cLavender : "#3A3548"
                            focusColor: cLavender
                            hoverColor: cPink
                            textColor: cText
                            menuColor: "#F0181825"
                            font.family: sansFont
                            font.pixelSize: 14 * uiScale
                            arrowIcon: "images/ic_arrow_drop_down_white_24px.svg"
                            arrowColor: cLavender
                            KeyNavigation.tab: layoutBox
                            KeyNavigation.backtab: passwordBox
                        }
                    }

                    Item {
                        width: (parent.width - 14 * uiScale) / 2
                        height: parent.height
                        Text {
                            text: "LAYOUT"
                            color: cSubtext
                            font.family: monoFont
                            font.pixelSize: 10 * uiScale
                            font.bold: true
                            font.letterSpacing: 1.4
                        }
                        LayoutBox {
                            id: layoutBox
                            y: 20 * uiScale
                            width: parent.width
                            height: 42 * uiScale
                            color: "#1A1A25"
                            borderColor: activeFocus ? cLavender : "#3A3548"
                            focusColor: cLavender
                            hoverColor: cPink
                            textColor: cText
                            menuColor: "#F0181825"
                            font.family: sansFont
                            font.pixelSize: 14 * uiScale
                            arrowIcon: "images/ic_arrow_drop_down_white_24px.svg"
                            arrowColor: cLavender

                            KeyNavigation.tab: loginButton
                            KeyNavigation.backtab: sessionBox
                        }
                    }
                }

                Item { width: 1; height: 22 * uiScale }

                // Login button
                Rectangle {
                    id: loginButton
                    width: parent.width
                    height: 52 * uiScale
                    radius: 14 * uiScale
                    property bool hovered: loginMouse.containsMouse
                    property bool pressed: loginMouse.pressed
                    scale: pressed ? 0.995 : 1.0
                    Behavior on scale { NumberAnimation { duration: 80 } }

                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0.0; color: loginButton.hovered ? "#D8B8FF" : cLavender }
                        GradientStop { position: 1.0; color: loginButton.hovered ? "#F7D0EA" : cPink }
                    }

                    border.color: loginButton.activeFocus ? cText : "#33FFFFFF"
                    border.width: loginButton.activeFocus ? 2 : 1

                    Row {
                        anchors.centerIn: parent
                        spacing: 10 * uiScale
                        Text {
                            text: root.busy ? "Signing in..." : "Enter workspace"
                            color: "#181825"
                            font.family: sansFont
                            font.pixelSize: 16 * uiScale
                            font.bold: true
                        }
                        Text {
                            visible: !root.busy
                            text: "→"
                            color: "#181825"
                            font.family: sansFont
                            font.pixelSize: 18 * uiScale
                            font.bold: true
                        }
                    }

                    MouseArea {
                        id: loginMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.tryLogin()
                    }

                    KeyNavigation.tab: userNameBox
                    KeyNavigation.backtab: layoutBox
                    Keys.onReturnPressed: root.tryLogin()
                    Keys.onSpacePressed: root.tryLogin()
                }

                Item { width: 1; height: 14 * uiScale }

                // Status line
                Item {
                    width: parent.width
                    height: 24 * uiScale

                    Text {
                        id: statusText
                        anchors.centerIn: parent
                        width: parent.width
                        text: textConstants.prompt
                        color: cSubtext
                        font.family: sansFont
                        font.pixelSize: 13 * uiScale
                        horizontalAlignment: Text.AlignHCenter
                        elide: Text.ElideRight
                    }
                }

                Item { width: 1; height: 6 * uiScale }

                // Busy/progress bar
                Rectangle {
                    id: busyTrack
                    width: parent.width
                    height: 3 * uiScale
                    radius: 2 * uiScale
                    color: "#22CDD6F4"
                    opacity: root.busy ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 150 } }

                    Rectangle {
                        id: busyFill
                        height: parent.height
                        width: 80 * uiScale
                        radius: parent.radius
                        x: 0
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "transparent" }
                            GradientStop { position: 0.5; color: cLavender }
                            GradientStop { position: 1.0; color: cPink }
                        }
                        SequentialAnimation on x {
                            running: root.busy
                            loops: Animation.Infinite
                            NumberAnimation { from: -busyFill.width; to: busyTrack.width; duration: 1200; easing.type: Easing.InOutQuad }
                        }
                    }
                }

                Item { width: 1; height: 10 * uiScale }

                Text {
                    width: parent.width
                    text: "tip: press Enter to sign in"
                    color: cMuted
                    font.family: monoFont
                    font.pixelSize: 10 * uiScale
                    horizontalAlignment: Text.AlignHCenter
                    opacity: 0.8
                }
            }
        }

        // Error shake animation on the card
        SequentialAnimation {
            id: errorShake
            running: false
            NumberAnimation { target: cardShakeX; property: "x"; to: -10 * uiScale; duration: 45 }
            NumberAnimation { target: cardShakeX; property: "x"; to: 10 * uiScale; duration: 45 }
            NumberAnimation { target: cardShakeX; property: "x"; to: -6 * uiScale; duration: 40 }
            NumberAnimation { target: cardShakeX; property: "x"; to: 6 * uiScale; duration: 40 }
            NumberAnimation { target: cardShakeX; property: "x"; to: 0; duration: 50 }
            ScriptAction { script: statusPulse.restart() }
        }

        SequentialAnimation {
            id: statusPulse
            running: false
            NumberAnimation { target: statusText; property: "opacity"; from: 0.3; to: 1.0; duration: 220 }
        }

        SequentialAnimation {
            id: successFlash
            running: false
            NumberAnimation { target: statusText; property: "opacity"; from: 0.4; to: 1.0; duration: 200 }
        }
    }

    //
    // Power controls
    //
    Row {
        id: powerRow
        anchors.right: cardWrap.right
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 34 * uiScale
        spacing: 10 * uiScale

        PowerChip {
            id: suspendChip
            label: "SLEEP"
            glyph: "󰤄"
            accent: cYellow
            scaleFactor: root.uiScale
            onClicked: sddm.suspend()
            KeyNavigation.tab: rebootChip
            KeyNavigation.backtab: loginButton
        }

        PowerChip {
            id: rebootChip
            label: "RESTART"
            glyph: "󰜉"
            accent: cTeal
            scaleFactor: root.uiScale
            onClicked: sddm.reboot()
            KeyNavigation.tab: powerOffChip
            KeyNavigation.backtab: suspendChip
        }

        PowerChip {
            id: powerOffChip
            label: "POWER OFF"
            glyph: "⏻"
            accent: cRed
            scaleFactor: root.uiScale
            onClicked: sddm.powerOff()
            KeyNavigation.tab: userNameBox
            KeyNavigation.backtab: rebootChip
        }
    }

    // Footer
    Text {
        anchors.left: hero.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 38 * uiScale
        text: "SDDM  •  CATPPUCCIN MOCHA  •  HYPRSETUP"
        color: "#55CDD6F4"
        font.family: monoFont
        font.pixelSize: 10 * uiScale
        font.letterSpacing: 1.8
    }

    // Small version/session hint (right of footer, subtle)
    Text {
        anchors.left: hero.left
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 22 * uiScale
        text: "select session / layout, then sign in"
        color: "#44A6ADC8"
        font.family: monoFont
        font.pixelSize: 9 * uiScale
        font.letterSpacing: 0.8
    }

    Component.onCompleted: {
        var last = "";
        try { last = userModel.lastUser ? userModel.lastUser : ""; } catch (e) { last = ""; }
        userNameBox.text = last;
        if (userNameBox.text === "")
            userNameBox.focus = true;
        else
            passwordBox.focus = true;
    }
}
