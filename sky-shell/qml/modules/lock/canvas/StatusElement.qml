import QtQuick
import Quickshell.Bluetooth
import Quickshell.Services.UPower
import "../../../config"
import "../../../port/i18n"
import "../../../services"
import "../../../utils"

// Battery, network and Bluetooth as pills
Row {
    id: root

    property real s: 1
    property var opts: ({})
    property var lock: null

    readonly property var battery: UPower.displayDevice
    readonly property bool charging: [UPowerDeviceState.Charging, UPowerDeviceState.FullyCharged, UPowerDeviceState.PendingCharge].includes(battery.state)
    readonly property int connected: Bluetooth.devices.values.filter(d => d.connected).length

    spacing: Tokens.spacing.small * s
    layoutDirection: opts.direction === "left" ? Qt.LeftToRight : Qt.RightToLeft

    Chip {
        visible: root.battery.isLaptopBattery
        s: root.s * 0.9
        icon: Icons.getBatteryIcon(root.battery.percentage, root.charging)
        text: Strings.percentOne(root.battery.percentage)
    }

    Chip {
        s: root.s * 0.9
        icon: Nmcli.activeEthernet ? "cable" : Nmcli.active ? Icons.getNetworkIcon(Nmcli.active.strength ?? 0) : "wifi_off"
        text: Nmcli.active ? Nmcli.active.ssid : Nmcli.activeEthernet ? Tr.tr("Wired") : Tr.tr("Not connected")
    }

    Chip {
        visible: Bluetooth.defaultAdapter?.enabled ?? false
        s: root.s * 0.9
        icon: root.connected > 0 ? "bluetooth_connected" : "bluetooth"
        text: root.connected > 0 ? Tr.trN("%n device", "%n devices", root.connected) : Tr.tr("On")
    }
}
