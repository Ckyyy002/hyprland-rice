pragma ComponentBehavior: Bound

import QtQuick
import "../../../components"

// One element: loads its kind, sizes it (its natural size times its scale, or the box it is given),
// turns it, and puts its anchor point at its x and y on the screen
Item {
    id: host

    required property var modelData
    readonly property var element: modelData
    property var lock: null
    property real uiScale: 1
    property bool shown: true

    readonly property real screenW: parent?.width ?? 0
    readonly property real screenH: parent?.height ?? 0
    readonly property bool sized: Elements.isSized(element.id)
    readonly property bool turned: Math.abs(element.rotation) === 90
    readonly property real boxW: element.w * screenW
    readonly property real boxH: element.h * screenH

    // The content's size before it is turned
    readonly property real contentW: sized ? (turned ? boxH : boxW) : loader.item?.implicitWidth ?? 0
    readonly property real contentH: sized ? (turned ? boxW : boxH) : loader.item?.implicitHeight ?? 0

    readonly property real ax: element.anchor.endsWith("l") ? 0 : element.anchor.endsWith("r") ? 1 : 0.5
    readonly property real ay: element.anchor.startsWith("t") ? 0 : element.anchor.startsWith("b") ? 1 : 0.5

    signal ready

    width: turned ? contentH : contentW
    height: turned ? contentW : contentH
    x: element.x * screenW - ax * width
    y: element.y * screenH - ay * height

    opacity: shown ? element.opacity : 0
    // Never disabled for the password: it has to keep the keyboard to catch the key that lifts the curtain
    enabled: shown || element.id === "password"

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    Loader {
        id: loader

        anchors.centerIn: parent
        width: host.contentW
        height: host.contentH
        rotation: host.element.rotation
        focus: host.element.id === "password"

        Component.onCompleted: {
            const id = host.element.id;
            setSource(`${id[0].toUpperCase()}${id.slice(1)}Element.qml`, {
                opts: Elements.optionsFor(id, host.element.options),
                lock: host.lock
            });
        }
        onLoaded: {
            item.s = Qt.binding(() => host.uiScale * host.element.scale);
            if (host.element.id === "password" && item.focus)
                host.ready();
        }
    }
}
