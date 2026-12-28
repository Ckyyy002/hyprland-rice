pragma Singleton

import QtQuick
import Quickshell
import "../../../port/i18n"
import "../../../services"

// What an element (LockPresets) starts from before its preset's own options
Singleton {
    id: root

    readonly property var textDefaults: ({
            size: "title",
            weight: "medium",
            colour: "onSurface",
            align: "left",
            uppercase: false,
            mono: false,
            spacing: 0
        })
    readonly property var defaults: ({
            password: {
                width: 340,
                label: ""
            },
            username: root.textDefaults,
            date: Object.assign({}, root.textDefaults, {
                format: "dddd, d MMMM"
            }),
            text: Object.assign({}, root.textDefaults, {
                text: Tr.tr("Welcome back"),
                colour: "variant"
            })
        })

    function optionsFor(id: string, saved: var): var {
        return Object.assign({}, root.defaults[id] ?? {}, saved ?? {});
    }

    // Those that fill a box (w, h) rather than take their natural size
    function isSized(id: string): bool {
        return ["panel", "divider", "widgets", "equalizer"].includes(id);
    }

    function colour(name: string): color {
        switch (name) {
        case "variant":
            return Colours.palette.m3onSurfaceVariant;
        case "primary":
            return Colours.palette.m3primary;
        case "secondary":
            return Colours.palette.m3secondary;
        case "tertiary":
            return Colours.palette.m3tertiary;
        default:
            return Colours.palette.m3onSurface;
        }
    }
}
