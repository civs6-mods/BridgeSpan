BridgeSpanDistrict = {};
local B=BridgeSpanDistrict;
B.Key="BS_DistrictBridges_v2";
B.LegacyKey="BS_DistrictBridge_v1";
B.LegacyPendingKey="BS_DistrictBridgePlan_v1";
function B.PendingKey(anchor)
    return "BS_DistrictBridgePlan_v2:"..anchor;
end
function B.IsBridgeDistrict(row)
    return row and row.DistrictType:match("^DISTRICT_BS_")~=nil;
end
function B.Length(districtType)
    local row=GameInfo.Districts[districtType];
    if not row then return; end
    local span,direction=row.DistrictType:match("^DISTRICT_BS_BRIDGE_([123])_D([0-5])$");
    if span then return tonumber(span),tonumber(direction); end
    return tonumber(row.DistrictType:match("^DISTRICT_BS_BRIDGE_([123])$"));
end
function B.PlacementDistrict(plan)
    return GameInfo.Districts["DISTRICT_BS_BRIDGE_"..plan.Span.."_D"..plan.Direction];
end
function B.Marker(plan, segment, slot)
    return "BUILDING_BS_TILE_"..segment.."_S"..slot;
end
function B.SupportName(span, direction, segment)
    return "DISTRICT_BS_SUPPORT_"..segment.."_N"..span.."_D"..direction;
end
function B.District(plan, segment)
    local name;
    if segment==1 then name=plan.Root or "DISTRICT_BS_BRIDGE_"..plan.Span;
    elseif plan.TileArt then name=B.SupportName(plan.Span,plan.Direction,segment);
    else name="DISTRICT_BS_SUPPORT_"..segment; end
    return GameInfo.Districts[name];
end
function B.BelongsToCity(plot, city)
    local purchaseCity=plot and Cities.GetPlotPurchaseCity(plot);
    return purchaseCity and purchaseCity:GetID()==city:GetID()
        and purchaseCity:GetOwner()==city:GetOwner();
end
function B.Records(city)
    local records=city:GetProperty(B.Key);
    if records then return records; end
    records={};
    local legacy=city:GetProperty(B.LegacyKey);
    if legacy then
        legacy.Slot=1;
        records[tostring(legacy.Anchor)]=legacy;
    end
    return records;
end
local function bank(plot)
    if not plot or plot:IsWater() or plot:IsMountain()
        or plot:GetDistrictType()==GameInfo.Districts.DISTRICT_CANAL.Index then return false; end
    if plot:IsCity() then
        local city=Cities.GetPlotPurchaseCity(plot);
        -- City Canal Rework uses this property to enable its canal appearance.
        return city and not city:GetProperty("NAVIGABLE");
    end
    return true;
end
local function hasBridgeheadCliff(land,water,direction)
    -- The map generator stores each land-to-water edge on one of its two plots.
    local D=DirectionTypes;
    if direction==D.DIRECTION_NORTHEAST then return water:IsNEOfCliff(); end
    if direction==D.DIRECTION_EAST then return land:IsWOfCliff(); end
    if direction==D.DIRECTION_SOUTHEAST then return land:IsNWOfCliff(); end
    if direction==D.DIRECTION_SOUTHWEST then return land:IsNEOfCliff(); end
    if direction==D.DIRECTION_WEST then return water:IsWOfCliff(); end
    return water:IsNWOfCliff();
end
function B.HasEmbarkTechnology(owner)
    -- Native bridge traversal still requires the player's embark capability.
    local tech=GameInfo.Technologies.TECH_SHIPBUILDING;
    return tech~=nil and Players[owner]:GetTechs():HasTech(tech.Index);
end
local function hasBridgeTechnology(owner,span)
    -- Only the two player-facing entries appear in the technology UI.
    local district=GameInfo.Districts[span==1 and "DISTRICT_BS_BRIDGE_1" or "DISTRICT_BS_BRIDGE_2"];
    local tech=district.PrereqTech and GameInfo.Technologies[district.PrereqTech];
    return not tech or Players[owner]:GetTechs():HasTech(tech.Index);
end
function B.KeepsFeature(feature)
    if feature==-1 then return false; end
    local row=GameInfo.Features and GameInfo.Features[feature];
    local xp=row and GameInfo.Features_XP2 and GameInfo.Features_XP2[row.FeatureType];
    return xp~=nil and xp.ValidDistrictPlacement and not row.Removable and not row.NaturalWonder;
end
local function knowsTech(player,name)
    if not name then return true;end
    local row=GameInfo.Technologies[name];
    return row and player:GetTechs():HasTech(row.Index);
end
local function visibleBonus(player,resource)
    local row=GameInfo.Resources and GameInfo.Resources[resource];
    if not row or row.ResourceClassType~="RESOURCECLASS_BONUS" then return false;end
    local resources=player:GetResources();
    if resources.IsResourceVisible and not resources:IsResourceVisible(row.Hash) then return false;end
    if not knowsTech(player,row.PrereqTech) then return false;end
    if not row.PrereqCivic then return true;end
    local civic=GameInfo.Civics[row.PrereqCivic];
    return civic and player:GetCulture():HasCivic(civic.Index);
end
function B.CanClearPlot(city,plot,district)
    local feature=plot:GetFeatureType();local improvement=plot:GetImprovementType();
    local resource=plot:GetResourceType();local player=Players[city:GetOwner()];
    if resource~=-1 and not visibleBonus(player,resource) then return false;end
    if feature~=-1 and not B.KeepsFeature(feature) then
        local row=GameInfo.Features and GameInfo.Features[feature];
        if not row or not row.Removable or row.NaturalWonder then return false;end
        if not knowsTech(player,row.RemoveTech) then return false;end
    end
    if improvement~=-1 then
        local row=GameInfo.Improvements and GameInfo.Improvements[improvement];
        if not row or not row.Removable or row.BarbarianCamp or row.Goody or row.ImprovementOnRemove then return false;end
    end
    if feature~=-1 or improvement~=-1 or resource~=-1 then
        return plot:CanHaveDistrict(district.Index,city:GetOwner(),city:GetID());
    end
    return true;
end
function B.Occupants(plot)
    local feature=plot:GetFeatureType();local resource=plot:GetResourceType();local improvement=plot:GetImprovementType();
    return {Feature=feature,KeepFeature=B.KeepsFeature(feature),Resource=resource,
        Count=resource~=-1 and plot:GetResourceCount() or 0,Improvement=improvement,
        Owner=improvement~=-1 and plot:GetImprovementOwner() or -1,
        Pillaged=improvement~=-1 and plot:IsImprovementPillaged() or false};
end
function B.NeedsSupportClearance(plan)
    for i=2,plan.Span do
        local s=plan.Clearance[tostring(plan.Plots[i])];
        if s.Resource~=-1 or s.Improvement~=-1 or (s.Feature~=-1 and not s.KeepFeature) then return true;end
    end
    return false;
end
function B.ClearanceKey(plan,first)
    local parts={plan.Anchor,plan.Span,plan.Direction,plan.Start,plan.Finish};
    for i=first or 1,#plan.Plots do
        local index=plan.Plots[i];
        local s=plan.Clearance[tostring(index)];
        parts[#parts+1]=table.concat({index,s.Feature,s.KeepFeature and 1 or 0,s.Resource,s.Count,
            s.Improvement,s.Owner,s.Pillaged and 1 or 0},",");
    end
    return table.concat(parts,"|");
end
function B.SameClearance(a,b)
    return B.ClearanceKey(a)==B.ClearanceKey(b);
end
-- A placed, capped directional support can veto all further placements of
-- its own type. Probe the generic support, which also permits mid-channel
-- tiles that do not touch land. Actual art and construction stay directional.
function B.SiteDistrict(n,i)
    if i>1 then return GameInfo.Districts.DISTRICT_BS_SUPPORT_2;end
    return GameInfo.Districts["DISTRICT_BS_BRIDGE_"..n];
end
function B.Find(city,anchor,n,d,allowRoot)
    if not city or not anchor or not n or n<1 or n>3 or not d or d%1~=0 or d<0 or d>5 then return; end
    local owner=city:GetOwner();
    if not hasBridgeTechnology(owner,n) then return; end
    -- Existing work sites are recovered separately; only gate new starts.
    if not allowRoot and not B.HasEmbarkTechnology(owner) then return; end
    local start=Map.GetAdjacentPlot(anchor:GetX(),anchor:GetY(),(d+3)%6);
    if not bank(start) then return; end
    local reserved={};
    for _,plan in pairs(B.Records(city)) do
        if plan.Anchor~=anchor:GetIndex() then
            for _,index in ipairs(plan.Plots) do reserved[index]=true; end
        end
    end
    local plots,clearance={},{};local seen={[start:GetIndex()]=true};local plot=anchor;
    local root;
    for i=1,n do
        if not plot or seen[plot:GetIndex()] or reserved[plot:GetIndex()] or not plot:IsWater()
            or not GameInfo.Terrains[plot:GetTerrainType()].ShallowWater
            or plot:GetOwner()~=owner then return; end
        if not B.BelongsToCity(plot,city) then return; end
        local district=plot:GetDistrictType();
        if district~=-1 then
            if i~=1 or not allowRoot or plot:GetResourceType()~=-1 then return; end
            local span,direction=B.Length(district);
            if span~=n or (direction and direction~=d) then return; end
            if direction then root=GameInfo.Districts[district].DistrictType; end
        else
            if not B.CanClearPlot(city,plot,B.SiteDistrict(n,i)) then return;end
        end
        clearance[tostring(plot:GetIndex())]=B.Occupants(plot);
        plots[i]=plot:GetIndex();seen[plot:GetIndex()]=true;
        plot=Map.GetAdjacentPlot(plot:GetX(),plot:GetY(),d);
    end
    if not bank(plot) or seen[plot:GetIndex()] then return; end
    if hasBridgeheadCliff(start,anchor,d)
        or hasBridgeheadCliff(plot,Map.GetPlotByIndex(plots[n]),(d+3)%6) then return; end
    return {Owner=owner,CityID=city:GetID(),Anchor=anchor:GetIndex(),Span=n,Direction=d,Plots=plots,
        Start=start:GetIndex(),Finish=plot:GetIndex(),Root=root,Clearance=clearance,TileArt=root~=nil};
end
function B.Options(city,anchor,n,allowRoot)
    local result,seen={},{};
    for direction=0,5 do
        local span=B.Find(city,anchor,n,direction,allowRoot);
        if span then
            -- A one-tile crossing can be described from either bank.
            local axis=math.min(span.Start,span.Finish)..":"..math.max(span.Start,span.Finish);
            if not seen[axis] then
                result[#result+1]=span;
                seen[axis]=true;
            end
        end
    end
    return result;
end

-- Both production availability and the placement lens start from the same
-- native targets, then apply the rules for the entire bridge.
function B.VisitPlacements(city, n, visit)
    local district=GameInfo.Districts["DISTRICT_BS_BRIDGE_"..n];
    local params={[CityOperationTypes.PARAM_DISTRICT_TYPE]=district.Hash};
    local targets=CityManager.GetOperationTargets(city,CityOperationTypes.BUILD,params);
    local found=false;
    for _,index in ipairs(targets and targets[CityOperationResults.PLOTS] or {}) do
        local choices=B.Options(city,Map.GetPlotByIndex(index),n,false);
        if #choices>0 then
            if not visit then return true; end
            visit(index,choices);
            found=true;
        end
    end
    return found;
end
