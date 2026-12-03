if type(MapTacks) ~= "table" or type(MapTacks.IconOptions) ~= "function" or type(PopulateIconOptions) ~= "function" then return; end
local baseIconOptions = MapTacks.IconOptions;
include("BridgeSpan_UIList");
local function visibleOptions(grid, ...)
    if not BridgeSpan_IsUIList(grid) then return grid, ...; end
    local visible = {};
    local changed = false;
    for _, section in ipairs(grid) do
        local icons = {};
        if not BridgeSpan_IsUIList(section) then return grid, ...; end
        for _, icon in ipairs(section) do
            local name = type(icon) == "table" and icon.name;
            if type(name) == "string" and name:match("^ICON_DISTRICT_BS_")
                and name ~= "ICON_DISTRICT_BS_BRIDGE_1" and name ~= "ICON_DISTRICT_BS_BRIDGE_2" then
                changed = true;
            else
                icons[#icons + 1] = icon;
            end
        end
        if #icons == #section then visible[#visible + 1] = section;
        elseif #icons > 0 then visible[#visible + 1] = icons; end
    end
    if changed then return visible, ...; end
    return grid, ...;
end
function MapTacks.IconOptions(...) return visibleOptions(baseIconOptions(...)); end
-- The host may have populated and cached the popup during initialization.
PopulateIconOptions();
