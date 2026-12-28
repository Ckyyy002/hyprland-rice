import QtQuick
import "../../../config"
import "../../../port/i18n"
import "../../../components"
import "../../../services"
import "../../../utils"

// "Good morning, name" in a pill, with the time of day's icon
StyledRect {
    id: root

    property real s: 1
    property var opts: ({})
    property var lock: null

    readonly property var period: {
        const hour = Time.hours;
        if (hour >= 5 && hour < 12)
            return ["light_mode", Tr.tr("Good morning")];
        if (hour >= 12 && hour < 17)
            return ["partly_cloudy_day", Tr.tr("Good afternoon")];
        if (hour >= 17 && hour < 21)
            return ["partly_cloudy_night", Tr.tr("Good evening")];
        return ["bedtime", Tr.tr("Good night")];
    }

    implicitWidth: row.implicitWidth + Tokens.padding.large * 2 * s
    implicitHeight: row.implicitHeight + Tokens.padding.small * 2 * s
    radius: Tokens.rounding.full
    color: Colours.tPalette.m3surfaceContainer

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small * root.s

        MaterialIcon {
            anchors.verticalCenter: parent.verticalCenter
            text: root.period[0]
            color: Colours.palette.m3onSurfaceVariant
            fontStyle: Tokens.font.icon.builders.small.scale(root.s).build()
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            text: `${root.period[1]}, ${SysInfo.user}`
            color: Colours.palette.m3onSurfaceVariant
            font: Tokens.font.body.builders.medium.scale(root.s).build()
        }
    }
}
