pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../config"
import "../../port/i18n"
import "../../components"
import "../../components/controls"
import "../../services"

// The notification list, the to-do lists and the notepad as tabs of one card, after Novae's
// notification panel. The utilities panel's timer button puts the clocks in their place.
Item {
    id: root

    required property Props props
    required property ScreenState screenState

    readonly property var tabs: [
        {
            key: "notifications",
            icon: "notifications",
            text: Tr.tr("Notifications")
        },
        ...(Config.sidebar.todo ? [
                {
                    key: "todo",
                    icon: "checklist",
                    text: Tr.tr("To-do")
                }
            ] : []),
        ...(Config.sidebar.notes ? [
                {
                    key: "notes",
                    icon: "edit_note",
                    text: Tr.tr("Notepad")
                }
            ] : [])]
    // A tab turned off while it was open falls back to the notifications
    readonly property int tab: Math.max(0, indexOf(screenState.sidebarTab))
    // Where the tab switch is, in tabs, through its animation
    property real tabPos: tab

    function indexOf(key: string): int {
        return tabs.findIndex(t => t.key === key);
    }

    Behavior on tabPos {
        Anim {}
    }

    ColumnLayout {
        id: layout

        anchors.fill: parent
        spacing: Tokens.spacing.medium

        SegmentedBar {
            Layout.fillWidth: true
            visible: !root.screenState.timerPane && root.tabs.length > 1
            compact: true
            model: root.tabs
            currentIndex: root.tab
            onActivated: index => root.screenState.sidebarTab = root.tabs[index].key
        }

        Item {
            id: panes

            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true

            Pane {
                key: "notifications"

                NotifDock {
                    objectName: "sidebarNotifications"

                    props: root.props
                    screenState: root.screenState
                }
            }

            Pane {
                key: "todo"

                TodoTab {
                    anchors.fill: parent
                    open: root.screenState.sidebarTab === "todo"
                    screenState: root.screenState
                }
            }

            Pane {
                key: "notes"

                NotepadTab {
                    anchors.fill: parent
                    open: root.screenState.sidebarTab === "notes"
                    screenState: root.screenState
                }
            }

            StyledRect {
                anchors.fill: parent
                visible: root.screenState.timerPane
                radius: Tokens.rounding.large
                color: Colours.tPalette.m3surfaceContainerLow

                TimerPane {
                    anchors.fill: parent
                    anchors.margins: Tokens.padding.medium
                }
            }
        }

        StyledRect {
            Layout.topMargin: Tokens.padding.large - layout.spacing
            Layout.fillWidth: true
            implicitHeight: 1

            color: Colours.tPalette.m3outlineVariant
        }
    }

    // A click where there is something to type or set keeps a hovered sidebar open when the pointer
    // leaves. Only looks at the press: it is passed on to whatever is underneath
    MouseArea {
        anchors.fill: parent
        enabled: root.screenState.sidebarHovered && (root.screenState.timerPane || root.tab > 0)
        onPressed: mouse => {
            root.screenState.sidebarHovered = false;
            mouse.accepted = false;
        }
    }

    // The panes sit side by side and slide past each other, fading as they go
    component Pane: StyledRect {
        required property string key
        readonly property int index: root.indexOf(key)
        readonly property real offset: index - root.tabPos

        x: offset * panes.width * 0.6
        width: panes.width
        height: panes.height
        opacity: index < 0 ? 0 : 1 - Math.min(1, Math.abs(offset))
        visible: opacity > 0 && !root.screenState.timerPane
        radius: Tokens.rounding.large
        color: Colours.tPalette.m3surfaceContainerLow
    }
}
