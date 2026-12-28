pragma ComponentBehavior: Bound

import QtQuick
import ".."

// Draws one of LockPresets, each element where its preset puts it; later ones sit on top.
//
// Elements can show only before the sign-in starts ("rest") or once it has ("active"). The first
// key or click starts it; it drops back after a while with nothing typed.
//
// A preset without a password field gets one, so no layout can lock anyone out
Item {
    id: root

    // The lock surface, or null in the settings preview, where a dummy field stands in
    property var lock: null
    property string layout: "blank"

    readonly property var elements: {
        const built = LockPresets.build(root.layout);
        return built.some(e => e.id === "password") ? built : [...built, LockPresets.e("password", 0.5, 0.85, "c")];
    }
    readonly property real uiScale: Math.max(0.6, Math.min(1.6, height / 1080))
    readonly property bool hasCurtain: root.elements.some(e => e.showOn !== "always")

    // Whether typing reaches the password, for Ryoku's lock host
    property bool lockReady: false

    readonly property var pam: root.lock?.pam ?? null
    readonly property bool busy: !!pam && (pam.buffer.length > 0 || pam.passwd.active || pam.state !== Pam.None)
    property bool lifted: false
    readonly property bool up: lifted || busy

    function lift(): void {
        root.lifted = true;
        dropTimer.restart();
    }

    onBusyChanged: root.busy ? root.lift() : dropTimer.restart()

    Timer {
        id: dropTimer

        interval: 20000
        onTriggered: root.busy ? restart() : root.lifted = false
    }

    Repeater {
        model: root.elements

        ElementHost {
            lock: root.lock
            uiScale: root.uiScale
            shown: element.showOn === "always" || (element.showOn === "active") === root.up
            onReady: root.lockReady = true
        }
    }

    // With the curtain down a click anywhere lifts it, rather than landing on what is hidden under it
    MouseArea {
        anchors.fill: parent
        visible: root.hasCurtain && !root.up
        onPressed: root.lift()
    }
}
