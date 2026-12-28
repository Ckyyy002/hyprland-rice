#pragma once

#include "settings/objectnode.hpp"
#include "common.hpp"
#include "enums.hpp"

namespace caelestia::shell::config {

using Qt::StringLiterals::operator""_s;
using settings::vmap;

class DashGridEntry : public settings::ObjectNode {
    CONFIG_NODE(DashGridEntry, settings::ObjectNode)

    CONFIG_PROPERTY(QString, id, {})
    CONFIG_PROPERTY(int, x, 0)
    CONFIG_PROPERTY(int, y, 0)
    CONFIG_PROPERTY(int, w, 1)
    CONFIG_PROPERTY(int, h, 1)
};
CONFIG_LIST_TYPE(DashGridEntry, DashGridList)

class DashboardPerformance : public settings::ObjectNode {
    CONFIG_NODE(DashboardPerformance, settings::ObjectNode)

    CONFIG_PROPERTY(bool, showBattery, true)
    CONFIG_PROPERTY(bool, showGpu, true)
    CONFIG_PROPERTY(bool, showCpu, true)
    CONFIG_PROPERTY(bool, showMemory, true)
    CONFIG_PROPERTY(bool, showStorage, true)
    CONFIG_PROPERTY(bool, showNetwork, true)
    CONFIG_PROPERTY(bool, graphView, true)
    CONFIG_ENUM_PROPERTY(PerfGraphColours, graphColours, PerfGraphColours::Scheme)
};

class DashboardConfig : public settings::ObjectNode {
    CONFIG_NODE(DashboardConfig, settings::ObjectNode)

    CONFIG_PROPERTY(bool, enabled, true)
    CONFIG_PROPERTY(bool, showOnHover, true)
    CONFIG_PROPERTY(bool, showDashboard, true)
    CONFIG_PROPERTY(bool, showMedia, true)
    CONFIG_PROPERTY(bool, showPerformance, true)
    CONFIG_PROPERTY(bool, showWeather, true)
    CONFIG_PROPERTY(bool, showClockSeconds, false)
    CONFIG_PROPERTY(bool, analogueClock, false)
    CONFIG_GLOBAL_PROPERTY(bool, calendarEvents, true)
    CONFIG_GLOBAL_PROPERTY(int, mediaUpdateInterval, 500)
    CONFIG_GLOBAL_PROPERTY(int, resourceUpdateInterval, 1000)
    CONFIG_PROPERTY(int, dragThreshold, 50)
    CONFIG_PROPERTY(int, gridColumns, 12)
    CONFIG_PROPERTY(int, gridRows, 6)
    CONFIG_LIST(DashGridList, grid,
        DEFAULT_ARG({
            vmap({ { u"id"_s, u"weather"_s }, { u"x"_s, 0 }, { u"y"_s, 0 }, { u"w"_s, 4 }, { u"h"_s, 2 } }),
            vmap({ { u"id"_s, u"profile"_s }, { u"x"_s, 4 }, { u"y"_s, 0 }, { u"w"_s, 5 }, { u"h"_s, 2 } }),
            vmap({ { u"id"_s, u"clock"_s }, { u"x"_s, 0 }, { u"y"_s, 2 }, { u"w"_s, 2 }, { u"h"_s, 4 } }),
            vmap({ { u"id"_s, u"calendar"_s }, { u"x"_s, 2 }, { u"y"_s, 2 }, { u"w"_s, 5 }, { u"h"_s, 4 } }),
            vmap({ { u"id"_s, u"resources"_s }, { u"x"_s, 7 }, { u"y"_s, 2 }, { u"w"_s, 2 }, { u"h"_s, 4 } }),
            vmap({ { u"id"_s, u"media"_s }, { u"x"_s, 9 }, { u"y"_s, 0 }, { u"w"_s, 3 }, { u"h"_s, 6 } }),
        }))
    CONFIG_SUBOBJECT(DashboardPerformance, performance)
};

} // namespace caelestia::shell::config
