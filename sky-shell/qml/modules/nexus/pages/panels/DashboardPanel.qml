pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import "../../../../config"
import "../../../../port/i18n"
import "../../../../components"
import "../../../../components/controls"
import "../../../../services"
import "../../../dashboard"
import "../../common"

PageBase {
    id: root

    readonly property list<MenuItem> graphColourItems: [
        MenuItem {
            text: Tr.tr("Scheme")
            icon: "palette"
        },
        MenuItem {
            text: Tr.tr("Vibrant")
            icon: "looks"
        },
        MenuItem {
            text: Tr.tr("Monochrome")
            icon: "contrast"
        }
    ]

    title: Tr.tr("Dashboard")
    isSubPage: true

    ColumnLayout {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        width: root.cappedWidth
        spacing: Tokens.spacing.extraSmall / 2

        // General
        SectionHeader {
            first: true
            text: Tr.tr("General")
        }

        ToggleRow {
            first: true
            text: Tr.trCtx("Enabled", "toggle label")
            checked: Config.dashboard.enabled
            onToggled: GlobalConfig.dashboard.enabled = checked
        }

        ToggleRow {
            text: Tr.tr("Show on hover")
            subtext: Tr.tr("Reveal when the cursor reaches the screen edge")
            checked: Config.dashboard.showOnHover
            onToggled: GlobalConfig.dashboard.showOnHover = checked
        }

        ToggleRow {
            text: Tr.tr("Analogue clock")
            subtext: Tr.tr("Show an analogue dial instead of the digital readout")
            checked: Config.dashboard.analogueClock
            onToggled: GlobalConfig.dashboard.analogueClock = checked
        }

        ToggleRow {
            text: Tr.tr("Calendar events")
            subtext: Tr.tr("Read GNOME Calendar for the calendar and event tiles")
            checked: Config.dashboard.calendarEvents
            onToggled: GlobalConfig.dashboard.calendarEvents = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Show clock seconds")
            subtext: Tr.tr("Display seconds for the clock in the main panel")
            checked: Config.dashboard.showClockSeconds
            onToggled: GlobalConfig.dashboard.showClockSeconds = checked
        }

        // Tiles
        SectionHeader {
            text: Tr.tr("Tiles")
        }

        StyledText {
            Layout.fillWidth: true
            Layout.bottomMargin: Tokens.spacing.small
            text: Tr.tr("Hold any tile on the Dashboard tab to edit it: drag tiles to move them, drag a corner to resize, and drag new ones in from the tray underneath.")
            color: Colours.palette.m3outline
            font: Tokens.font.label.small
            wrapMode: Text.WordWrap
        }

        StepperRow {
            first: true
            label: Tr.tr("Columns")
            subtext: Tr.tr("How many cells across the grid is")
            value: Config.dashboard.gridColumns
            from: Math.max(4, ...Config.dashboard.grid.values.map(e => e.x + e.w))
            to: 16
            stepSize: 1
            onMoved: v => GlobalConfig.dashboard.gridColumns = Math.round(v)
        }

        StepperRow {
            last: true
            label: Tr.tr("Rows")
            subtext: Tr.tr("How many cells down the grid is")
            value: Config.dashboard.gridRows
            from: Math.max(2, ...Config.dashboard.grid.values.map(e => e.y + e.h))
            to: 12
            stepSize: 1
            onMoved: v => GlobalConfig.dashboard.gridRows = Math.round(v)
        }

        TextButton {
            Layout.alignment: Qt.AlignRight
            Layout.topMargin: Tokens.spacing.medium
            text: Tr.tr("Reset layout")
            type: TextButton.Tonal
            onClicked: DashTiles.resetLayout()
        }

        // Tabs
        SectionHeader {
            text: Tr.tr("Tabs")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Dashboard")
            checked: Config.dashboard.showDashboard
            onToggled: GlobalConfig.dashboard.showDashboard = checked
        }

        ToggleRow {
            text: Tr.tr("Media")
            checked: Config.dashboard.showMedia
            onToggled: GlobalConfig.dashboard.showMedia = checked
        }

        ToggleRow {
            text: Tr.tr("Performance")
            checked: Config.dashboard.showPerformance
            onToggled: GlobalConfig.dashboard.showPerformance = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Weather")
            checked: Config.dashboard.showWeather
            onToggled: GlobalConfig.dashboard.showWeather = checked
        }

        // Performance widgets
        SectionHeader {
            text: Tr.tr("Performance widgets")
        }

        ToggleRow {
            first: true
            text: Tr.tr("Graph view")
            subtext: Tr.tr("One graph with 2 minutes of history. Off uses separate cards")
            checked: Config.dashboard.performance.graphView
            onToggled: GlobalConfig.dashboard.performance.graphView = checked
        }

        SelectRow {
            label: Tr.tr("Graph colours")
            subtext: Tr.tr("Scheme uses the current colour scheme; Vibrant uses its terminal colours")
            menuItems: root.graphColourItems
            active: root.graphColourItems[Config.dashboard.performance.graphColours]
            onSelected: item => GlobalConfig.dashboard.performance.graphColours = root.graphColourItems.indexOf(item)
        }

        ToggleRow {
            text: Tr.tr("Battery")
            checked: Config.dashboard.performance.showBattery
            onToggled: GlobalConfig.dashboard.performance.showBattery = checked
        }

        ToggleRow {
            text: Tr.tr("GPU")
            checked: Config.dashboard.performance.showGpu
            onToggled: GlobalConfig.dashboard.performance.showGpu = checked
        }

        ToggleRow {
            text: Tr.tr("CPU")
            checked: Config.dashboard.performance.showCpu
            onToggled: GlobalConfig.dashboard.performance.showCpu = checked
        }

        ToggleRow {
            text: Tr.tr("Memory")
            checked: Config.dashboard.performance.showMemory
            onToggled: GlobalConfig.dashboard.performance.showMemory = checked
        }

        ToggleRow {
            text: Tr.tr("Storage")
            checked: Config.dashboard.performance.showStorage
            onToggled: GlobalConfig.dashboard.performance.showStorage = checked
        }

        ToggleRow {
            last: true
            text: Tr.tr("Network")
            checked: Config.dashboard.performance.showNetwork
            onToggled: GlobalConfig.dashboard.performance.showNetwork = checked
        }

        // Behaviour
        SectionHeader {
            text: Tr.tr("Behaviour")
        }

        StepperRow {
            first: true
            last: true
            label: Tr.tr("Drag threshold")
            subtext: Tr.tr("Pixels dragged before the dashboard opens")
            value: Config.dashboard.dragThreshold
            from: 0
            to: 200
            stepSize: 5
            onMoved: v => GlobalConfig.dashboard.dragThreshold = v
        }
    }
}
