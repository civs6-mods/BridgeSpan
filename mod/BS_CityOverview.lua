if type(ViewPanelBreakdown) ~= "function" then return; end
include("BS_VisibleBuildings");
local baseBreakdown = ViewPanelBreakdown;
function ViewPanelBreakdown(data, ...)
    return baseBreakdown(BS_VisibleCityData(data, false), ...);
end
