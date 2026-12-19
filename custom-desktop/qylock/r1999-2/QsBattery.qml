// Loaded only under the Quickshell lock (Main.qml gates it): battery percent
// read from sysfs, shown under the clock. Empty label when there is no battery.
import QtQuick
import Quickshell.Io

Item {
    id: b
    property string label: ""
    property string status: ""

    Process {
        id: probe
        command: ["sh", "-c", "d=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1); [ -n \"$d\" ] && echo \"$(cat $d/capacity) $(cat $d/status)\""]
        stdout: StdioCollector {
            onStreamFinished: {
                const p = text.trim().split(" ")
                b.label = p[0] ? p[0] + "%" : ""
                b.status = p[1] || ""
            }
        }
    }
    Timer { interval: 30000; repeat: true; running: true; triggeredOnStart: true; onTriggered: probe.running = true }
}
