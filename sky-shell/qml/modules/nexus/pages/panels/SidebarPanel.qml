pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../../config"
import "../../../../port/i18n"
import "../../../../components/controls"
import "../../common"

PageBase {
    id: root

    // Ordered to match TodoClearAfter
    readonly property list<MenuItem> clearCompletedItems: [
        MenuItem {
            text: Tr.tr("Never")
        },
        MenuItem {
            text: Tr.tr("After 5 minutes")
        },
        MenuItem {
            text: Tr.tr("After a day")
        },
        MenuItem {
            text: Tr.tr("After 7 days")
        },
        MenuItem {
            text: Tr.tr("At the end of the week")
        }
    ]

    title: Tr.tr("Sidebar")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.trCtx("Enabled", "toggle label")
            checked: Config.sidebar.enabled
            onToggled: GlobalConfig.sidebar.enabled = checked
        }

        ToggleRow {
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("Reveal when the cursor reaches the screen edge")
            checked: Config.sidebar.showOnHover
            onToggled: GlobalConfig.sidebar.showOnHover = checked
        }

        StepperRow {
            last: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("Pixels dragged before the sidebar opens")
            value: Config.sidebar.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => GlobalConfig.sidebar.dragThreshold = v
        }

        SectionHeader {
            text: Tr.tr("Tabs")
        }

        ToggleRow {
            first: true
            text: Tr.tr("To-do")
            subtext: Tr.tr("Lists with deadlines and reminders")
            checked: Config.sidebar.todo
            onToggled: GlobalConfig.sidebar.todo = checked
        }

        SelectRow {
            visible: Config.sidebar.todo
            label: Tr.tr("Clear completed tasks")
            menuItems: root.clearCompletedItems
            active: root.clearCompletedItems[Config.sidebar.clearCompletedAfter]
            onSelected: item => GlobalConfig.sidebar.clearCompletedAfter = root.clearCompletedItems.indexOf(item)
        }

        ToggleRow {
            last: true
            text: Tr.tr("Notepad")
            subtext: Tr.tr("Text files from your Documents folder")
            checked: Config.sidebar.notes
            onToggled: GlobalConfig.sidebar.notes = checked
        }

        SectionHeader {
            text: Tr.tr("Power panel")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("Reveal when the cursor reaches the screen edge")
            checked: Config.session.showOnHover
            onToggled: GlobalConfig.session.showOnHover = checked
        }

        StepperRow {
            last: true
            label: Tr.tr("Button size")
            value: TokenConfig.sizes.session.button
            from: 40
            to: 96
            stepSize: 4
            onMoved: v => TokenConfig.sizes.session.button = v
        }
    }
}
