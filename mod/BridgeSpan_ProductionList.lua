if BridgeSpan_FilterProductionData then return; end
include("BridgeSpan_UIList");
if not BridgeSpanDistrict then include("BridgeSpan_DistrictCommon"); end
local B = BridgeSpanDistrict;

-- Panels may cache their raw data or reuse it in other views. Copy only the
-- containers and bridge rows we actually change; other mods keep their fields.
local function copy(source)
    local result = {};
    for key, value in pairs(source) do result[key] = value; end
    return result;
end

local function bridgeType(item)
    if type(item) ~= "table" or getmetatable(item) ~= nil or type(item.Type) ~= "string" then return nil; end
    return item.Type:match("^DISTRICT_BS_") and item.Type;
end

local function newStart(city, item, span, combined)
    if (combined and not item.Enable) or (not combined and item.Disabled) then return item, false; end
    local reason;
    if not B.HasEmbarkTechnology(city:GetOwner()) then
        reason = "LOC_BS_REQUIRES_SHIPBUILDING";
    elseif not B.VisitPlacements(city, span) then
        reason = "LOC_BS_NO_BRIDGE_SITE";
    else
        return item, true;
    end
    item = copy(item);
    if combined then
        item.Enable = false;
        item.ReasonTT = Locale.Lookup(reason);
    else
        item.Disabled = true;
        local tip = item.ToolTip or "";
        item.ToolTip = (tip ~= "" and tip .. "[NEWLINE][NEWLINE]" or "") .. Locale.Lookup(reason);
    end
    return item, false;
end

local function unfinishedDistrictTypes(city)
    local types = {};
    for _, district in city:GetDistricts():Members() do
        if not district:IsComplete() then types[district:GetType()] = true; end
    end
    return types;
end

local function filterDistricts(city, items, combined)
    if not BridgeSpan_IsUIList(items) then return items; end
    local visible = {};
    local seaIndex, seaEnabled, unfinished;
    local changed = false;
    for _, original in ipairs(items) do
        local item = original;
        local name = bridgeType(item);
        local span, direction;
        if name and combined and type(item.Enable) ~= "boolean" then name = nil; end
        if name and type(item.Hash) == "number" then
            span, direction = B.Length(name);
        end
        if span then
            if combined and (item.GoldUnlock or item.FaithUnlock or item.GoldEnable or item.FaithEnable) then
                item = copy(item);
                item.GoldUnlock, item.FaithUnlock = false, false;
                item.GoldEnable, item.FaithEnable = false, false;
            end
            local repair = item.Repair or item.IsPillaged or item.Contaminated;
            local placed = city:GetBuildQueue():HasBeenPlaced(item.Hash);
            if direction and placed and not repair then
                unfinished = unfinished or unfinishedDistrictTypes(city);
                placed = unfinished[GameInfo.Districts[name].Index];
            end
            if repair or placed then
                visible[#visible + 1] = item;
            elseif not direction then
                local enabled;
                item, enabled = newStart(city, item, span, combined);
                if span == 1 then
                    visible[#visible + 1] = item;
                elseif not seaIndex or (enabled and not seaEnabled) then
                    seaIndex = seaIndex or #visible + 1;
                    seaEnabled = enabled;
                    visible[seaIndex] = item;
                end
            end
        elseif not (name and name:match("^DISTRICT_BS_SUPPORT_")) then
            visible[#visible + 1] = item;
        end
        if item ~= original then changed = true; end
    end
    if seaEnabled and not combined then
        -- The combined start may build either length at different costs.
        local item = copy(visible[seaIndex]);
        item.ToolTip = Locale.Lookup("LOC_DISTRICT_BS_SEA_DESCRIPTION");
        visible[seaIndex] = item;
        changed = true;
    end
    if changed or #visible ~= #items then return visible; end
    return items;
end

local function filterPurchases(items)
    if not BridgeSpan_IsUIList(items) then return items; end
    local visible = {};
    for _, item in ipairs(items) do
        if not bridgeType(item) then visible[#visible + 1] = item; end
    end
    if #visible ~= #items then return visible; end
    return items;
end

function BridgeSpan_FilterProductionData(data)
    if type(data) ~= "table" or getmetatable(data) ~= nil then return data; end
    local city = data.City;
    if (type(city) ~= "table" and type(city) ~= "userdata") or type(city.GetBuildQueue) ~= "function"
        or type(city.GetDistricts) ~= "function" or type(city.GetOwner) ~= "function" then return data; end
    local standard = filterDistricts(city, data.DistrictItems, false);
    local combined = filterDistricts(city, data.Districts, true);
    local purchases = filterPurchases(data.DistrictPurchases);
    if standard == data.DistrictItems and combined == data.Districts and purchases == data.DistrictPurchases then
        return data;
    end
    local view = copy(data);
    view.DistrictItems, view.Districts, view.DistrictPurchases = standard, combined, purchases;
    return view;
end
