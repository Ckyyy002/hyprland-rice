pragma ComponentBehavior: Bound

import Quickshell.Services.Mpris
import QtQuick
import "../../../port/components"
import "../../../config"
import "../../../port/i18n"
import "../../../port/services"
import "../../../components"
import "../../../components/controls"
import "../../../components/widgets" as Widgets
import "../../../services"
import "../../../utils"

Item {
    id: root

    readonly property MprisPlayer player: Players.active

    property real playerProgress: {
        const length = (root.player?.length ?? 0);
        return length ? ((root.player?.position ?? 0) % length) / length : 0;
    }

    readonly property real arcCoverGap: Tokens.spacing.extraSmall
    // in a tile clearly wider than it is tall the cover sits on the left and the track
    // and controls beside it, the way a now-playing bar reads, instead of the tall card squeezed
    // into the middle with its art shrunk to the tile's height
    readonly property bool wide: (root.parent?.width ?? 0) > (root.parent?.height ?? 0) * 1.3
    // Where the words and buttons go: the whole card when tall, right of the cover when wide
    readonly property real infoX: root.wide ? prog.x + prog.width + Tokens.spacing.medium : 0
    readonly property real infoW: root.wide ? root.width - root.infoX - Tokens.padding.medium : root.implicitWidth
    // Tokens isn't reachable from inside the state below, so the cover's inset is worked out here
    readonly property real smallGap: Tokens.spacing.small
    readonly property real coverInset: Tokens.padding.medium + root.arcCoverGap + prog.thickness
    readonly property real fullStackH: title.implicitHeight + album.implicitHeight + artist.implicitHeight + controls.implicitHeight + Tokens.spacing.small * 2 + Tokens.spacing.medium
    // Too short for all of it: the title and the buttons only
    readonly property bool compact: root.wide && root.height < root.fullStackH + Tokens.padding.medium * 2
    readonly property real stackH: root.compact ? title.implicitHeight + controls.implicitHeight + Tokens.spacing.medium : root.fullStackH

    anchors.top: parent.top
    anchors.bottom: parent.bottom
    implicitWidth: Tokens.sizes.dashboard.mediaWidth
    width: root.wide ? (root.parent?.width ?? root.implicitWidth) : root.implicitWidth

    states: State {
        name: "wide"
        when: root.wide

        AnchorChanges {
            target: cover
            anchors.right: undefined
            anchors.top: undefined
            anchors.verticalCenter: root.verticalCenter
        }

        PropertyChanges {
            cover.width: Math.max(0, root.height - root.coverInset * 2)
        }

        AnchorChanges {
            target: title
            anchors.top: undefined
            anchors.horizontalCenter: undefined
        }

        PropertyChanges {
            title.x: root.infoX
            title.y: (root.height - root.stackH) / 2
            title.horizontalAlignment: Text.AlignLeft
            album.horizontalAlignment: Text.AlignLeft
            artist.horizontalAlignment: Text.AlignLeft
            bongocat.visible: false
            album.visible: !root.compact
            artist.visible: !root.compact
            album.height: root.compact ? 0 : album.implicitHeight
            artist.height: root.compact ? 0 : artist.implicitHeight
            album.anchors.topMargin: root.compact ? 0 : root.smallGap
            artist.anchors.topMargin: root.compact ? 0 : root.smallGap
        }

        AnchorChanges {
            target: album
            anchors.horizontalCenter: undefined
        }

        AnchorChanges {
            target: artist
            anchors.horizontalCenter: undefined
        }

        PropertyChanges {
            album.x: root.infoX
            artist.x: root.infoX
        }

        AnchorChanges {
            target: controls
            anchors.left: undefined
            anchors.right: undefined
        }

        PropertyChanges {
            controls.x: root.infoX
            controls.width: root.infoW
        }
    }

    Behavior on playerProgress {
        Anim {
            type: Anim.StandardLarge
        }
    }

    Timer {
        running: (root.player?.isPlaying ?? false)
        interval: GlobalConfig.dashboard.mediaUpdateInterval
        triggeredOnStart: true
        repeat: true
        onTriggered: root.player?.positionChanged()
    }

    ServiceRef {
        service: Audio.beatTracker
    }

    CircularProgress {
        id: prog

        anchors.centerIn: cover
        implicitSize: cover.width + root.arcCoverGap + thickness * 2
        fgColour: Colours.palette.m3primary
        strokeWidth: Tokens.sizes.dashboard.mediaProgressThickness
        startAngle: -90 - sweepAngle / 2
        sweepAngle: Tokens.sizes.dashboard.mediaProgressSweep
        value: root.playerProgress
        wavy: true
        waveFrequency: 8
        waveDuration: 2000
        wavePaused: !(root.player?.isPlaying ?? false)
    }

    Widgets.CoverArt {
        id: cover

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: Tokens.padding.medium + root.arcCoverGap + prog.thickness
        implicitHeight: width
    }

    StyledText {
        id: title

        anchors.top: cover.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: Tokens.spacing.medium
        animate: true
        horizontalAlignment: Text.AlignHCenter
        text: root.player ? root.player.trackTitle || Tr.tr("Unknown title") : Tr.tr("No media")
        color: Colours.palette.m3primary
        font: Tokens.font.title.small
        width: root.infoW - (root.wide ? 0 : Tokens.padding.extraLargeIncreased)
        elide: Text.ElideRight
    }

    StyledText {
        id: album

        anchors.top: title.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: Tokens.spacing.small
        animate: true
        horizontalAlignment: Text.AlignHCenter
        text: root.player ? root.player.trackAlbum || Tr.tr("Unknown album") : Tr.tr("No media")
        color: Colours.palette.m3outline
        font: Tokens.font.body.small
        width: root.infoW - (root.wide ? 0 : Tokens.padding.extraLargeIncreased)
        elide: Text.ElideRight
    }

    StyledText {
        id: artist

        anchors.top: album.bottom
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.topMargin: Tokens.spacing.small
        animate: true
        horizontalAlignment: Text.AlignHCenter
        text: root.player ? root.player.trackArtist || Tr.tr("Unknown artist") : Tr.tr("No media")
        color: Colours.palette.m3secondary
        width: root.infoW - (root.wide ? 0 : Tokens.padding.extraLargeIncreased)
        elide: Text.ElideRight
    }

    ButtonRow {
        id: controls

        anchors.top: artist.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.spacing.medium
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.extraSmall

        IconButton {
            type: IconButton.Tonal
            icon: "skip_previous"
            isRound: true
            shapeMorph: true
            disabled: !root.player?.canGoPrevious
            onClicked: root.player?.previous()
        }

        IconButton {
            fillWidth: true
            icon: (root.player?.isPlaying ?? false) ? "pause" : "play_arrow"
            isRound: true
            shapeMorph: true
            checked: (root.player?.isPlaying ?? false)
            disabled: !root.player?.canTogglePlaying
            onClicked: root.player?.togglePlaying()
        }

        IconButton {
            type: IconButton.Tonal
            icon: "skip_next"
            isRound: true
            shapeMorph: true
            disabled: !root.player?.canGoNext
            onClicked: root.player?.next()
        }
    }

    AnimatedImage {
        id: bongocat

        anchors.top: controls.bottom
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: Tokens.spacing.small
        anchors.bottomMargin: Tokens.padding.large
        anchors.margins: Tokens.padding.extraLargeIncreased
        playing: (root.player?.isPlaying ?? false)
        speed: Audio.beatTracker.bpm / Config.general.mediaGifSpeedAdjustment // qmllint disable unresolved-type
        source: Paths.absolutePath(Config.paths.mediaGif)
        asynchronous: true
        fillMode: AnimatedImage.PreserveAspectFit
    }
}
