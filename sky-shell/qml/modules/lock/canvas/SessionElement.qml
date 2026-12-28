pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../../../config"
import "../../../port/services"
import "../../../components"
import "../../../services"

// Log out, shut down, hibernate and restart, while the settings allow them on the lock screen
StyledRect {
    id: root

    property real s: 1
    property var opts: ({})
    property var lock: null

    visible: GlobalConfig.lock.enableSessionControls
    implicitWidth: row.implicitWidth + Tokens.padding.medium * 2 * s
    implicitHeight: row.implicitHeight + Tokens.padding.medium * 2 * s
    radius: Tokens.rounding.full
    color: Colours.tPalette.m3surfaceContainer

    Row {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.small * root.s

        Repeater {
            model: ["logout", "shutdown", "hibernate", "reboot"]

            StyledRect {
                id: button

                required property string modelData

                implicitWidth: implicitHeight
                implicitHeight: icon.implicitHeight + Tokens.padding.medium * 2 * root.s
                radius: Tokens.rounding.full
                color: "transparent"

                MaterialIcon {
                    id: icon

                    anchors.centerIn: parent
                    text: Config.session.icons[button.modelData]
                    color: button.modelData === "shutdown" ? Colours.palette.m3error : Colours.palette.m3onSurface
                    fontStyle: Tokens.font.icon.builders.medium.scale(root.s * 1.1).build()
                }

                StateLayer {
                    radius: button.radius
                    onClicked: {
                        const command = Config.session.commands[button.modelData];
                        if (!SessionManager.exec(command))
                            Quickshell.execDetached(command);
                    }
                }
            }
        }
    }
}
