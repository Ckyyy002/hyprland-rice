pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import "../../../config"
import "../../../port/i18n"
import "../../../components"
import "../../../components/containers"
import "../../../components/controls"
import "../../../services"
import "../../../utils"

// A slider for each app that is playing sound right now
StyledRect {
    id: root

    implicitHeight: layout.implicitHeight + Tokens.padding.large * 2

    radius: Tokens.rounding.large
    color: Colours.tPalette.m3surfaceContainer

    ColumnLayout {
        id: layout

        anchors.fill: parent
        anchors.margins: Tokens.padding.large
        spacing: Tokens.spacing.medium

        StyledText {
            text: Tr.tr("App volumes")
            font: Tokens.font.body.medium
        }

        StyledText {
            visible: Audio.streams.length === 0
            text: Tr.tr("No apps playing audio")
            color: Colours.palette.m3outline
            font: Tokens.font.body.small
        }

        StyledListView {
            id: streams

            Layout.fillWidth: true
            Layout.fillHeight: true
            // Room for a few apps; more than that scroll
            implicitHeight: Math.min(contentHeight, 200)
            clip: true
            spacing: Tokens.spacing.medium
            model: ScriptModel {
                values: [...Audio.streams]
            }

            StyledScrollBar.vertical: StyledScrollBar {
                flickable: streams
            }

            delegate: Row {}
        }
    }

    component Row: ColumnLayout {
        id: row

        required property PwNode modelData
        readonly property real volume: modelData?.audio?.volume ?? 0
        readonly property bool muted: modelData?.audio?.muted ?? false

        width: ListView.view?.width ?? 0
        spacing: Tokens.spacing.extraSmall

        RowLayout {
            Layout.fillWidth: true
            spacing: Tokens.spacing.small

            IconButton {
                icon: Icons.getVolumeIcon(row.volume, row.muted)
                type: IconButton.Text
                onClicked: Audio.setStreamMuted(row.modelData, !row.muted)
            }

            StyledText {
                Layout.fillWidth: true
                text: Audio.getStreamName(row.modelData)
                font: Tokens.font.body.small
                elide: Text.ElideRight
            }

            StyledText {
                text: Strings.percentOne(row.volume)
                color: Colours.palette.m3outline
                font: Tokens.font.label.small
            }
        }

        CustomMouseArea {
            function onWheel(event: WheelEvent): void {
                const step = GlobalConfig.services.audioIncrement;
                Audio.setStreamVolume(row.modelData, row.volume + (event.angleDelta.y > 0 ? step : -step));
            }

            Layout.fillWidth: true
            implicitHeight: Tokens.padding.medium * 2

            StyledSlider {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitHeight: parent.implicitHeight
                radius: Tokens.rounding.small
                value: row.volume
                onInteraction: v => Audio.setStreamVolume(row.modelData, v)
            }
        }
    }
}
