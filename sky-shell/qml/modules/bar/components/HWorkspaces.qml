pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../port/hyprland"
import "../../../config"
import "../../../components"
import "../../../services"
import "../../../utils"

// Horizontal workspace strip used by top/bottom bars. Mirrors the vertical one: an indicator per
// workspace (shape, text or icon), the windows on it, an active pill and optional occupied backgrounds.
StyledRect {
    id: root

    required property ShellScreen screen
    required property bool fullscreen

    readonly property HyprlandMonitor monitor: Hypr.monitorFor(screen)
    readonly property bool onSpecial: !!Hypr.specialWorkspaceFor(monitor)
    readonly property string activeWs: monitor?.activeWorkspace?.address ?? ""
    readonly property int shown: Math.max(1, Config.bar.workspaces.shown)
    readonly property int displayType: Config.bar.workspaces.displayType
    readonly property bool showWindows: Config.bar.workspaces.showWindows && Config.bar.workspaces.maxWindowIcons > 0
    // NOTE(fork): with the pointer on the strip the marks give way to the workspace numbers, so
    // they read at a glance without the display type having to be changed for it
    property bool hovered: false
    readonly property bool numbersShown: root.hovered && root.displayType === BarWorkspaceDisplay.Shapes

    readonly property var wsAddresses: {
        if (Config.bar.workspaces.showUnoccupied) {
            const offset = Math.floor((Math.max(1, Number(activeWs) || 0) - 1) / shown) * shown;
            return Array.from({
                length: shown
            }, (_, i) => Hyprland.numberAddress(monitor, offset + i + 1));
        }

        const allMonitors = !Config.bar.workspaces.perMonitor;
        const ignoredTags = GlobalConfig.bar.workspaces.ignoredTags;
        const workspaces = Hypr.workspaces.values.filter(w => Number.isInteger(Number(w.address)) && (allMonitors || w.monitor === root.monitor) && (w.address === activeWs || w.toplevels.values.some(t => !Hypr.isToplevelIgnored(t, ignoredTags))));
        const currentIdx = workspaces.findIndex(w => w.address === activeWs);
        if (currentIdx < 0)
            return [];

        const end = Math.max(Math.min(shown, workspaces.length), currentIdx + 1);
        return workspaces.slice(Math.max(0, end - shown), end).map(w => w.address);
    }

    implicitWidth: row.implicitWidth + Tokens.padding.extraSmall * 2
    implicitHeight: Tokens.sizes.bar.innerWidth

    color: Colours.tPalette.m3surfaceContainer
    radius: Tokens.rounding.full
    visible: !fullscreen
    // shortcut: a special workspace only dims the strip, the left bar lists them; port that list if it is missed
    opacity: onSpecial ? 0.5 : 1

    Behavior on opacity {
        Anim {
            type: Anim.DefaultEffects
        }
    }

    HoverHandler {
        onHoveredChanged: root.hovered = hovered
    }

    RowLayout {
        id: row

        anchors.centerIn: parent
        spacing: Tokens.spacing.extraSmall

        Repeater {
            model: ScriptModel {
                values: root.wsAddresses
            }

            Item {
                id: cell

                required property string modelData

                readonly property string ws: modelData
                readonly property list<HyprlandToplevel> toplevels: Hypr.toplevelsForWs(ws, GlobalConfig.bar.workspaces.ignoredTags)
                readonly property bool occupied: toplevels.length > 0
                readonly property bool focused: ws === root.activeWs
                readonly property bool hasWindows: occupied && root.showWindows
                readonly property bool onOtherMonitor: {
                    if (Config.bar.workspaces.perMonitor)
                        return false;
                    const mon = Hypr.workspaceByAddress(ws)?.monitor;
                    return !!(mon && mon !== root.monitor);
                }
                readonly property bool pilled: focused && Config.bar.workspaces.activeIndicator
                readonly property color fgColour: {
                    if (pilled)
                        return Colours.palette.m3onPrimary;
                    if (onOtherMonitor)
                        return Colours.palette.m3outlineVariant;
                    if (focused || occupied || Config.bar.workspaces.occupiedBg)
                        return Colours.palette.m3onSurface;
                    return Colours.layer(Colours.palette.m3outlineVariant, 2);
                }
                readonly property string wsName: Hypr.workspaceByAddress(ws)?.name ?? ws

                Layout.alignment: Qt.AlignVCenter
                implicitWidth: content.implicitWidth + Tokens.padding.small * 2
                implicitHeight: root.implicitHeight - Tokens.padding.small

                StyledRect {
                    anchors.fill: parent
                    radius: Tokens.rounding.full
                    color: cell.pilled ? Colours.palette.m3primary : Config.bar.workspaces.occupiedBg && cell.occupied ? Colours.layer(Colours.palette.m3surfaceContainerHighest, 2) : "transparent"
                }

                RowLayout {
                    id: content

                    anchors.centerIn: parent
                    spacing: Tokens.spacing.extraSmall

                    Loader {
                        Layout.alignment: Qt.AlignVCenter
                        sourceComponent: {
                            if (root.displayType === BarWorkspaceDisplay.Icons && cell.ruleIcon)
                                return iconIndicator;
                            if (root.displayType === BarWorkspaceDisplay.Shapes)
                                return shapeIndicator;
                            return textIndicator;
                        }
                    }

                    Repeater {
                        model: ScriptModel {
                            values: cell.hasWindows ? cell.toplevels.slice(0, Config.bar.workspaces.maxWindowIcons) : []
                        }

                        MaterialIcon {
                            required property var modelData

                            Layout.alignment: Qt.AlignVCenter
                            grade: 0
                            text: Icons.getAppCategoryIcon(modelData.lastIpcObject.class, "terminal")
                            color: cell.pilled ? Colours.palette.m3onPrimary : cell.onOtherMonitor ? Colours.palette.m3outlineVariant : Colours.palette.m3onSurfaceVariant
                            fontStyle: Tokens.font.icon.small
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (Hypr.focusedWorkspace?.address !== cell.ws)
                            Hypr.focusWorkspace(cell.ws);
                        else
                            Hypr.toggleSpecial("special");
                    }
                }

                readonly property string ruleIcon: Icons.matchIconRuleList(Hypr.trimWsName(wsName), GlobalConfig.bar.workspaces.workspaceIcons)

                Component {
                    id: shapeIndicator

                    Item {
                        id: shapeWrap

                        // A number is a little wider than the dot it replaces, so the cell widens
                        // into the room it needs rather than clipping the digit
                        implicitWidth: Math.max(cell.focused ? 12 : cell.occupied ? 10 : 8, shapeNum.implicitWidth)
                        implicitHeight: cell.focused ? 12 : cell.occupied ? 10 : 8

                        StyledRect {
                            id: shapeMark

                            anchors.centerIn: parent
                            implicitWidth: cell.focused ? 12 : cell.occupied ? 10 : 8
                            implicitHeight: implicitWidth
                            radius: cell.occupied ? Tokens.rounding.extraSmall : Tokens.rounding.full
                            color: cell.fgColour
                            // The number takes the cell over as the pointer arrives, so the mark
                            // shrinks back into the middle of it rather than sitting beside it
                            opacity: root.numbersShown ? 0 : 1
                            scale: root.numbersShown ? 0.5 : 1

                            Behavior on implicitWidth {
                                Anim {}
                            }

                            Behavior on opacity {
                                Anim {
                                    type: Anim.DefaultEffects
                                }
                            }

                            Behavior on scale {
                                Anim {}
                            }
                        }

                        StyledText {
                            id: shapeNum

                            anchors.centerIn: parent
                            text: Number(cell.ws)
                            color: cell.fgColour
                            font: Tokens.font.label.medium
                            opacity: root.numbersShown ? 1 : 0
                            scale: root.numbersShown ? 1 : 0.6

                            Behavior on opacity {
                                Anim {
                                    type: Anim.DefaultEffects
                                }
                            }

                            Behavior on scale {
                                Anim {}
                            }
                        }
                    }
                }

                Component {
                    id: textIndicator

                    StyledText {
                        animate: true
                        text: {
                            if (cell.focused && Config.bar.workspaces.activeLabel)
                                return Config.bar.workspaces.activeLabel;
                            if ((cell.focused || cell.occupied) && Config.bar.workspaces.occupiedLabel)
                                return Config.bar.workspaces.occupiedLabel;
                            if (Config.bar.workspaces.label)
                                return Config.bar.workspaces.label;

                            const name = Number.isInteger(Number(cell.ws)) ? Number(cell.ws) : Hypr.trimWsName(cell.wsName)[0];
                            const capitalisation = Config.bar.workspaces.capitalisation;
                            if (capitalisation === BarWorkspaceCapitalisation.Upper)
                                return String(name).toUpperCase();
                            if (capitalisation === BarWorkspaceCapitalisation.Lower)
                                return String(name).toLowerCase();
                            return name;
                        }
                        color: cell.fgColour
                        font: Tokens.font.label.medium
                    }
                }

                Component {
                    id: iconIndicator

                    MaterialIcon {
                        fill: 1
                        grade: 25
                        text: cell.ruleIcon
                        color: cell.fgColour
                    }
                }

                Behavior on implicitWidth {
                    Anim {}
                }
            }
        }
    }
}
