pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import "../../../config"
import "../../../components"
import "../../../services"

// The plate every desktop widget card is drawn on, with an icon and title header. Ryoku's widget
// host places, scales and saves the card; `variant` is the style picked from its Style menu
Item {
    id: root

    required property string variant
    // Off in Ryoku's own style, where the widget host draws the backing instead
    property bool plate: true
    property string title
    property string icon
    // Width and least height, in 40 px squares, so cards side by side line up
    property var squares: [8, 5]
    property real radius: Tokens.rounding.extraLarge
    property real padding: Tokens.padding.largeIncreased
    default property alias content: col.data

    implicitWidth: root.squares[0] * 40 - 8
    implicitHeight: Math.max(root.squares[1], Math.ceil((col.implicitHeight + root.padding * 2 + 8) / 40)) * 40 - 8
    width: implicitWidth
    height: implicitHeight

    layer.enabled: root.plate
    layer.effect: MultiEffect {
        shadowEnabled: true
        shadowColor: Colours.palette.m3shadow
        shadowOpacity: Colours.light ? 0.2 : 0.35
        shadowBlur: 0.6
        shadowVerticalOffset: 4
    }

    StyledRect {
        anchors.fill: parent
        visible: root.plate
        radius: root.radius
        color: Qt.alpha(Colours.palette.m3surface, 0.85)
        border.width: 1
        border.color: Qt.alpha(Colours.palette.m3outlineVariant, 0.5)
    }

    ColumnLayout {
        id: col

        anchors.fill: parent
        anchors.margins: root.padding
        spacing: Tokens.spacing.medium

        RowLayout {
            visible: root.title !== ""
            spacing: Tokens.spacing.small

            MaterialIcon {
                visible: root.icon !== ""
                text: root.icon
                color: Colours.palette.m3primary
                fontStyle: Tokens.font.icon.small
            }

            StyledText {
                Layout.fillWidth: true
                Layout.minimumWidth: 0
                elide: Text.ElideRight
                text: root.title.toUpperCase()
                color: Colours.palette.m3onSurfaceVariant
                font: Tokens.font.label.builders.small.letterSpacing(1.5).weight(Font.DemiBold).build()
            }
        }
    }
}
