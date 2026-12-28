pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import shell.services as Ryoku
import "../port/core"
import "../config"
import "../port/i18n"
import "../port/state"
import "../utils"

// The quick toggles the dashboard grid can hold: name, icon, state, what switching it does and the
// settings page behind it. They drive the same services as modules/utilities/cards/Toggles.qml
Singleton {
    id: root

    readonly property var known: ({
            wifi: ["wifi", Tr.tr("Wi-Fi"), 1],
            bluetooth: ["bluetooth", Tr.tr("Bluetooth"), 2],
            sound: ["volume_up", Tr.tr("Sound"), 3],
            mic: ["mic", Tr.tr("Microphone"), 3],
            dnd: ["notifications_off", Tr.tr("Do not disturb"), 8],
            keepAwake: ["coffee", Tr.tr("Keep awake"), -1],
            gameMode: ["gamepad", Tr.tr("Game mode"), -1],
            nightLight: ["bedtime", Tr.tr("Night light"), -1],
            darkMode: ["dark_mode", Tr.tr("Dark mode"), 0],
            vpn: ["vpn_key", Tr.tr("VPN"), 1]
        })
    readonly property list<string> ids: Object.keys(known)

    function name(id: string): string {
        return known[id]?.[1] ?? id;
    }

    function icon(id: string): string {
        if (id === "sound" && !isOn(id))
            return "volume_off";
        if (id === "mic" && !isOn(id))
            return "mic_off";
        return known[id]?.[0] ?? "toggle_on";
    }

    // A place in nexus/PageRegistry.qml, or -1 for none
    function detailPage(id: string): int {
        return known[id]?.[2] ?? -1;
    }

    function isAvailable(id: string): bool {
        if (id === "bluetooth")
            return !!Bluetooth.defaultAdapter;
        if (id === "sound")
            return !!Audio.sink?.audio;
        if (id === "mic")
            return !!Audio.source?.audio;
        if (id === "vpn")
            return GlobalConfig.utilities.vpn.selectedProvider.length > 0 && !VPN.connecting && !VPN.disconnecting;
        return true;
    }

    function isOn(id: string): bool {
        switch (id) {
        case "wifi":
            return Nmcli.wifiEnabled;
        case "bluetooth":
            return Bluetooth.defaultAdapter?.enabled ?? false;
        case "sound":
            return !Audio.muted;
        case "mic":
            return !Audio.sourceMuted;
        case "dnd":
            return PersistentState.doNotDisturb;
        case "keepAwake":
            return RuntimeState.inhibitIdle;
        case "gameMode":
            return RuntimeState.gameMode;
        case "nightLight":
            return Ryoku.Nightlight.on;
        case "darkMode":
            return !Colours.currentLight;
        case "vpn":
            return VPN.connected;
        }
        return false;
    }

    function status(id: string): string {
        if (!isAvailable(id))
            return Tr.tr("Unavailable");
        const on = isOn(id);
        if (id === "wifi" && on && Nmcli.active)
            return Nmcli.active.ssid;
        if (id === "bluetooth" && on) {
            const connected = [...Bluetooth.devices.values].filter(d => d.state === BluetoothDeviceState.Connected).length;
            return connected > 0 ? Tr.tr("%1 connected").arg(connected) : Tr.tr("On");
        }
        if (id === "sound")
            return on ? Strings.percentOne(Audio.volume) : Tr.tr("Muted");
        if (id === "mic")
            return on ? Strings.percentOne(Audio.sourceVolume) : Tr.tr("Muted");
        if (id === "keepAwake" && Caffeine.remainingMins > 0)
            return Tr.tr("%1m").arg(Caffeine.remainingMins);
        return on ? Tr.tr("On") : Tr.tr("Off");
    }

    function toggle(id: string): void {
        if (!isAvailable(id))
            return;
        switch (id) {
        case "wifi":
            Nmcli.toggleWifi();
            break;
        case "bluetooth":
            Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
            break;
        case "sound":
            Audio.sink.audio.muted = !Audio.sink.audio.muted;
            break;
        case "mic":
            Audio.source.audio.muted = !Audio.source.audio.muted;
            break;
        case "dnd":
            PersistentState.doNotDisturb = !PersistentState.doNotDisturb;
            break;
        case "keepAwake":
            Caffeine.cycle();
            break;
        case "gameMode":
            RuntimeState.gameMode = !RuntimeState.gameMode;
            break;
        case "nightLight":
            Ryoku.Nightlight.toggle();
            break;
        case "darkMode":
            // A theme's own palette wins over the mode in Ryoku, so say so
            if (Ryoku.Theme.namedScheme)
                Toaster.toast(Tr.tr("Dark mode"), Tr.tr("Set by your colour theme"), "dark_mode");
            else
                Colours.setMode(Colours.currentLight ? "dark" : "light");
            break;
        case "vpn":
            VPN.toggle();
            break;
        }
    }
}
