pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../config"
import "../bar" as Bar

Region {
    id: root

    required property Bar.BarWrapper bar
    required property Panels panels
    required property var win

    readonly property real borderThickness: win.contentItem.Config.border.thickness
    readonly property real clampedThickness: win.contentItem.Config.border.clampedThickness

    x: bar.clampedInsetLeft + win.dragMaskPadding
    y: bar.clampedInsetTop + win.dragMaskPadding
    width: win.width - bar.clampedInsetLeft - clampedThickness - win.dragMaskPadding * 2
    height: win.height - bar.clampedInsetTop - clampedThickness - win.dragMaskPadding * 2
    intersection: Intersection.Xor

    R {
        panel: root.panels.dashboard
        y: 0
        height: panel.height * (1 - root.panels.dashboard.offsetScale) + root.bar.insetTop
    }

    R {
        panel: root.panels.launcher
        y: root.win.height - height
        height: panel.height * (1 - root.panels.launcher.offsetScale) + root.borderThickness
    }

    R {
        id: sessionRegion

        panel: root.panels.sessionWrapper
        x: root.win.width - width
        width: panel.width * (1 - root.panels.session.offsetScale) + root.borderThickness + sidebarRegion.width
    }

    R {
        id: sidebarRegion

        panel: root.panels.sidebar
        x: root.win.width - width
        // Its full width as soon as it opens, so the pointer can reach it while it slides in
        width: panel.width * (root.panels.sidebar.shouldBeActive ? 1 : 1 - root.panels.sidebar.offsetScale) + root.borderThickness
    }

    R {
        panel: root.panels.osdWrapper
        x: root.win.width - width
        width: panel.width * (1 - root.panels.osd.offsetScale) + root.borderThickness + sessionRegion.width
    }

    R {
        panel: root.panels.notifications
        y: 0
        height: panel.height + root.bar.insetTop
    }

    R {
        panel: root.panels.utilities
        y: root.win.height - height
        height: panel.height * (1 - root.panels.utilities.offsetScale) + root.borderThickness
    }

    R {
        // Under a top bar an open popout takes the pointer at its final place, so it can be reached while it grows
        readonly property bool dropping: root.bar.onTop && root.panels.popouts.hasCurrent && !root.panels.popouts.isDetached

        panel: root.panels.popoutsWrapper
        x: (dropping ? root.panels.popoutsWrapper.targetX : panel.x) + root.bar.insetLeft
        width: dropping ? root.panels.popouts.nonAnimWidth : root.bar.onTop ? panel.width : panel.width * (1 - root.panels.popoutsWrapper.offsetScale)
        height: dropping ? root.panels.popouts.nonAnimHeight : panel.height
    }

    component R: Region {
        required property Item panel

        x: panel.x + root.bar.insetLeft
        y: panel.y + root.bar.insetTop
        width: panel.width
        height: panel.height
        intersection: Intersection.Subtract
    }
}
