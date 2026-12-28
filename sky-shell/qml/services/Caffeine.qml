pragma Singleton

import QtQuick
import Quickshell
import "../port/state"

// Ryoku's keep-awake with an end. Each press of the coffee toggle holds the screen on for longer,
// and the press after the last switches it off. The end is saved, as Ryoku's own switch is, so a
// restart in between cannot leave the screen on for good.
Singleton {
    id: root

    readonly property list<int> durations: [5, 10, 30, 60]
    readonly property bool timed: RuntimeState.inhibitIdle && PersistentState.awake.until > 0
    // Rounded up; 0 while off, or while on with no end
    property int remainingMins

    function cycle(): void {
        const next = root.timed ? root.durations.indexOf(PersistentState.awake.minutes) + 1 : 0;
        if (RuntimeState.inhibitIdle && (!root.timed || next >= root.durations.length)) {
            RuntimeState.inhibitIdle = false;
            return;
        }
        const minutes = root.durations[next];
        PersistentState.awake = {
            until: Date.now() + minutes * 60000,
            minutes
        };
        RuntimeState.inhibitIdle = true;
        root.update();
    }

    function update(): void {
        const left = root.timed ? PersistentState.awake.until - Date.now() : 0;
        root.remainingMins = Math.max(0, Math.ceil(left / 60000));
        if (root.timed && left <= 0)
            RuntimeState.inhibitIdle = false;
    }

    onTimedChanged: update()

    Connections {
        function onInhibitIdleChanged(): void {
            // Switched off, here or anywhere else in Ryoku: the end goes with it
            if (!RuntimeState.inhibitIdle && PersistentState.awake.until > 0)
                PersistentState.awake = {
                    until: 0,
                    minutes: 0
                };
        }

        target: RuntimeState
    }

    Timer {
        interval: 5000
        repeat: true
        running: root.timed
        triggeredOnStart: true
        onTriggered: root.update()
    }
}
