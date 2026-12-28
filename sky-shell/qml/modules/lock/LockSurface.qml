pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import Quickshell.Wayland
import shell.services as Ryoku
import "../../config"
import "../../port/multimedia"
import "../../port/state"
import "../../components"
import "../../services"
import "canvas"

// Ryoku: an item on the surface Ryoku's lock process holds; Pam signs in through its lock
Item {
    id: root

    required property var screen
    required property var lock
    readonly property Pam pam: pam
    // The fixed card, or one of LockPresets. A layout that is unknown, broken or never ready for
    // the password gives way to the card, before Ryoku's host (1.5 s) gives up on this lock screen
    readonly property bool useCard: canvasFailed || !LockPresets.list.some(p => p.id === Config.lock.layout)
    property bool canvasFailed: false
    readonly property bool lockReady: (useCard ? content.item?.lockReady : canvas.item?.lockReady) ?? false

    readonly property alias unlocking: unlockAnim.running

    Pam {
        id: pam

        lock: root.lock
        onUnlock: unlockAnim.start()
    }

    onCanvasFailedChanged: initAnim.restart()

    Timer {
        running: !root.useCard
        interval: 700
        onTriggered: {
            if (!root.lockReady)
                root.canvasFailed = true;
        }
    }

    SequentialAnimation {
        id: unlockAnim

        ParallelAnimation {
            Anim {
                target: lockContent
                properties: "implicitWidth,implicitHeight"
                to: lockContent.size
            }
            Anim {
                target: lockBg
                property: "radius"
                to: lockContent.radius
            }
            Anim {
                target: content
                property: "scale"
                to: 0
            }
            Anim {
                target: content
                property: "opacity"
                to: 0
                type: Anim.StandardSmall
            }
            Anim {
                target: canvas
                properties: "opacity"
                to: 0
                type: Anim.StandardSmall
            }
            Anim {
                target: lockIcon
                property: "opacity"
                to: root.useCard ? 1 : 0
                type: Anim.StandardLarge
            }
            Anim {
                target: background
                property: "opacity"
                to: 0
                type: Anim.StandardLarge
            }
            SequentialAnimation {
                PauseAnimation {
                    duration: Tokens.anim.durations.small
                }
                Anim {
                    type: Anim.Standard
                    target: lockContent
                    property: "opacity"
                    to: 0
                }
            }
        }
    }

    ParallelAnimation {
        id: initAnim

        running: true

        Anim {
            target: background
            property: "opacity"
            to: 1
            type: Anim.StandardLarge
        }
        SequentialAnimation {
            ParallelAnimation {
                Anim {
                    target: lockContent
                    property: "scale"
                    to: 1
                    type: Anim.FastSpatial
                }
                Anim {
                    target: lockContent
                    property: "rotation"
                    to: 360
                    duration: Tokens.anim.durations.expressiveFastSpatial
                    easing: Tokens.anim.standardAccel
                }
            }
            ParallelAnimation {
                Anim {
                    target: lockIcon
                    property: "rotation"
                    to: 360
                    easing: Tokens.anim.standardDecel
                }
                Anim {
                    type: Anim.DefaultEffects
                    target: lockIcon
                    property: "opacity"
                    to: 0
                }
                Anim {
                    type: Anim.DefaultEffects
                    target: content
                    property: "opacity"
                    to: 1
                }
                Anim {
                    target: content
                    property: "scale"
                    to: 1
                }
                Anim {
                    type: Anim.DefaultEffects
                    target: canvas
                    property: "opacity"
                    to: 1
                }
                Anim {
                    target: canvas
                    property: "scale"
                    to: 1
                }
                Anim {
                    target: lockBg
                    property: "fade"
                    to: root.useCard ? 1 : 0
                }
                Anim {
                    target: lockBg
                    property: "radius"
                    to: lockContent.Tokens.rounding.extraLarge * 1.5
                }
                Anim {
                    target: lockContent
                    property: "implicitWidth"
                    to: root.useCard ? (root.screen?.height ?? 0) * lockContent.Tokens.sizes.lock.heightMult * lockContent.Tokens.sizes.lock.ratio : lockContent.size * 1.6
                }
                Anim {
                    target: lockContent
                    property: "implicitHeight"
                    to: root.useCard ? (root.screen?.height ?? 0) * lockContent.Tokens.sizes.lock.heightMult : lockContent.size * 1.6
                }
            }
        }
    }

    Item {
        id: background

        anchors.fill: parent
        opacity: 0

        layer.enabled: true
        layer.effect: MultiEffect {
            autoPaddingEnabled: false
            blurEnabled: true
            blur: 1
            blurMax: 64
            blurMultiplier: 1
        }

        Loader {
            anchors.fill: parent
            sourceComponent: wallpaperBackground // Ryoku locks before this loads, so a copy of the screen is black
        }
    }

    Component {
        id: wallpaperBackground

        Visual {
            source: Ryoku.Session.wallpaper
            playing: PersistentState.wallpaperPlaying
        }
    }

    // Holds the wallpaper back from a layout's text, which sits straight on it
    Rectangle {
        anchors.fill: parent
        color: Colours.palette.m3surface
        opacity: root.useCard ? 0 : 0.4 * canvas.opacity
    }

    Loader {
        id: canvas

        anchors.fill: parent
        focus: !root.useCard
        visible: !Config.lock.hidden
        opacity: 0
        scale: 0.94
        active: !root.useCard
        // By address, so a fault in a layout's files cannot take this file down with it
        Component.onCompleted: setSource("canvas/LockCanvas.qml", {
            lock: root,
            layout: Config.lock.layout
        })
        onStatusChanged: {
            if (status === Loader.Error)
                root.canvasFailed = true;
        }
    }

    Item {
        id: lockContent

        readonly property int size: lockIcon.implicitHeight + Tokens.padding.large * 4
        readonly property int radius: size / 4 * Tokens.rounding.scale

        anchors.centerIn: parent
        implicitWidth: size
        implicitHeight: size

        visible: !Config.lock.hidden
        rotation: 180
        scale: 0

        StyledRect {
            id: lockBg

            property real fade: 1

            anchors.fill: parent
            color: Colours.palette.m3surface
            radius: parent.radius
            opacity: fade * (Colours.transparency.enabled ? Colours.transparency.base : 1)

            layer.enabled: true
            layer.effect: MultiEffect {
                shadowEnabled: true
                blurMax: 15
                shadowColor: Qt.alpha(Colours.palette.m3shadow, 0.7)
            }
        }

        MaterialIcon {
            id: lockIcon

            anchors.centerIn: parent
            text: "lock"
            fontStyle: Tokens.font.icon.builders.extraLarge.scale(4).weight(Font.Bold).build()
            rotation: 180
        }

        Loader {
            id: content

            anchors.centerIn: parent
            width: (root.screen?.height ?? 0) * Tokens.sizes.lock.heightMult * Tokens.sizes.lock.ratio - Tokens.padding.extraLargeIncreased
            height: (root.screen?.height ?? 0) * Tokens.sizes.lock.heightMult - Tokens.padding.extraLargeIncreased

            focus: root.useCard
            active: root.useCard
            opacity: 0
            scale: 0

            sourceComponent: Content {
                lock: root
            }
        }
    }
}
