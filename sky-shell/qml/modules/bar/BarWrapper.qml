pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../config"
import "../../components"
import "../../utils"
import "popouts" as BarPopouts

Item {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen
    required property real borderThickness

    readonly property bool disabled: Strings.testRegexList(Config.bar.excludedScreens, screen.name)

    readonly property bool onTop: Config.bar.position === BarPosition.Top

    // How far the bar reaches in from its edge
    property real thickness: fullscreen ? 0 : Config.border.thickness
    readonly property real clampedThickness: Math.max(Config.border.minThickness, thickness)
    readonly property int padding: Math.max(Tokens.padding.small, Config.border.thickness)
    readonly property int contentThickness: Tokens.sizes.bar.innerWidth + padding * 2
    readonly property int exclusiveZone: !disabled && (Config.bar.persistent || screenState.bar) ? contentThickness : Config.border.thickness
    readonly property bool shouldBeVisible: !fullscreen && !disabled && (Config.bar.persistent || screenState.bar || isHovered)
    property bool isHovered

    // Room taken from the left and top edges: the bar's on its own edge, the plain border's on the other
    readonly property real insetLeft: onTop ? borderThickness : thickness
    readonly property real insetTop: onTop ? thickness : borderThickness
    readonly property real clampedInsetLeft: onTop ? Config.border.clampedThickness : clampedThickness
    readonly property real clampedInsetTop: onTop ? clampedThickness : Config.border.clampedThickness

    function closeTray(): void {
        content.item?.closeTray();
    }

    // Positions run along the bar: x on the top edge, y on the left one
    function checkPopout(pos: real): void {
        content.item?.checkPopout(pos);
    }

    function handleWheel(pos: real, angleDelta: point): void {
        content.item?.handleWheel(pos, angleDelta);
    }

    function isOver(x: real, y: real): bool {
        return (onTop ? y : x) < thickness;
    }

    // Whether the top edge opens the dashboard here: over the bar, only its empty stretches do
    function yieldsTopEdge(x: real, y: real): bool {
        return !onTop || disabled || y >= clampedThickness || ((content.item as HBar)?.isSpacer(x) ?? false);
    }

    onOnTopChanged: popouts.hasCurrent = false

    states: State {
        name: "visible"
        when: root.shouldBeVisible

        PropertyChanges {
            root.thickness: root.contentThickness
        }
    }

    transitions: [
        Transition {
            from: ""
            to: "visible"

            Anim {
                target: root
                property: "thickness"
            }
        },
        Transition {
            from: "visible"
            to: ""

            Anim {
                target: root
                property: "thickness"
                type: Anim.Emphasized
            }
        }
    ]

    Item {
        id: strip

        clip: true
        visible: root.thickness > Config.border.thickness
        width: root.onTop ? root.width : root.thickness
        height: root.onTop ? root.thickness : root.height

        Loader {
            id: content

            // Flush with the strip's inner edge, so the bar slides in from the screen edge
            x: root.onTop ? 0 : strip.width - width
            y: root.onTop ? strip.height - height : 0
            width: root.onTop ? strip.width : root.contentThickness
            height: root.onTop ? root.contentThickness : strip.height

            active: root.shouldBeVisible
            sourceComponent: root.onTop ? horizontalBar : verticalBar
        }
    }

    Component {
        id: verticalBar

        Bar {
            screen: root.screen
            screenState: root.screenState
            popouts: root.popouts
            fullscreen: root.fullscreen
        }
    }

    Component {
        id: horizontalBar

        HBar {
            screen: root.screen
            screenState: root.screenState
            popouts: root.popouts
            fullscreen: root.fullscreen
        }
    }
}
