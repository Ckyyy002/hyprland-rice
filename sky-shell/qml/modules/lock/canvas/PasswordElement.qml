pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../config"
import "../../../port/i18n"
import "../../../components"
import "../../../services"
import "../center"

// The password field, with an optional prompt before it ("Password:") and the sign-in messages
// hanging under it. With no lock (the settings preview) a dummy stands in: the real field takes the keyboard
FocusScope {
    id: root

    property real s: 1
    property var opts: ({})
    property var lock: null

    readonly property real fieldWidth: root.opts.width * root.s

    focus: true
    implicitWidth: row.implicitWidth
    implicitHeight: row.implicitHeight

    RowLayout {
        id: row

        spacing: Tokens.spacing.large * root.s

        StyledText {
            visible: root.opts.label !== ""
            text: root.opts.label
            color: Colours.palette.m3onSurface
            font: Tokens.font.mono.builders.medium.scale(root.s * 1.15).weight(Font.Bold).build()
        }

        // A set width, as the field alone is narrower until something is typed
        Loader {
            Layout.preferredWidth: root.fieldWidth
            focus: true
            sourceComponent: root.lock ? realField : dummyField
        }
    }

    Loader {
        anchors.top: parent.bottom
        anchors.topMargin: Tokens.spacing.small * root.s
        anchors.right: parent.right
        width: root.fieldWidth
        active: !!root.lock

        sourceComponent: StateMessage {
            pam: root.lock.pam
        }
    }

    Component {
        id: realField

        PasswordInput {
            // PasswordInput takes 80% of the width it is given
            centerWidth: root.fieldWidth / 0.8
            centerScale: Math.max(0.8, root.s)
            lock: root.lock
        }
    }

    Component {
        id: dummyField

        StyledRect {
            implicitHeight: 48 * root.s
            radius: Tokens.rounding.full
            color: Colours.tPalette.m3surfaceContainer

            StyledText {
                anchors.centerIn: parent
                text: Tr.tr("Enter your password")
                color: Colours.palette.m3outline
                font: Tokens.font.body.builders.medium.scale(root.s).build()
            }
        }
    }
}
