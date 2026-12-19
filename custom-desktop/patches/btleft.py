#!/usr/bin/env python3
"""Bluetooth bubble on the LEFT of the iris island, mirroring the Wi-Fi bubble.

Usage: btleft.py <Ryoku's inir/modules/iris/bar/IrisIsland.qml> <output>

The Wi-Fi bubble is the island's trailing satellite, so it sits close to the
island without merging into it. The matching left satellite belongs to the
"activity" bubble (media, timer, recording). Whenever that one is not using the
spot (moved elsewhere, or idle), this shows Bluetooth there instead, with the
same gap, curve and click-to-open card.
"""
import sys

src, out = sys.argv[1], sys.argv[2]
s = open(src).read()

EDITS = [
    # Bluetooth takes the left satellite while nothing else wants it.
    ("""    readonly property bool leftSatelliteShown: root.leftSatelliteRest && !root.inlineExpanded
    readonly property bool leftSatelliteRest: IrisStyle.cluster && !root.zoned
        && !root.floatingSlots.includes("left")
        && root.leftKind.length > 0
""",
     """    // Custom (btleft.py): Bluetooth takes the left satellite while no activity
    // (media, timer, recording) is using it.
    readonly property bool btLeading: IrisStyle.cluster && !root.zoned
        && !root.floatingSlots.includes("left") && root.leftKind.length === 0
        && BluetoothStatus.available
    readonly property bool leftSatelliteShown: root.leftSatelliteRest && !root.inlineExpanded
    readonly property bool leftSatelliteRest: IrisStyle.cluster && !root.zoned
        && !root.floatingSlots.includes("left")
        && (root.btLeading || root.leftKind.length > 0)
"""),
    # No album-art handoff from a satellite that shows Bluetooth.
    ("""    readonly property Item restingCover: IrisStyle.cluster && leftSatellite.shown
""",
     """    readonly property Item restingCover: IrisStyle.cluster && leftSatellite.shown && !root.btLeading
"""),
    # What it shows and what a click does.
    ("""        kind: root.leftKind
        task: root.islandActivity.length > 0 ? root.secondaryTask : root.task
        shown: root.leftSatelliteShown
        resting: root.leftSatelliteRest
        onActivated: {
            if (root.mediaBubbleCard)""",
     """        kind: root.btLeading ? "bluetooth" : root.leftKind
        task: root.islandActivity.length > 0 ? root.secondaryTask : root.task
        shown: root.leftSatelliteShown
        resting: root.leftSatelliteRest
        onActivated: {
            if (root.btLeading) root.activateBubble("bluetooth", leftSatellite)
            else if (root.mediaBubbleCard)"""),
    # The chassis lays out the bubble Bluetooth shows.
    ("""        left: IrisStyle.cluster ? root.leftKind : "",
""",
     """        left: IrisStyle.cluster ? (root.btLeading ? "bluetooth" : root.leftKind) : "",
"""),
]

for old, new in EDITS:
    if s.count(old) != 1:
        sys.stderr.write("btleft.py: anchor not found:\n" + old[:80] + "\n")
        sys.exit(1)
    s = s.replace(old, new)

open(out, "w").write(s)
