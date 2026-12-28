pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../config"
import "../../../components"
import "../../../components/images"
import "../../../services"

// What is playing: cover, title over artist, and the controls. Hidden with nothing playing
Item {
    id: root

    property real s: 1
    property var opts: ({})
    property var lock: null

    readonly property var player: Players.active

    visible: !!player?.trackTitle
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row

        spacing: Tokens.spacing.large * root.s

        ClipRect {
            implicitWidth: 72 * root.s
            implicitHeight: implicitWidth
            radius: Tokens.rounding.large * root.s
            color: Colours.tPalette.m3surfaceContainer

            MaterialIcon {
                anchors.centerIn: parent
                text: "music_note"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.builders.large.scale(root.s).build()
            }

            FadeImage {
                anchors.fill: parent
                source: Players.getArtUrl(root.player)
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(width * 2, height * 2)
            }
        }

        ColumnLayout {
            spacing: Tokens.spacing.extraSmall * root.s

            StyledText {
                Layout.maximumWidth: 320 * root.s
                text: root.player?.trackTitle ?? ""
                color: Colours.palette.m3onSurface
                font: Tokens.font.title.builders.medium.scale(root.s).weight(Font.DemiBold).build()
                elide: Text.ElideRight
            }

            StyledText {
                Layout.maximumWidth: 320 * root.s
                text: root.player?.trackArtist ?? ""
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.body.builders.medium.scale(root.s).build()
                elide: Text.ElideRight
            }
        }

        Row {
            spacing: Tokens.spacing.extraSmall * root.s

            Control {
                icon: "skip_previous"
                allowed: root.player?.canGoPrevious ?? false
                onClicked: root.player.previous()
            }

            Control {
                icon: root.player?.isPlaying ? "pause" : "play_arrow"
                allowed: root.player?.canTogglePlaying ?? false
                onClicked: root.player.togglePlaying()
            }

            Control {
                icon: "skip_next"
                allowed: root.player?.canGoNext ?? false
                onClicked: root.player.next()
            }
        }
    }

    component Control: StyledRect {
        id: control

        required property string icon
        required property bool allowed

        signal clicked

        implicitWidth: 40 * root.s
        implicitHeight: implicitWidth
        radius: Tokens.rounding.full
        color: Colours.tPalette.m3surfaceContainer
        opacity: allowed ? 1 : 0.4

        MaterialIcon {
            anchors.centerIn: parent
            text: control.icon
            color: Colours.palette.m3onSurface
            fontStyle: Tokens.font.icon.builders.medium.scale(root.s).build()
        }

        StateLayer {
            radius: control.radius
            disabled: !control.allowed
            onClicked: control.clicked()
        }
    }
}
