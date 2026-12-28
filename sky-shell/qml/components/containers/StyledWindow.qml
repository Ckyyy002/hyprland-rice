import Quickshell
import Quickshell.Wayland
import "../../config"

// qmllint disable uncreatable-type
PanelWindow {
    // qmllint enable uncreatable-type
    required property string name

    WlrLayershell.namespace: `sky-shell-${name}`
    color: "transparent"
}
