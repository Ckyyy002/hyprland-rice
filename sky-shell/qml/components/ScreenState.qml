import Quickshell

PersistentProperties {
    required property ShellScreen modelData

    // Drawer visibilities
    property bool bar
    property bool osd
    property bool session
    property bool sessionHovered // Ryoku: opened by hovering, so leaving closes it
    property bool launcher
    property bool dashboard
    property bool utilities
    property bool sidebar
    // Opened by the pointer: no focus grab, so leaving it is noticed
    property bool sidebarHovered
    // Its tab (notifications, todo, notes), and whether the clocks are shown in place of the tabs
    property string sidebarTab: "notifications"
    property bool timerPane

    // Dashboard state
    property int dashboardTab
    property date dashboardDate: new Date()
    // The process list is open: its search field needs the keyboard
    property bool processList
}
