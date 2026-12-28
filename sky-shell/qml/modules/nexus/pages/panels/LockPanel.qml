pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import shell.services as Ryoku
import "../../../../config"
import "../../../../port/i18n"
import "../../../../port/multimedia"
import "../../../../components"
import "../../../../services"
import "../../../lock/canvas"
import "../../common"

PageBase {
    id: root

    readonly property bool isCard: !LockPresets.list.some(p => p.id === Config.lock.layout)

    title: Tr.tr("Lock screen")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // The real layout drawn at the screen's size and scaled down. Look only
        ClipRect {
            id: preview

            readonly property real screenW: QsWindow.window?.screen?.width ?? 1920
            readonly property real screenH: QsWindow.window?.screen?.height ?? 1080

            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.medium
            implicitHeight: width * screenH / screenW
            radius: Tokens.rounding.extraLarge
            color: Colours.palette.m3surface

            Item {
                anchors.fill: parent
                opacity: 0.6

                Visual {
                    anchors.fill: parent
                    source: Ryoku.Session.wallpaper
                    playing: false
                }
            }

            Loader {
                width: preview.screenW
                height: preview.screenH
                scale: preview.width / width
                transformOrigin: Item.TopLeft
                active: !root.isCard
                sourceComponent: LockCanvas {
                    layout: Config.lock.layout
                }
            }

            StyledText {
                anchors.centerIn: parent
                visible: root.isCard
                text: Tr.tr("The card has no preview")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.medium
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                hoverEnabled: true
            }
        }

        ToggleRow {
            first: true
            text: Tr.tr("Power buttons")
            subtext: Tr.tr("Anyone at the locked screen could log you out or turn the computer off")
            checked: GlobalConfig.lock.enableSessionControls
            onToggled: GlobalConfig.lock.enableSessionControls = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Hide notifications")
            checked: Config.lock.hideNotifs
            onToggled: GlobalConfig.lock.hideNotifs = checked
        }

        SectionHeader {
            text: Tr.tr("Layout")
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            uniformCellWidths: true
            rowSpacing: Tokens.spacing.extraSmall
            columnSpacing: Tokens.spacing.extraSmall

            Repeater {
                model: [
                    {
                        id: "card",
                        name: Tr.tr("Card"),
                        note: Tr.tr("Sky-Shell's own, with everything on one card")
                    },
                    ...LockPresets.list]

                StyledRect {
                    id: tile

                    required property var modelData
                    readonly property bool current: modelData.id === "card" ? root.isCard : Config.lock.layout === modelData.id

                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    implicitHeight: words.implicitHeight + Tokens.padding.medium * 2
                    radius: current ? Tokens.rounding.extraLarge : Tokens.rounding.medium
                    color: current ? Colours.palette.m3secondaryContainer : Colours.tPalette.m3surfaceContainer

                    ColumnLayout {
                        id: words

                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.margins: Tokens.padding.largeIncreased
                        spacing: 0

                        StyledText {
                            Layout.fillWidth: true
                            text: tile.modelData.name
                            color: tile.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurface
                            font: Tokens.font.body.medium
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            text: tile.modelData.note
                            color: tile.current ? Colours.palette.m3onSecondaryContainer : Colours.palette.m3onSurfaceVariant
                            font: Tokens.font.label.medium
                            wrapMode: Text.WordWrap
                        }
                    }

                    StateLayer {
                        radius: tile.radius
                        onClicked: GlobalConfig.lock.layout = tile.modelData.id
                    }
                }
            }
        }
    }
}
