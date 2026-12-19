import QtQuick
import QtQuick.Shapes
import Qt5Compat.GraphicalEffects
import QtMultimedia
import Qt.labs.folderlistmodel
import SddmComponents 2.0

Item {
    // Wayland Cursor Fix
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.ArrowCursor
        z: -1
    }
    id: root
    property date now: new Date()
    width: Screen.width; height: Screen.height
    readonly property real s: height / 1080

    // Colors
    readonly property color fg:         "#fdfaf2" 
    readonly property color gold:       "#c9a063" 
    readonly property color orbitClr:    "#ffffff" 
    
    // Quickshell
    property bool isQuickshell: typeof sddm === "undefined" || sddm.hostName === undefined

    // State
    property int  userIndex:    (typeof userModel !== "undefined" && userModel.lastIndex >= 0) ? userModel.lastIndex : 0
    property int  sessionIndex: (typeof sessionModel !== "undefined" && sessionModel.lastIndex >= 0) ? sessionModel.lastIndex : 0
    property bool sessionMenuOpen: false
    property bool interactionMode: false
    // Unlock flourish: verifying plays while the password is checked,
    // unlocking plays the exit once the shim reports success.
    property bool verifying: false
    property bool unlocking: false
    // One timeline each so every piece moves together: gather 0..1 while the
    // password is checked, exit 0..1 once it is accepted. Only opacity and
    // scale ride them, so no text re-layout per frame.
    property real gather: 0
    property real exit: 0
    property real focusFade: root.interactionMode ? 0.15 : 1.0
    Behavior on focusFade { NumberAnimation { duration: 600; easing.type: Easing.InOutQuad } }

    NumberAnimation {
        id: gatherIn
        target: root; property: "gather"; to: 1; duration: 460; easing.type: Easing.InOutCubic
        onFinished: if (root.verifying) root.sendLogin()
    }
    NumberAnimation { id: gatherOut; target: root; property: "gather"; to: 0; duration: 340; easing.type: Easing.OutCubic }
    NumberAnimation { id: exitAnim; target: root; property: "exit"; to: 1; duration: 140; easing.type: Easing.OutQuad }

    // Lock-in: everything rises a little and fades up from black.
    property real enter: 0
    NumberAnimation { id: enterAnim; target: root; property: "enter"; from: 0; to: 1; duration: 650; easing.type: Easing.OutCubic }
    opacity: root.enter
    transform: Translate { y: (1 - root.enter) * 70 * root.s }

    TextConstants { id: textConstants }

    FontLoader {
        id: titleFont
        source: "font/Cinzel-Bold.ttf"
    }

    // Helpers
    ListView { 
        id: sessionHelper; model: typeof sessionModel !== "undefined" ? sessionModel : null; currentIndex: root.sessionIndex; opacity: 0; width: 1; height: 1; z: -100
        delegate: Item { property string sName: model.name || "" }
    }
    
    ListView { 
        id: userHelper; model: typeof userModel !== "undefined" ? userModel : null; currentIndex: root.userIndex; opacity: 0; width: 1; height: 1; z: -100
        delegate: Item { 
            property string uName: model.realName || model.name || ""
            property string uLogin: model.name || "" 
        } 
    }

    // Background
    Rectangle { anchors.fill: parent; color: "#000000"; z: -1000 }
    
    MediaPlayer { 
        id: player; source: "bg.mp4"; videoOutput: bgVideo; loops: MediaPlayer.Infinite
        Component.onCompleted: player.play()
    }
    
    VideoOutput { id: bgVideo; anchors.fill: parent; fillMode: VideoOutput.PreserveAspectCrop; z: -500 }
    
    Rectangle { 
        id: dimOverlay
        anchors.fill: parent; z: -300
        color: "#000000"
        opacity: root.interactionMode ? 0.75 : 0.4
        Behavior on opacity { NumberAnimation { duration: 800; easing.type: Easing.InOutQuad } }
    }

    // Clock
    Item {
        id: cornerClock
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top; anchors.topMargin: 102 * s
        width: clockRow.implicitWidth; height: clockRow.implicitHeight; z: 1000
        opacity: root.interactionMode ? 0.3 : 1.0
        Behavior on opacity { NumberAnimation { duration: 600 } }
        
        Row {
            id: clockRow
            spacing: 14 * s
            Text {
                id: hhLab
                text: Qt.formatTime(new Date(), "HH:mm")
                font.family: titleFont.name; font.pixelSize: 78 * s; font.letterSpacing: 5 * s; color: root.fg
                layer.enabled: true; layer.effect: DropShadow { color: "#aa000000"; radius: 10 }
            }
            Rectangle { width: 1.4 * s; height: 48 * s; color: root.gold; opacity: 0.8; anchors.verticalCenter: parent.verticalCenter }
            Column {
                anchors.verticalCenter: parent.verticalCenter; spacing: 1 * s
                Text { text: Qt.formatDate(root.now, "dddd").toUpperCase(); font.family: titleFont.name; font.pixelSize: 17 * s; font.letterSpacing: 4 * s; color: root.gold }
                Text { text: Qt.formatDate(root.now, "MMM dd").toUpperCase(); font.family: titleFont.name; font.pixelSize: 12 * s; font.letterSpacing: 3 * s; color: root.fg; opacity: 0.6 }
            }
        }
        Timer { 
            interval: 1000; running: true; repeat: true
            onTriggered: { root.now = new Date(); hhLab.text = Qt.formatTime(root.now, "HH:mm") }
        }
    }

    // Battery percent under the clock (Quickshell lock only).
    Loader { id: batSource; active: typeof sddm !== "undefined" && sddm.fingerprintHint === true; source: "QsBattery.qml" }
    Text {
        id: batText
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: cornerClock.bottom; anchors.topMargin: 10 * s
        visible: text !== ""; z: 1000
        opacity: root.interactionMode ? 0.3 : 0.85
        Behavior on opacity { NumberAnimation { duration: 600 } }
        text: batSource.item && batSource.item.label !== "" ? (batSource.item.status === "Charging" ? "⚡ " : "") + batSource.item.label : ""
        font.family: titleFont.name; font.pixelSize: 24 * s; font.letterSpacing: 4 * s; color: root.fg
    }

    // Active iris timers (countdown / pomodoro / stopwatch), under the clock.
    Loader { id: timerSource; active: typeof sddm !== "undefined" && sddm.fingerprintHint === true; source: "QsTimer.qml" }
    Column {
        id: timerPanel
        readonly property var rows: timerSource.item ? timerSource.item.rows : []
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: batText.visible ? batText.bottom : cornerClock.bottom; anchors.topMargin: 20 * s
        spacing: 10 * s; z: 1000
        opacity: rows.length === 0 ? 0 : (root.interactionMode ? 0.3 : 1.0)
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 600 } }

        Repeater {
            model: timerPanel.rows
            delegate: Column {
                required property var modelData
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 2 * s
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: "✦  " + modelData.label + "  ✦"
                    font.family: titleFont.name; font.pixelSize: 15 * s; font.letterSpacing: 5 * s; color: root.gold
                }
                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: modelData.text
                    font.family: titleFont.name; font.pixelSize: 40 * s; font.letterSpacing: 4 * s; color: root.fg
                    layer.enabled: true; layer.effect: DropShadow { color: "#aa000000"; radius: 8 }
                }
            }
        }
    }

    // Logo
    Image {
        id: mainLogo
        source: "logo.png"
        width: 650 * s; fillMode: Image.PreserveAspectFit; anchors.centerIn: parent
        opacity: (root.focusFade + (1 - root.focusFade) * root.gather) * (1 - root.exit); z: 100
        scale: 1 + 0.05 * root.gather + 0.3 * root.exit
    }
    // Glow rendered once (cached) and faded in, instead of switching a layer on.
    Glow {
        anchors.fill: mainLogo; source: mainLogo; cached: true; z: 99
        color: root.gold; radius: 24; samples: 49; spread: 0.25
        scale: mainLogo.scale
        opacity: root.gather * (1 - root.exit)
        visible: opacity > 0
    }

    // Interface
    Item {
        id: promptZone
        anchors.bottom: parent.bottom; anchors.bottomMargin: 150 * s
        anchors.horizontalCenter: parent.horizontalCenter
        width: 800 * s; height: 260 * s; z: 200
        opacity: (1 - root.exit) * (1 - root.menuFade)

        // Wrong password: a short horizontal shake.
        transform: Translate { id: shakeShift }
        SequentialAnimation {
            id: shakeAnim
            NumberAnimation { target: shakeShift; property: "x"; to: -18 * s; duration: 50 }
            NumberAnimation { target: shakeShift; property: "x"; to: 14 * s; duration: 70 }
            NumberAnimation { target: shakeShift; property: "x"; to: -8 * s; duration: 60 }
            NumberAnimation { target: shakeShift; property: "x"; to: 0; duration: 60 }
        }

        Item {
            id: startPrompt
            anchors.fill: parent; opacity: root.interactionMode ? 0 : 1.0; visible: opacity > 0
            scale: startMa.containsMouse ? 1.05 : 1.0
            Behavior on opacity { NumberAnimation { duration: 400 } }
            Behavior on scale { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }

            Item {
                id: startOrbit
                anchors.centerIn: parent; width: 320 * s; height: 90 * s; rotation: -10
                Shape {
                    anchors.fill: parent; opacity: 0.15
                    ShapePath {
                        strokeWidth: 1.2; strokeColor: root.orbitClr; fillColor: "transparent"; capStyle: ShapePath.RoundCap
                        PathAngleArc { centerX: 160 * s; centerY: 45 * s; radiusX: 160 * s; radiusY: 45 * s; startAngle: 0; sweepAngle: 360 }
                    }
                }
                Rectangle {
                    width: 6 * s; height: 6 * s; radius: 3 * s; color: root.orbitClr; opacity: 0.6
                    property real t: 0
                    NumberAnimation on t { from: 0; to: Math.PI * 2; duration: 9000; loops: Animation.Infinite; running: !root.interactionMode }
                    x: (160 * s) + (160 * s * Math.cos(t)) - (width / 2); y: (45 * s) + (45 * s * Math.sin(t)) - (height / 2)
                }
            }
            Text {
                text: "START"; font.family: titleFont.name; font.pixelSize: 28 * s; font.letterSpacing: 14 * s; color: root.fg
                anchors.centerIn: parent; layer.enabled: true; layer.effect: DropShadow { color: "#aa000000"; radius: 12 }
            }
            MouseArea { id: startMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.startInteraction() }
        }

        Item {
            id: inputZone
            anchors.fill: parent; opacity: root.interactionMode ? 1.0 : 0; visible: opacity > 0
            Behavior on opacity { NumberAnimation { duration: 400 } }

            Item {
                id: userSwitcher
                anchors.top: parent.top; anchors.horizontalCenter: parent.horizontalCenter
                width: 500 * s; height: 60 * s
                
                Text {
                    id: userLabel
                    text: (userHelper.currentItem && userHelper.currentItem.uName ? userHelper.currentItem.uName : "USER").toUpperCase()
                    font.family: titleFont.name; font.pixelSize: 32 * s; font.letterSpacing: 10 * s; color: root.fg
                    anchors.centerIn: parent; layer.enabled: true; layer.effect: DropShadow { color: "#aa000000"; radius: 15 } 
                    MouseArea { id: userToggleMa; anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.toggleUser() }
                }
            }

            Column {
                anchors.top: userSwitcher.bottom; anchors.topMargin: 20 * s
                anchors.horizontalCenter: parent.horizontalCenter; width: parent.width; spacing: 10 * s
                
                Item {
                    width: 600 * s; height: 60 * s; anchors.horizontalCenter: parent.horizontalCenter
                    TextInput {
                        id: passInput; width: contentWidth + 10; height: parent.height; anchors.centerIn: parent
                        verticalAlignment: TextInput.AlignVCenter; horizontalAlignment: TextInput.AlignLeft
                        echoMode: TextInput.Password; passwordCharacter: "✦"; font.family: titleFont.name; font.pixelSize: 32 * s; font.letterSpacing: 15 * s; color: root.fg
                        // Verifying: the stars squeeze together and fade into the gold line.
                        opacity: 1 - root.gather
                        transform: Scale { origin.x: passInput.width / 2; origin.y: passInput.height / 2; xScale: 1 - 0.75 * root.gather; yScale: 1 - 0.2 * root.gather }
                        selectionColor: root.gold; onTextEdited: errText.text = ""
                        cursorVisible: false; cursorDelegate: Item { width: 0; height: 0 }
                        onAccepted: doLogin()
                        Keys.onReturnPressed: (event) => { if (root.interactionMode) { doLogin(); event.accepted = true } }
                        Keys.onEnterPressed: (event) => { if (root.interactionMode) { doLogin(); event.accepted = true } }
                        onActiveFocusChanged: { if (!activeFocus && text.length === 0) { root.interactionMode = false; wasClicked = false } }
                        property bool wasClicked: false
                        // Esc backs out of the password: clear it and return to START.
                        Keys.onEscapePressed: (event) => {
                            event.accepted = true
                            if (root.verifying) return
                            passInput.text = ""
                            errText.text = ""
                            wasClicked = false
                            root.interactionMode = false
                            root.forceActiveFocus()
                        }
                        
                        Rectangle {
                            id: cursorRect; width: 2.2 * s; height: 32 * s; color: root.gold; anchors.verticalCenter: parent.verticalCenter
                            x: passInput.cursorRectangle.x - (width / 2)
                            opacity: (passInput.focus && root.interactionMode && (passInput.text.length > 0 || passInput.wasClicked)) ? 1.0 : 0
                            SequentialAnimation {
                                loops: Animation.Infinite; running: cursorRect.opacity > 0
                                NumberAnimation { target: cursorRect; property: "opacity"; from: 1; to: 0.1; duration: 450 }
                                NumberAnimation { target: cursorRect; property: "opacity"; from: 0.1; to: 1; duration: 450 }
                            }
                        }
                        MouseArea { anchors.fill: parent; onClicked: { passInput.forceActiveFocus(); passInput.wasClicked = true } }
                    }
                }
                Rectangle {
                    id: goldLine
                    width: 350 * s; height: 1.2 * s
                    color: root.gold; opacity: 0.5 + 0.5 * root.gather; anchors.horizontalCenter: parent.horizontalCenter
                    transform: Scale { origin.x: goldLine.width / 2; origin.y: goldLine.height / 2; xScale: 1 + root.gather; yScale: 1 + root.gather }
                }
                Text {
                    id: errText; height: 15 * s; verticalAlignment: Text.AlignTop
                    text: ""; color: "#ff4444"; font.family: titleFont.name; font.pixelSize: 14 * s; font.letterSpacing: 2 * s; anchors.horizontalCenter: parent.horizontalCenter
                }
            }
        }
    }

    // Sessions
    Item {
        id: sessionGroup
        anchors.left: parent.left; anchors.leftMargin: 100 * s
        anchors.bottom: parent.bottom; anchors.bottomMargin: 80 * s
        width: 350 * s; height: 50 * s; z: 2000; visible: !root.isQuickshell
        opacity: root.interactionMode ? 0.3 : 1.0
        Behavior on opacity { NumberAnimation { duration: 600 } }

        Item {
            anchors.fill: parent
            Text {
                id: sessionLabel
                text: (sessionHelper.currentItem ? sessionHelper.currentItem.sName : "SESSION").toUpperCase()
                font.family: titleFont.name; font.pixelSize: 15 * s
                font.letterSpacing: (sMa.containsMouse || root.sessionMenuOpen) ? 8 * s : 6 * s
                color: (sMa.containsMouse || root.sessionMenuOpen) ? root.gold : root.fg
                anchors.left: parent.left; anchors.leftMargin: 25 * s; anchors.verticalCenter: parent.verticalCenter; opacity: 0.9
                Behavior on color { ColorAnimation { duration: 300 } }
                Behavior on font.letterSpacing { NumberAnimation { duration: 450; easing.type: Easing.OutQuart } }
                layer.enabled: true; layer.effect: DropShadow { color: "#cc000000"; radius: 10 }
            }
            Text {
                text: "✦"; font.pixelSize: 12 * s; color: root.gold; anchors.verticalCenter: sessionLabel.verticalCenter
                anchors.left: parent.left; opacity: (sMa.containsMouse || root.sessionMenuOpen) ? 1.0 : 0
                x: (sMa.containsMouse || root.sessionMenuOpen) ? 0 : -5 * s
                Behavior on opacity { NumberAnimation { duration: 350 } }
                Behavior on x { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
            }
        }
        MouseArea { id: sMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.sessionMenuOpen = !root.sessionMenuOpen; root.powerMenuOpen = false } }

        Item {
            id: sMenu
            anchors.bottom: parent.top; anchors.bottomMargin: 20 * s
            anchors.left: parent.left; width: 320 * s
            height: root.sessionMenuOpen ? (40 * s * (typeof sessionModel !== "undefined" ? sessionModel.rowCount() : 0)) + 20 : 0; clip: true
            Behavior on height { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }
            
            Rectangle { anchors.fill: parent; color: "#111111"; opacity: 0.6; radius: 4 * s; layer.enabled: true; layer.effect: DropShadow { color: "#aa000000"; radius: 15 } }
            Rectangle { anchors.left: parent.left; anchors.top: parent.top; anchors.bottom: parent.bottom; width: 1.2 * s; color: root.gold; opacity: 0.4 }
            
            Column {
                anchors.fill: parent; anchors.leftMargin: 15 * s; anchors.topMargin: 10 * s; spacing: 8 * s
                Repeater {
                    model: typeof sessionModel !== "undefined" ? sessionModel : null
                    delegate: Item {
                        width: 280 * s; height: 32 * s; property bool itemHover: mMa.containsMouse
                        Text { text: "✦"; font.pixelSize: 12 * s; color: root.gold; anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; opacity: (root.sessionIndex === index || itemHover) ? 1.0 : 0; Behavior on opacity { NumberAnimation { duration: 200 } } }
                        Text {
                            text: model.name.toUpperCase(); font.family: titleFont.name; font.pixelSize: 14 * s; font.letterSpacing: 2 * s
                            color: root.fg; opacity: (root.sessionIndex === index || itemHover) ? 1.0 : 0.4
                            anchors.left: parent.left; anchors.leftMargin: 25 * s; anchors.verticalCenter: parent.verticalCenter
                            Behavior on opacity { NumberAnimation { duration: 200 } }
                        }
                        MouseArea { id: mMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.sessionIndex = index; root.sessionMenuOpen = false } }
                    }
                }
            }
        }
    }

    // Power: one POWER entry at bottom-middle that opens upward like the session menu.
    property bool powerMenuOpen: false
    property real menuFade: root.powerMenuOpen ? 1 : 0
    Behavior on menuFade { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
    // Dims everything but the power menu; a click outside closes it.
    Rectangle {
        anchors.fill: parent; z: 2050
        color: "#000000"; opacity: 0.65 * root.menuFade; visible: opacity > 0
        MouseArea { anchors.fill: parent; onClicked: root.powerMenuOpen = false }
    }
    Item {
        id: powerGroup
        readonly property var actions: [{ text: "SLEEP", action: "suspend" }, { text: "REBOOT", action: "reboot" }, { text: "SHUTDOWN", action: "powerOff" }]
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom; anchors.bottomMargin: 80 * s
        width: 260 * s; height: 50 * s; z: 2100
        opacity: root.interactionMode ? 0.3 : 1.0
        Behavior on opacity { NumberAnimation { duration: 600 } }

        Text {
            id: powerLabel
            text: "POWER"; font.family: titleFont.name; font.pixelSize: 15 * s
            font.letterSpacing: (pMa.containsMouse || root.powerMenuOpen) ? 8 * s : 6 * s
            color: (pMa.containsMouse || root.powerMenuOpen) ? root.gold : root.fg
            anchors.centerIn: parent; opacity: 0.9
            Behavior on color { ColorAnimation { duration: 300 } }
            Behavior on font.letterSpacing { NumberAnimation { duration: 450; easing.type: Easing.OutQuart } }
            layer.enabled: true; layer.effect: DropShadow { color: "#cc000000"; radius: 10 }
        }
        Text {
            text: "✦"; font.pixelSize: 12 * s; color: root.gold; anchors.verticalCenter: powerLabel.verticalCenter
            anchors.right: powerLabel.left; opacity: (pMa.containsMouse || root.powerMenuOpen) ? 1.0 : 0
            anchors.rightMargin: (pMa.containsMouse || root.powerMenuOpen) ? 14 * s : 19 * s
            Behavior on opacity { NumberAnimation { duration: 350 } }
            Behavior on anchors.rightMargin { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
        }
        MouseArea { id: pMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.powerMenuOpen = !root.powerMenuOpen; root.sessionMenuOpen = false } }

        Item {
            id: pMenu
            anchors.bottom: parent.top; anchors.bottomMargin: 20 * s
            anchors.horizontalCenter: parent.horizontalCenter; width: 340 * s
            height: root.powerMenuOpen ? (56 * s * powerGroup.actions.length) + 30 * s : 0; clip: true
            Behavior on height { NumberAnimation { duration: 400; easing.type: Easing.OutExpo } }

            Rectangle { anchors.fill: parent; color: "#111111"; opacity: 0.6; radius: 4 * s; layer.enabled: true; layer.effect: DropShadow { color: "#aa000000"; radius: 15 } }
            Rectangle { anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; height: 1.2 * s; color: root.gold; opacity: 0.4 }

            Column {
                anchors.fill: parent; anchors.topMargin: 15 * s; spacing: 12 * s
                Repeater {
                    model: powerGroup.actions
                    delegate: Item {
                        width: pMenu.width; height: 44 * s; property bool itemHover: pmMa.containsMouse
                        Text { text: "✦"; font.pixelSize: 15 * s; color: root.gold; anchors.right: pmText.left; anchors.rightMargin: 16 * s; anchors.verticalCenter: parent.verticalCenter; opacity: itemHover ? 1.0 : 0; Behavior on opacity { NumberAnimation { duration: 200 } } }
                        Text {
                            id: pmText
                            text: modelData.text; font.family: titleFont.name; font.pixelSize: 18 * s; font.letterSpacing: 4 * s
                            color: itemHover ? root.gold : root.fg; opacity: itemHover ? 1.0 : 0.6
                            anchors.centerIn: parent
                            Behavior on opacity { NumberAnimation { duration: 200 } }
                            Behavior on color { ColorAnimation { duration: 200 } }
                        }
                        MouseArea { id: pmMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { root.powerMenuOpen = false; if (typeof sddm !== "undefined") sddm[modelData.action]() } }
                    }
                }
            }
        }
    }

    // Keyboard layout, in the theme's style. The Ryoku lock wrapper draws a
    // generic badge beside this theme (LayoutBadge.qml, shipped); we find it,
    // hide it, and reuse its feed. If it isn't found, the wrapper's badge stays.
    property var layoutBadge: null
    Timer {
        id: badgeFinder
        property int tries: 0
        interval: 100; running: root.isQuickshell || (typeof sddm !== "undefined" && sddm.fingerprintHint === true)
        repeat: true
        onTriggered: {
            for (let p = root.parent; p && !root.layoutBadge; p = p.parent) {
                for (let i = 0; i < p.children.length; i++) {
                    const c = p.children[i]
                    if (c !== root && c.feed !== undefined && c.shortcut !== undefined && c.feed && typeof c.feed.cycle === "function") {
                        c.visible = false
                        root.layoutBadge = c
                        break
                    }
                }
            }
            if (root.layoutBadge || ++tries >= 30) stop()
        }
    }
    Item {
        id: layoutGroup
        readonly property var feed: root.layoutBadge ? root.layoutBadge.feed : null
        // Bottom right, on the same centre line as session (left) and power (middle).
        anchors.right: parent.right; anchors.rightMargin: 100 * s
        anchors.verticalCenter: powerGroup.verticalCenter
        width: layoutRow.implicitWidth + 50 * s; height: 40 * s; z: 1000
        visible: feed !== null && feed.switchable
        opacity: root.interactionMode ? 0.3 : 1.0
        Behavior on opacity { NumberAnimation { duration: 600 } }

        Text {
            text: "✦"; font.pixelSize: 12 * s; color: root.gold; anchors.verticalCenter: layoutRow.verticalCenter
            anchors.right: parent.right; opacity: lMa.containsMouse ? 1.0 : 0; anchors.rightMargin: lMa.containsMouse ? 0 : -5 * s
            Behavior on opacity { NumberAnimation { duration: 350 } }
            Behavior on anchors.rightMargin { NumberAnimation { duration: 450; easing.type: Easing.OutCubic } }
        }
        Row {
            id: layoutRow
            anchors.right: parent.right; anchors.rightMargin: 25 * s; anchors.verticalCenter: parent.verticalCenter
            spacing: 18 * s
            Text {
                text: (layoutGroup.feed && layoutGroup.feed.active.length > 0 ? layoutGroup.feed.active : "LAYOUT").toUpperCase()
                font.family: titleFont.name; font.pixelSize: 15 * s; font.letterSpacing: lMa.containsMouse ? 8 * s : 6 * s
                color: lMa.containsMouse ? root.gold : root.fg
                Behavior on color { ColorAnimation { duration: 300 } }
                Behavior on font.letterSpacing { NumberAnimation { duration: 450; easing.type: Easing.OutQuart } }
                layer.enabled: true; layer.effect: DropShadow { color: "#cc000000"; radius: 10 }
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: root.layoutBadge ? root.layoutBadge.shortcut.toUpperCase() : ""
                font.family: titleFont.name; font.pixelSize: 11 * s; font.letterSpacing: 3 * s; color: root.fg; opacity: 0.45
            }
        }
        MouseArea { id: lMa; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: layoutGroup.feed.cycle() }
    }

    // Unlock flash: gold bloom that settles to black as the lock hands over.
    Rectangle {
        id: unlockFlash
        anchors.fill: parent; z: 5000
        // Ends on exactly the unlock-reveal cover's first frame, so the hand-off
        // to the desktop overlay is seamless.
        opacity: root.exit; visible: opacity > 0
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#000000" }
            GradientStop { position: 0.5; color: Qt.darker(root.gold, 1.6) }
            GradientStop { position: 1.0; color: "#000000" }
        }
    }

    // Desktop half of the transition (~/.config/quickshell/unlock-reveal).
    // Only under the Quickshell lock; a real SDDM greeter has no such overlay.
    // sddm.hostName is set under the Ryoku lock too, so key on the shim-only
    // fingerprintHint instead of isQuickshell.
    // Volume (right) / brightness (left) islands while locked.
    Loader {
        id: osdRunner
        active: typeof sddm !== "undefined" && sddm.fingerprintHint === true
        source: "QsOsd.qml"
        z: 1000
        anchors.fill: parent
        onLoaded: { item.s = root.s; item.fg = root.fg; item.gold = root.gold; item.fontName = titleFont.name }
    }

    Loader { id: revealRunner; active: typeof sddm !== "undefined" && sddm.fingerprintHint === true; source: "QsReveal.qml" }
    function reveal(verb) {
        if (revealRunner.item) revealRunner.item.run(verb)
    }

    // Action
    function doLogin() {
        if (!root.interactionMode || root.verifying || passInput.text.length === 0) return
        errText.text = ""
        root.verifying = true
        root.reveal("arm")
        gatherOut.stop()
        gatherIn.start()
    }

    // The gather has played; now hand the password to PAM.
    function sendLogin() {
        var n = (userHelper.currentItem && userHelper.currentItem.uName !== "") ? userHelper.currentItem.uLogin : (typeof userModel !== "undefined" ? userModel.lastUser : "")
        if (typeof sddm !== "undefined") sddm.login(n, passInput.text, root.sessionIndex)
        verifyGuard.restart()
    }

    function releaseGather() {
        root.verifying = false
        root.reveal("cancel")
        gatherIn.stop()
        gatherOut.start()
    }

    // No answer from PAM: bring the field back instead of hanging.
    Timer {
        id: verifyGuard
        interval: 8000
        onTriggered: if (root.verifying && !root.unlocking) { root.releaseGather(); passInput.forceActiveFocus() }
    }

    function startInteraction() { root.powerMenuOpen = false; root.interactionMode = true; passInput.forceActiveFocus() }
    function toggleUser() { if (typeof userModel !== "undefined" && userModel.rowCount() > 0) root.userIndex = (root.userIndex + 1) % userModel.rowCount() }

    Connections {
        target: typeof sddm !== "undefined" ? sddm : null
        function onLoginFailed() { verifyGuard.stop(); root.releaseGather(); shakeAnim.restart(); errText.text = "ACCESS DENIED"; passInput.text = ""; passInput.forceActiveFocus() }
        function onLoginSucceeded() { verifyGuard.stop(); root.unlocking = true; root.reveal("go"); exitAnim.start() }
    }

    focus: true
    Keys.onEscapePressed: (event) => { root.powerMenuOpen = false; root.sessionMenuOpen = false; event.accepted = true }
    Keys.onReturnPressed: (event) => { if (!root.interactionMode) { startInteraction(); event.accepted = true } }
    Keys.onEnterPressed: (event) => { if (!root.interactionMode) { startInteraction(); event.accepted = true } }
    Keys.onPressed: (event) => { if (!root.interactionMode) { if (event.key === Qt.Key_Space) { startInteraction(); event.accepted = true; return } if (event.text.length > 0 && event.text[0].match(/[a-z0-9]/i)) { startInteraction(); event.accepted = true } } }
    Component.onCompleted: { keyboard.numLock = true; enterAnim.start() }
}
