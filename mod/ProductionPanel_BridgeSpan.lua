include("BridgeSpan_ProductionList");
local panelData = BridgeSpan_FilterProductionData;

-- GetData may call GetDataHelper. Process the final result once and preserve
-- the provider's arguments, additional returns and errors.
local reading = false;
local function project(data, ...) return panelData(data), ...; end
local function finish(ok, ...)
    reading = false;
    if not ok then error((...), 0); end
    if select("#", ...) == 0 then return; end
    return project(...);
end
local function adapt(provider)
    if type(provider) ~= "function" then return provider; end
    return function(...)
        if reading then return provider(...); end
        reading = true;
        return finish(pcall(provider, ...));
    end
end
if type(GetData) == "function" or type(GetPanelData) == "function" or type(GetDataHelper) == "function" then
    GetData, GetPanelData, GetDataHelper = adapt(GetData), adapt(GetPanelData), adapt(GetDataHelper);
elseif type(View) == "function" then
    -- Some panels have a private data provider and retain the stock renderer.
    local baseView = View;
    function View(data, ...) return baseView(panelData(data), ...); end
end
