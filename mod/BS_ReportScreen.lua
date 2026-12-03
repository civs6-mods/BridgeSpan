if type(GetCityData) ~= "function" then return; end
include("BS_VisibleBuildings");

local baseGetCityData = GetCityData;
local function visible(data, ...)
    return BS_VisibleCityData(data, true), ...;
end
function GetCityData(...)
    return visible(baseGetCityData(...));
end
