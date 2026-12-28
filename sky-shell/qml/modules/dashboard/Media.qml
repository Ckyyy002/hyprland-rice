pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Mpris
import "../../port/shapes"
import "../../config"
import "../../port/i18n"
import "../../components"
import "../../components/controls"
import "../../services"
import "../utilities/cards"
import "media"

Item {
    id: root

    required property ScreenState screenState
    property bool appVolumesOpen

    // The app volumes open under the player and make the tab taller rather than squeezing it
    readonly property real drawerHeight: 320
    readonly property real drawerGap: Tokens.spacing.large
    readonly property real playerRoom: Tokens.sizes.dashboard.mediaTabHeight - Tokens.padding.large * 2 - header.height - Tokens.spacing.small * 2
    readonly property real playerHeight: Math.max(root.playerRoom, content.implicitHeight, noMedia.implicitHeight)

    implicitWidth: Tokens.sizes.dashboard.mediaTabWidth
    implicitHeight: Tokens.sizes.dashboard.mediaTabHeight + (root.appVolumesOpen ? root.drawerHeight + root.drawerGap : 0) + Math.max(0, root.playerHeight - root.playerRoom)

    BackgroundShapes {
        anchors.fill: parent
    }

    ColumnLayout {
        // Eased along with the tab, so the player stays put while the drawer opens under it
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Tokens.padding.large
        height: parent.height - anchors.topMargin - anchors.bottomMargin
        spacing: Tokens.spacing.small

        Behavior on height {
            Anim {}
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: Tokens.spacing.extraLarge

            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: Tokens.spacing.small

                RowLayout {
                    id: header

                    Layout.fillWidth: true
                    spacing: Tokens.spacing.extraSmall
                    z: 1

                    IconButton {
                        icon: "tune"
                        type: root.appVolumesOpen ? IconButton.Filled : IconButton.Tonal
                        isToggle: true
                        checked: root.appVolumesOpen
                        onClicked: root.appVolumesOpen = !root.appVolumesOpen
                    }

                    SplitButton {
                        id: selector

                        expandOnLeft: true
                        disabled: !Players.mediaPlayers.length
                        menuItems: playerItems.instances
                        menu.onItemSelected: item => Players.pick((item as PlayerItem).modelData)
                        fallbackIcon: "music_note"
                        fallbackText: Tr.trCtx("No players", "no media players active")
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    spacing: Tokens.spacing.extraLarge

                    CoverVisualiser {
                        Layout.fillHeight: true
                        implicitWidth: Tokens.sizes.dashboard.mediaSectionWidth
                    }

                    Item {
                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        state: Players.active ? "" : "noMedia"

                        states: State {
                            name: "noMedia"

                            PropertyChanges {
                                noMedia.opacity: 1
                                content.opacity: 0
                            }
                        }

                        transitions: [
                            Transition {
                                from: ""

                                SequentialAnimation {
                                    Anim {
                                        target: content
                                        property: "opacity"
                                        type: Anim.DefaultEffects
                                    }
                                    Anim {
                                        target: noMedia
                                        property: "opacity"
                                        type: Anim.SlowEffects
                                    }
                                }
                            },
                            Transition {
                                to: ""

                                SequentialAnimation {
                                    Anim {
                                        target: noMedia
                                        property: "opacity"
                                        type: Anim.DefaultEffects
                                    }
                                    Anim {
                                        target: content
                                        property: "opacity"
                                        type: Anim.SlowEffects
                                    }
                                }
                            }
                        ]

                        Loader {
                            id: noMedia

                            anchors.centerIn: parent
                            asynchronous: true
                            active: opacity > 0
                            opacity: 0

                            sourceComponent: ColumnLayout {
                                spacing: Tokens.spacing.small

                                MaterialShape {
                                    Layout.topMargin: (pathBounds().height - implicitSize) / 2
                                    Layout.bottomMargin: (pathBounds().height - implicitSize) / 2 + Tokens.spacing.small
                                    Layout.alignment: Qt.AlignHCenter
                                    color: Colours.palette.m3primaryContainer
                                    implicitSize: icon.implicitHeight + Tokens.padding.extraLarge * 2
                                    shape: MaterialShape.ClamShell

                                    Behavior on color {
                                        CAnim {}
                                    }

                                    MaterialIcon {
                                        id: icon

                                        anchors.centerIn: parent
                                        text: "queue_music"
                                        fontStyle: Tokens.font.icon.builders.large.scale(2).build()
                                        color: Colours.palette.m3onPrimaryContainer
                                    }
                                }

                                StyledText {
                                    Layout.alignment: Qt.AlignHCenter
                                    text: Tr.tr("Nothing playing")
                                    font: Tokens.font.headline.medium
                                }

                                StyledText {
                                    text: Tr.tr("Play something for it to show up here!")
                                    color: Colours.palette.m3onSurfaceVariant
                                    font: Tokens.font.body.large
                                }
                            }
                        }

                        Loader {
                            id: content

                            anchors.fill: parent
                            asynchronous: true
                            active: opacity > 0

                            sourceComponent: RowLayout {
                                Details {
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                }
            }

            LyricsPane {
                Layout.fillHeight: true
                implicitWidth: Tokens.sizes.dashboard.mediaSectionWidth
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.topMargin: root.appVolumesOpen ? root.drawerGap : 0
            Layout.preferredHeight: root.appVolumesOpen ? root.drawerHeight : 0
            Layout.minimumHeight: 0
            clip: true

            Behavior on Layout.topMargin {
                Anim {}
            }

            Behavior on Layout.preferredHeight {
                Anim {}
            }

            AppVolumes {
                width: parent.width
                height: root.drawerHeight
                enabled: root.appVolumesOpen
            }
        }
    }

    // Not a plain binding on the button: the menu assigns its own choice and would end it
    Binding {
        target: selector
        property: "active"
        value: selector.menuItems.find(i => i.modelData === Players.active) ?? null
        restoreMode: Binding.RestoreNone
    }

    Variants {
        id: playerItems

        model: Players.mediaPlayers

        PlayerItem {}
    }

    component PlayerItem: MenuItem {
        required property MprisPlayer modelData

        text: Players.getIdentity(modelData)
        icon: "music_note"
        activeIcon: "animated_images"
    }
}
