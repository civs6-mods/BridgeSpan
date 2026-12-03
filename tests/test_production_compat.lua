local source = arg[1];
local folder = assert(source:match("^(.*[/\\])"));
function include(name) dofile(folder .. name .. ".lua"); end
local rows = {};
local function item(name, index)
    rows[name] = {DistrictType = name, Index = index};
    return {Type = name, Hash = index, Enable = true, Disabled = false, ToolTip = "host",
        GoldUnlock = true, GoldEnable = true, FaithUnlock = true, FaithEnable = true, Callback = function() end};
end
local campus = item("DISTRICT_CAMPUS", 1);
local stone = item("DISTRICT_BS_BRIDGE_1", 2);
local two = item("DISTRICT_BS_BRIDGE_2", 3);
local three = item("DISTRICT_BS_BRIDGE_3", 4);
local fresh = item("DISTRICT_BS_BRIDGE_1_D0", 5);
local resume = item("DISTRICT_BS_BRIDGE_1_D2", 6);
local repair = item("DISTRICT_BS_BRIDGE_2_D1", 7);
local complete = item("DISTRICT_BS_BRIDGE_3_D1", 8);
local support = item("DISTRICT_BS_SUPPORT_3_N3_D1", 9);
local sourceList = {two, fresh, campus, support, stone, three, resume, complete, repair};
local placed = {[6] = true, [8] = true};
local function district(index, built)
    return {GetType = function() return index; end, IsComplete = function() return built; end};
end
local city = {
    GetBuildQueue = function() return {HasBeenPlaced = function(_, hash) return placed[hash]; end}; end,
    GetDistricts = function() return {Members = function()
        return ipairs({district(8, true), district(6, true), district(6, false)});
    end}; end,
    GetOwner = function() return 0; end,
};
repair.IsPillaged = true;
support.IsPillaged = true;
local stock = {City=city, DistrictItems=sourceList, DistrictPurchases={campus,stone,repair}, Projects={}};
local combined = {City=city, Districts=sourceList, Projects={}};
GameInfo = {Districts = rows};
Modding = {IsModActive = function() error("no mod IDs should be needed"); end};
Locale = {Lookup = function(key) return key; end};
local function hostPurchase(...) return ...; end
ComposeDistrictForPurchase, GetDistrictPurchaseData, IsDistrictUnlocked = hostPurchase, hostPurchase, hostPurchase;
function GetDataHelper(id, target) assert(id==0 and target==city); return stock, nil, 42; end
function GetData() return GetDataHelper(0, city); end
function GetPanelData(data) if data=="error" then error("provider failed"); end; return data, "extra"; end
local visits, legalTwo = 0, false;
local function geometry()
    BridgeSpanDistrict.HasEmbarkTechnology = function() return true; end
    BridgeSpanDistrict.VisitPlacements = function(_, span) visits=visits+1; return span ~= 2 or legalTwo; end
end
local function expect(items, ...)
    local expected={...};
    assert(#items==#expected);
    for i,row in ipairs(items) do
        assert(row.Type==expected[i].Type and row.Hash==expected[i].Hash and row.Callback==expected[i].Callback);
    end
end
dofile(source); geometry();
local data, nilValue, last = GetData();
assert(visits==3 and nilValue==nil and last==42);
expect(data.DistrictItems, three,campus,stone,resume,repair);
assert(data.Projects==stock.Projects and data.DistrictItems[2]==campus);
expect(data.DistrictPurchases, campus);
expect(GetDataHelper(0,city).DistrictItems, three,campus,stone,resume,repair);
local result, extra = GetPanelData(combined);
expect(result.Districts, three,campus,stone,resume,repair);
assert(extra=="extra" and result.Districts[2]==campus and not result.Districts[1].GoldUnlock and not result.Districts[1].FaithEnable);
assert(three.GoldUnlock and not two.Disabled and two.Enable and #stock.DistrictPurchases==3 and #sourceList==9);
legalTwo=true;
expect(GetData().DistrictItems, two,campus,stone,resume,repair);
two.IsPillaged,placed[three.Hash]=true,true;
expect(GetPanelData(combined).Districts,two,campus,stone,three,resume,repair);
two.IsPillaged,placed[three.Hash]=false,nil;
assert(ComposeDistrictForPurchase==hostPurchase and GetDistrictPurchaseData==hostPurchase and IsDistrictUnlocked==hostPurchase);
local opaque={City=city, Districts={header=true, [2]=stone}, DistrictItems="private"};
assert(GetPanelData(opaque)==opaque and GetPanelData(false)==false);
assert(not pcall(GetPanelData,"error"));
assert(GetPanelData(nil)==nil and #GetPanelData(combined).Districts==5);
-- A panel that only exposes a standard draw function still gets the same projection.
GetData, GetDataHelper, GetPanelData = nil,nil,nil;
View=function(data,...) return data,...; end
dofile(source); geometry();
local rendered,token=View(stock,"custom-renderer");
expect(rendered.DistrictItems, two,campus,stone,resume,repair);
assert(token=="custom-renderer" and View(opaque)==opaque);
-- A completely custom UI can use the production model without installing any hooks.
local consumer = View;
dofile(folder .. "BridgeSpan_ProductionList.lua");
assert(View==consumer and not GetData);
expect(BridgeSpan_FilterProductionData(combined).Districts,two,campus,stone,resume,repair);
local unrelated = {City=city, Districts={{Type=support.Type, Hash=support.Hash, OtherFormat=true}}};
assert(BridgeSpan_FilterProductionData(unrelated)==unrelated);
print("PASS: anonymous providers, nested/direct getters, private provider + View, cached inputs, purchases and foreign layouts");
