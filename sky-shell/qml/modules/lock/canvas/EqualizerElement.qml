pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes
import "../../../config"
import "../../../port/services"
import "../../../components"
import "../../../services"

// A spectrum of whatever is playing, as bars or a wave, up from the bottom of its box or down
// from the top. Fades out in silence
Item {
    id: root

    property real s: 1
    property var opts: ({})
    property var lock: null

    readonly property bool wave: opts.style === "wave"
    readonly property int count: opts.bars ?? 48
    property bool hearing: false
    property real hueShift: 0

    readonly property var levels: {
        const values = Audio.cava.values;
        const out = [];
        for (let i = 0; i < count; i++) {
            const at = i * (values.length - 1) / (count - 1);
            const low = values[Math.floor(at)] ?? 0;
            const level = low + ((values[Math.ceil(at)] ?? low) - low) * (at % 1);
            out.push(root.opts.response === "sqrt" ? Math.sqrt(level) : level);
        }
        return out;
    }

    function colourAt(t: real, alpha: real): color {
        if (root.opts.colour === "chroma")
            return Qt.hsla((t * 0.85 + root.hueShift) % 1, 0.75, Colours.light ? 0.5 : 0.68, alpha);
        const a = Colours.palette.m3primary;
        const b = root.opts.colour === "gradient" ? Colours.palette.m3tertiary : a;
        return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, alpha);
    }

    opacity: hearing ? 1 : 0
    onLevelsChanged: {
        if (!root.levels.some(l => l > 0.02))
            return;
        root.hearing = true;
        silence.restart();
        root.hueShift = (root.hueShift + 0.002) % 1;
    }

    transform: Scale {
        origin.y: root.height / 2
        yScale: root.opts.grow === "down" ? -1 : 1
    }

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    ServiceRef {
        service: Audio.cava
    }

    Timer {
        id: silence

        interval: 2000
        onTriggered: root.hearing = false
    }

    Repeater {
        model: root.wave ? 0 : root.count

        Rectangle {
            required property int index

            readonly property real slot: root.width / root.count

            x: Math.round(index * slot)
            y: root.height - height
            width: Math.max(1, Math.round(slot * 0.75))
            height: Math.max(2, root.height * root.levels[index])
            radius: root.opts.shape === "square" ? 0 : Math.min(width, height) / 2
            color: root.colourAt(index / (root.count - 1), 0.85)

            Behavior on height {
                Anim {
                    type: Anim.FastSpatial
                }
            }
        }
    }

    Shape {
        anchors.fill: parent
        visible: root.wave
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            strokeColor: "transparent"
            fillGradient: LinearGradient {
                x2: root.width

                GradientStop {
                    position: 0
                    color: root.colourAt(0, 0.6)
                }

                GradientStop {
                    position: 1
                    color: root.colourAt(1, 0.6)
                }
            }

            PathSvg {
                // Through the midpoints, so the curve stays smooth
                path: {
                    if (!root.wave)
                        return "";
                    const step = root.width / (root.count - 1);
                    const y = i => (root.height * (1 - root.levels[i])).toFixed(1);
                    let d = `M0,${root.height} L0,${y(0)}`;
                    for (let i = 0; i < root.count - 1; i++)
                        d += ` Q${(i * step).toFixed(1)},${y(i)} ${((i + 0.5) * step).toFixed(1)},${((+y(i) + +y(i + 1)) / 2).toFixed(1)}`;
                    return `${d} L${root.width},${y(root.count - 1)} L${root.width},${root.height} Z`;
                }
            }
        }
    }
}
