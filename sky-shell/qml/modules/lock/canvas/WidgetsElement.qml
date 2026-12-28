pragma ComponentBehavior: Bound

import QtQuick
import "../../../config"
import "../../../components"
import "../../../services"
import ".."

// A stack of the lock screen's cards. Weather, fetch, resources and battery keep their own height;
// media and notifications share what is left. Cards that do not fit whole are left out
Item {
    id: root

    property real s: 1
    property var opts: ({})
    property var lock: null

    readonly property var cards: ({
            weather: weatherCard,
            fetch: fetchCard,
            media: mediaCard,
            resources: resourcesCard,
            battery: batteryCard,
            notifs: notifsCard
        })
    readonly property real gap: Tokens.spacing.medium
    readonly property real leastFlex: 150

    // Each card's height, 0 for one left out
    readonly property var heights: {
        const natural = [];
        let used = -gap;
        let flexible = 0;
        for (let i = 0; i < repeater.count; i++) {
            const card = (repeater.itemAt(i) as Loader)?.item ?? null;
            const flex = ["media", "notifs"].includes(root.opts.widgets[i]);
            const h = !card || !card.wanted ? 0 : flex ? root.leastFlex : card.implicitHeight;
            const fits = h > 0 && used + gap + h <= root.height;
            natural.push(fits ? h : 0);
            if (fits) {
                used += gap + h;
                flexible += flex ? 1 : 0;
            }
        }
        const spare = Math.max(0, root.height - used) / Math.max(1, flexible);
        return natural.map((h, i) => h > 0 && ["media", "notifs"].includes(root.opts.widgets[i]) ? h + spare : h);
    }

    Column {
        anchors.fill: parent
        spacing: root.gap

        Repeater {
            id: repeater

            model: root.opts.widgets

            Loader {
                required property string modelData
                required property int index

                width: root.width
                height: root.heights[index] ?? 0
                visible: height > 0
                sourceComponent: root.cards[modelData]
            }
        }
    }

    Component {
        id: weatherCard

        WeatherInfo {
            readonly property bool wanted: true

            rootHeight: root.height
        }
    }

    Component {
        id: fetchCard

        Fetch {
            readonly property bool wanted: true

            rootHeight: root.height
        }
    }

    Component {
        id: mediaCard

        Media {
            readonly property bool wanted: true

            lock: root.lock
        }
    }

    Component {
        id: resourcesCard

        Resources {
            readonly property bool wanted: true
        }
    }

    Component {
        id: batteryCard

        BatteryCard {
            readonly property bool wanted: dev.isLaptopBattery
        }
    }

    Component {
        id: notifsCard

        StyledRect {
            readonly property bool wanted: true

            radius: Tokens.rounding.extraLarge
            color: Colours.tPalette.m3surfaceContainer
            clip: true

            NotifDock {
                lock: root.lock
            }
        }
    }
}
