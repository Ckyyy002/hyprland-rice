pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../config"
import "../../../port/i18n"
import "../../../components"
import "../../../components/controls"
import "../../../components/images"
import "../../../services"

// --- Now playing: the track from whichever player is making sound, or the one that stopped last ---
DesktopCard {
    id: media

    property var player: Players.active
    readonly property QtObject source: QtObject {
        readonly property bool available: !!media.player?.trackTitle
        readonly property string title: media.player?.trackTitle ?? ""
        readonly property string artist: media.player?.trackArtist ?? ""
        readonly property string coverSource: Players.getArtUrl(media.player)
        readonly property bool isPlaying: media.player?.isPlaying ?? false
        readonly property bool canGoPrevious: media.player?.canGoPrevious ?? false
        readonly property bool canGoNext: media.player?.canGoNext ?? false
        readonly property bool canTogglePlaying: media.player?.canTogglePlaying ?? false
        readonly property bool canSeek: media.player?.canSeek ?? false
        readonly property real position: media.player?.position ?? 0
        readonly property real length: media.player?.length ?? 0
    }

    readonly property bool unknownLength: media.source.length > 2147483647
    readonly property real barValue: media.source.length > 0 && !media.unknownLength ? Math.min(1, Math.max(0, media.source.position / media.source.length)) : 0

    // The cover variant puts the art across the top of the card with the name and controls under it, rather
    // than the art being a thumbnail beside the text
    readonly property bool cover: media.variant === "cover"
    // Minutes:seconds, growing to hours:minutes:seconds for a long track
    function lengthStr(length: real): string {
        if (length < 0)
            return "-1:-1";

        const hours = Math.floor(length / 3600);
        const mins = Math.floor((length % 3600) / 60);
        const secs = Math.floor(length % 60).toString().padStart(2, "0");

        if (hours > 0)
            return `${hours}:${mins.toString().padStart(2, "0")}:${secs}`;
        return `${mins}:${secs}`;
    }

    squares: media.cover ? [8, 9] : [8, 6]
    title: Tr.tr("Now playing")
    icon: "music_note"

    Timer {
        running: media.source.isPlaying
        interval: GlobalConfig.dashboard.mediaUpdateInterval
        triggeredOnStart: true
        repeat: true
        onTriggered: media.player?.positionChanged()
    }

    // Nothing playing yet: a placeholder built from the card's own shapes, so an idle card still reads
    // as a player instead of as an empty plate
    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 96
        visible: !media.source.available
        spacing: Tokens.spacing.small

        StyledRect {
            Layout.alignment: Qt.AlignHCenter
            implicitWidth: 64
            implicitHeight: 64
            radius: Tokens.rounding.large
            color: Qt.alpha(Colours.palette.m3surfaceContainerHigh, 0.85)
            border.width: 1
            border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.5)

            MaterialIcon {
                anchors.centerIn: parent
                text: "album"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.builders.large.build()
            }
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            text: Tr.tr("Nothing playing")
            color: Colours.palette.m3onSurface
            font: Tokens.font.title.small
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.Wrap
            text: Tr.tr("Play something in any app and it shows up here")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.small
        }
    }

    RowLayout {
        Layout.fillWidth: true
        visible: media.source.available && !media.cover
        spacing: Tokens.spacing.medium

        ClipRect {
            implicitWidth: 76
            implicitHeight: 76
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerHigh

            MaterialIcon {
                anchors.centerIn: parent
                text: "album"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.large
            }

            FadeImage {
                anchors.fill: parent
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                source: media.source.coverSource
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: media.source.title || Tr.tr("Unknown title")
                color: Colours.palette.m3onSurface
                font: Tokens.font.body.builders.medium.weight(Font.DemiBold).build()
            }

            StyledText {
                Layout.fillWidth: true
                elide: Text.ElideRight
                text: media.source.artist || Tr.tr("Unknown artist")
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.medium
            }

            RowLayout {
                spacing: Tokens.spacing.extraSmall

                IconButton {
                    icon: "skip_previous"
                    type: IconButton.Text
                    disabled: !media.source.canGoPrevious
                    onClicked: media.player.previous()
                }

                IconButton {
                    icon: media.source.isPlaying ? "pause" : "play_arrow"
                    type: IconButton.Filled
                    disabled: !media.source.canTogglePlaying
                    onClicked: media.player.togglePlaying()
                }

                IconButton {
                    icon: "skip_next"
                    type: IconButton.Text
                    disabled: !media.source.canGoNext
                    onClicked: media.player.next()
                }
            }
        }
    }

    // Playback position: a bar across the card with the elapsed and total time under it
    ColumnLayout {
        Layout.fillWidth: true
        Layout.topMargin: Tokens.spacing.extraSmall
        visible: media.source.available && !media.cover
        spacing: Tokens.spacing.extraSmall

        StyledProgressBar {
            Layout.fillWidth: true
            implicitHeight: 4
            value: classicSeek.shown

            SeekArea {
                id: classicSeek

                anchors.fill: parent
                anchors.topMargin: -Tokens.spacing.small
                anchors.bottomMargin: -Tokens.spacing.small
                player: media.player
                progress: media.barValue
            }
        }

        RowLayout {
            Layout.fillWidth: true

            StyledText {
                // Where a drag or scroll would land while one is in progress
                text: media.lengthStr(classicSeek.preview >= 0 ? classicSeek.preview * media.source.length : media.source.position)
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.small
            }

            Item {
                Layout.fillWidth: true
            }

            StyledText {
                text: media.unknownLength ? "--:--" : media.lengthStr(media.source.length)
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.small
            }
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        visible: media.source.available && media.cover
        spacing: Tokens.spacing.small

        // The art takes the top of the card, growing into whatever height the card was placed at
        ClipRect {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 120
            radius: Tokens.rounding.large
            color: Colours.palette.m3surfaceContainerHigh

            MaterialIcon {
                anchors.centerIn: parent
                text: "album"
                color: Colours.palette.m3onSurfaceVariant
                fontStyle: Tokens.font.icon.builders.extraLarge.build()
            }

            FadeImage {
                anchors.fill: parent
                asynchronous: true
                fillMode: Image.PreserveAspectCrop
                source: media.source.coverSource
            }
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: media.source.title || Tr.tr("Unknown title")
            color: Colours.palette.m3onSurface
            font: Tokens.font.title.small
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: media.source.artist || Tr.tr("Unknown artist")
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.label.medium
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter
            spacing: Tokens.spacing.medium

            IconButton {
                icon: "skip_previous"
                type: IconButton.Text
                disabled: !media.source.canGoPrevious
                onClicked: media.player.previous()
            }

            IconButton {
                icon: media.source.isPlaying ? "pause" : "play_arrow"
                type: IconButton.Filled
                onClicked: media.player.togglePlaying()
            }

            IconButton {
                icon: "skip_next"
                type: IconButton.Text
                disabled: !media.source.canGoNext
                onClicked: media.player.next()
            }
        }

        StyledProgressBar {
            Layout.fillWidth: true
            implicitHeight: 4
            value: coverSeek.shown

            SeekArea {
                id: coverSeek

                anchors.fill: parent
                anchors.topMargin: -Tokens.spacing.small
                anchors.bottomMargin: -Tokens.spacing.small
                player: media.player
                progress: media.barValue
            }
        }
    }
}
