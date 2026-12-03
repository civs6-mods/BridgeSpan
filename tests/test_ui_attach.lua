local loader, context = arg[1], arg[2];
local function event()
    local handlers = {};
    return {
        Add = function(f) assert(not handlers[f]); handlers[f] = true; end,
        Remove = function(f) handlers[f] = nil; end,
        Fire = function() for f in pairs(handlers) do f(); end end,
    };
end
Events = {LoadGameViewStateDone = event(), GameCoreEventPublishComplete = event()};
ContextPtr = {GetID = function() return context; end};
local ready, installs = false, 0;
include = function(name)
    local names = {CityPanelOverview = "BS_CityOverview", ReportScreen = "BS_ReportScreen"};
    assert(ready and name == (names[context] or context .. "_BridgeSpan"));
    installs = installs + 1;
end
for _, first in ipairs({"LoadGameViewStateDone", "GameCoreEventPublishComplete"}) do
    BS_BridgeUIRegistered = nil;
    ready, installs = false, 0;
    dofile(loader);
    dofile(loader); -- host may include ToolTipHelper again
    ready = true;
    ConfirmPlaceDistrict = function() end;
    RealizePlotArtForDistrictPlacement = function() end;
    RealizeCurrentPlaceDistrictOrWonderPlot = function() end;
    Events[first].Fire();
    Events.LoadGameViewStateDone.Fire();
    Events.GameCoreEventPublishComplete.Fire();
    assert(installs == (context == "TechTree" and 0 or 1));
end
print("PASS: bridge adapter attachment in " .. context);
