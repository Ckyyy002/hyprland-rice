pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../../components"
import "." // Need to import this module so the Wrapper type is the same as others

Item {
    id: root

    required property ShellScreen screen
    required property bool onTop
    // Where the panel area starts along the bar
    required property real alongInset

    readonly property alias content: content
    property real offsetScale: (onTop ? y : x) > 0 || content.hasCurrent ? 0 : 1

    visible: width > 0 && height > 0
    clip: true

    implicitWidth: content.implicitWidth * (onTop ? 1 : 1 - offsetScale)
    implicitHeight: content.implicitHeight * (onTop ? 1 - offsetScale : 1)

    // Centred on the hovered item, kept inside the panel area
    function alongPos(size: real, available: real): real {
        const off = content.currentCenter - alongInset - size / 2;
        const diff = available - Math.floor(off + size);
        if (diff < 0)
            return off + diff;
        return Math.max(off, 0);
    }

    readonly property real targetX: {
        if (content.isDetached)
            return (parent.width - content.nonAnimWidth) / 2;
        return onTop ? alongPos(content.nonAnimWidth, parent.width) : 0;
    }

    x: targetX
    y: {
        if (content.isDetached)
            return (parent.height - content.nonAnimHeight) / 2;
        return onTop ? 0 : alongPos(content.nonAnimHeight, parent.height);
    }

    Behavior on offsetScale {
        Anim {}
    }

    Behavior on x {
        enabled: !root.onTop || root.offsetScale < 1

        Anim {
            duration: content.animLength
            easing: content.animCurve
        }
    }

    Behavior on y {
        enabled: root.onTop || root.offsetScale < 1

        Anim {
            duration: content.animLength
            easing: content.animCurve
        }
    }

    Wrapper {
        id: content

        screen: root.screen
        offsetScale: root.offsetScale
        onTop: root.onTop

        // Slid out past the bar's edge; bindings, as anchors do not reset when the bar changes edge
        x: root.onTop ? (parent.width - width) / 2 : (-implicitWidth - 5) * root.offsetScale
        y: root.onTop ? (-implicitHeight - 5) * root.offsetScale : (parent.height - height) / 2
    }
}
