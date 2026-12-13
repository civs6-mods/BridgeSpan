"""Exercise confirmed clearance, including every support tile, without a game save."""
from pathlib import Path
import subprocess
(Path(__file__).resolve().parent/"build").mkdir(exist_ok=True)
root=Path(__file__).resolve().parent;repo=root.parent
fixture=(root/'fixtures/placement.lua').read_text(encoding='utf-8')
fixture=fixture.replace('Technologies={BRIDGE_TECH={Index=1}}','Technologies={BRIDGE_TECH={Index=1},TECH_SHIPBUILDING={Index=2}}')
fixture=fixture.replace('"CityRemovedFromMap","PlayerTurnActivated"','"CityRemovedFromMap","CityTransfered","PlayerTurnActivated"')
fixture+=r'''
GameInfo.Features={[2]={Removable=true,RemoveTech="TECH_REMOVE"},[3]={Removable=false},[4]={Removable=true,NaturalWonder=true}};
GameInfo.Improvements={[2]={Removable=true},[3]={Removable=false}};
GameInfo.Technologies.TECH_REMOVE={Index=3};
local cleared=0;
local turn=106;Game={GetCurrentGameTurn=function()return turn end};
local function confirm(plan,override)
 GameEvents.BridgeSpan_DistrictPlan.Fire(0,{CityID=7,Anchor=plan.Anchor,Span=plan.Span,Direction=plan.Direction,
  ConfirmedClearance=override or B.ClearanceKey(plan)});
end
TerrainBuilder={SetFeatureType=function(p,id) assert(id==-1);p.feature=id;cleared=cleared+1 end};
ImprovementBuilder={SetImprovementType=function(p,id,owner) assert(id==-1 and owner==0);p.improvement=id;cleared=cleared+1 end};
for n=1,3 do
 local anchor=setup(n,1);
 for i=0,n-1 do
  local p=Map.GetPlot(i,0);p.feature=2;p.improvement=2;
  p.CanHaveDistrict=function()return true end;
 end
 local plan=assert(B.Find(city,anchor,n,1,false),"removable bridge footprint rejected");
 assert(B.SameClearance(plan,assert(B.Find(city,anchor,n,1,false))));
 for i=0,n-1 do
  local p=Map.GetPlot(i,0);
  p.feature=3;assert(not B.Find(city,anchor,n,1,false),"nonremovable feature accepted");
  p.feature=4;assert(not B.Find(city,anchor,n,1,false),"wonder accepted");p.feature=2;
  p.improvement=3;assert(not B.Find(city,anchor,n,1,false),"permanent improvement accepted");p.improvement=2;
  p.CanHaveDistrict=function()return false end;assert(not B.Find(city,anchor,n,1,false),"native rejection ignored");p.CanHaveDistrict=function()return true end;
  p.improvement=-1;assert(not B.SameClearance(plan,assert(B.Find(city,anchor,n,1,false))),"changed confirmation accepted");p.improvement=2;
 end
 local originalTechs=Players[0].GetTechs;
 Players[0].GetTechs=function()return {HasTech=function(_,id)return id~=3 end}end;
 assert(not B.Find(city,anchor,n,1,false),"missing removal technology accepted");Players[0].GetTechs=originalTechs;
 assert(cleared==0,"preview removed something");
end
print("PASS: complete footprint checks, removal technology, native veto and changed confirmation");
local function startThree(change)
 local anchor=setup(3,1);
 for i=1,2 do local p=Map.GetPlot(i,0);p.feature=2;p.improvement=2;p.CanHaveDistrict=function()return true end end
 confirm(assert(B.Find(city,anchor,3,1,false)));
 assert(Map.GetPlot(1,0).feature==2,"script confirmation cleared without a native build");
 if change then change(Map.GetPlot(2,0)) end
 anchor.district=GameInfo.Districts.DISTRICT_BS_BRIDGE_3_D1.Index;
 Events.DistrictAddedToMap.Fire(0,1,7,anchor.x,anchor.y,anchor.district);
 assert((B.Records(city)[tostring(anchor.index)]~=nil)==(change==nil));return anchor;
end
local anchor=startThree();assert(cleared==4,"support not cleared at start");
for i=1,2 do local p=Map.GetPlot(i,0);assert(p.feature==-1 and p.improvement==-1 and p.district==-1)end
anchor.complete=true;Events.DistrictBuildProgressChanged.Fire(0,1,7,0,0,anchor.district);
assert(cleared==4,"completion cleared twice");
for i=1,2 do local p=Map.GetPlot(i,0);assert(p.feature==-1 and p.improvement==-1 and p.district~=-1)end
print("PASS: native start clears all confirmed tiles without creating supports or clearing twice");
cleared=0;anchor=startThree(function(p)p.improvement=3 end);
assert(cleared==0,"partial removal before whole-footprint validation");
assert(Map.GetPlot(1,0).feature==2 and Map.GetPlot(1,0).improvement==2,"unaffected tile modified");
print("PASS: changed later segment aborts before any support clearance");
-- Live HD case: the fishery is legal for the bridge but all hidden support
-- districts have MaxPerPlayer=0. Preview and completion must agree from both banks.
for n=2,3 do for dir=0,5 do
 local first=setup(n,dir);local step=vectors[dir+1];
 local firstRow=GameInfo.Districts["DISTRICT_BS_BRIDGE_"..n.."_D"..dir];
 local last;
 for i=1,n-1 do
  last=Map.GetPlot(step[1]*i,step[2]*i);last.improvement=2;
  last.CanHaveDistrict=function(_,typeID,owner,cid)
   assert(owner==0 and cid==7);return typeID==GameInfo.Districts.DISTRICT_BS_SUPPORT_2.Index
       or typeID==GameInfo.Districts["DISTRICT_BS_BRIDGE_"..n].Index;
  end
 end
 local plan=assert(B.Find(city,first,n,dir,false),"fishery on a support blocked a legal bridge");
 assert(B.Find(city,last,n,(dir+3)%6,false),"opposite bank rejected");
 confirm(plan);cleared=0;first.district=firstRow.Index;
 Events.DistrictAddedToMap.Fire(0,1,7,0,0,first.district);
 assert(cleared==n-1 and last.improvement==-1 and last.district==-1);
 first.complete=true;Events.DistrictBuildProgressChanged.Fire(0,1,7,0,0,first.district);
 assert(cleared==n-1 and B.Records(city)[tostring(first.index)].Complete);
 for i=2,n do
  local water=Map.GetPlotByIndex(plan.Plots[i]);
  assert(water.improvement==-1 and water.district==GameInfo.Districts[B.SupportName(n,dir,i)].Index);
 end
end end
print("PASS: script-only supports on fisheries, both banks, six directions, two and three tiles");
cleared=0;anchor=startThree(function(p)p.CanHaveDistrict=function()return false end end);
assert(cleared==0 and Map.GetPlot(1,0).improvement==2,"late native veto ignored");
local river=setup(2,1);
local second=Map.GetPlot(1,0);
GameInfo.Features[5]={FeatureType="FEATURE_REAL_RIVER_NORMAL",Removable=false};
GameInfo.Features_XP2={FEATURE_REAL_RIVER_NORMAL={ValidDistrictPlacement=true}};
second.feature=5; second.terrain=3;
second.CanHaveDistrict=function() return false end;
assert(not B.Find(city,river,2,1,false),"river feature ignored native placement veto");
second.CanHaveDistrict=function() return true end;
local crossing=assert(B.Find(city,river,2,1,false));
assert(crossing.Clearance[tostring(second.index)].KeepFeature);
river.district=GameInfo.Districts.DISTRICT_BS_BRIDGE_2_D1.Index;
Events.DistrictAddedToMap.Fire(0,1,7,river.x,river.y,river.district);
river.complete=true;Events.DistrictBuildProgressChanged.Fire(0,1,7,0,0,river.district);
assert(second.feature==5 and second.district~=-1,"river feature lost under bridge support");
GameInfo.Resources={
 [8]={ResourceClassType="RESOURCECLASS_BONUS",Hash=101},
 [9]={ResourceClassType="RESOURCECLASS_BONUS",Hash=102},
 [10]={ResourceClassType="RESOURCECLASS_STRATEGIC",Hash=103},
 [11]={ResourceClassType="RESOURCECLASS_LUXURY",Hash=104},
 [12]={ResourceClassType="RESOURCECLASS_ARTIFACT",Hash=105},
 [13]={ResourceClassType="RESOURCECLASS_BONUS",Hash=106,PrereqTech="TECH_UNKNOWN"},
};
Players[0].GetResources=function()return {IsResourceVisible=function(_,hash)return hash~=102 end}end;
ResourceBuilder={SetResourceType=function(p,id,count)p.resource=id;p.resourceCount=count or 0 end};
ImprovementBuilder.SetImprovementType=function(p,id,owner)assert(owner==0);p.improvement=id end;
local function route()
 local a=setup(3,1);local mid=Map.GetPlot(1,0);local last=Map.GetPlot(2,0);
 for _,p in ipairs({a,mid,last})do p.CanHaveDistrict=function()return true end end
 mid.resource=8;mid.resourceCount=2;mid.improvement=2;last.resource=8;
 return a,mid,last;
end
local function approve(a,override)
 local plan=assert(B.Find(city,a,3,1,false));
 confirm(plan,override);
end
local function start(a)
 a.district=GameInfo.Districts.DISTRICT_BS_BRIDGE_3_D1.Index;
 Events.DistrictAddedToMap.Fire(0,1,7,0,0,a.district);
 return B.Records(city)[tostring(a.index)];
end
local function finish(a)
 a.complete=true;Events.DistrictBuildProgressChanged.Fire(0,1,7,0,0,a.district);
end
local a,mid,last=route();
for _,p in ipairs({a,mid,last})do
 local saved=p.resource;
 for _,r in ipairs({9,10,11,12,13})do p.resource=r;assert(not B.Find(city,a,3,1,false))end
 p.resource=8;assert(B.Find(city,a,3,1,false));p.resource=saved;
end
assert(not start(a) and mid.resource==8 and mid.improvement==2,"automated build removed resources");
a,mid,last=route();approve(a,"wrong");assert(not start(a));
a,mid,last=route();approve(a);turn=turn+1;assert(not start(a));
a,mid,last=route();approve(a);mid.resourceCount=1;assert(not start(a));
a,mid,last=route();approve(a);assert(start(a));last.resource=11;finish(a);
assert(mid.resource==-1 and mid.improvement==-1 and last.resource==11,"new resource cleared");
-- A replacement of exactly the type removed at placement is still new.
a,mid,last=route();approve(a);assert(start(a));mid.resource=8;mid.resourceCount=2;mid.improvement=2;last.resource=8;
Events.LoadGameViewStateDone.Fire();finish(a);
assert(mid.resource==8 and mid.improvement==2 and last.resource==8 and last.district==-1);
-- Even with no resource present, later improvements require explicit consent.
a,mid,last=route();mid.resource=-1;last.resource=-1;
assert(not start(a) and mid.improvement==2);
-- Native placement has already removed the anchor. Restore it too if a later
-- removal fails and do not create any support districts during the attempt.
a,mid,last=route();a.resource=8;a.resourceCount=3;approve(a);a.resource=-1;
local remove=ResourceBuilder.SetResourceType;
ResourceBuilder.SetResourceType=function(p,id,count)
 if p==last and id==-1 then error("injected clearance failure") end;remove(p,id,count);
end;
assert(not start(a) and a.district==-1);ResourceBuilder.SetResourceType=remove;
assert(a.resource==8 and a.resourceCount==3 and mid.resource==8 and mid.resourceCount==2 and mid.improvement==2 and last.resource==8);
assert(mid.district==-1 and last.district==-1);
-- A v54 save has the original occupants and consent. Loading never changes
-- these tiles. Its existing agreement still applies on successful completion.
local function legacy()
 local a,mid,last=route();local r=assert(B.Find(city,a,3,1,false));
 r.ResourceConsent=true;r.Slot=1;r.TileArt=true;r.Root=B.PlacementDistrict(r).DistrictType;
 a.district=B.PlacementDistrict(r).Index;city:SetProperty(B.Key,{[tostring(a.index)]=r});
 Events.LoadGameViewStateDone.Fire();assert(mid.resource==8 and mid.improvement==2 and last.resource==8);
 return a,mid,last;
end
a,mid,last=legacy();finish(a);
assert(mid.resource==-1 and mid.improvement==-1 and last.resource==-1 and mid.district~=-1 and last.district~=-1);
a,mid,last=legacy();local originalCreate=queue.CreateIncompleteDistrict;
queue.CreateIncompleteDistrict=function(self,d,index)if index==last.index then error("test placement failure") end;originalCreate(self,d,index)end;
finish(a);queue.CreateIncompleteDistrict=originalCreate;
assert(mid.district==-1 and mid.resource==8 and mid.resourceCount==2 and mid.improvement==2 and last.resource==8,"rollback lost occupants");
a,mid,last=route();approve(a);local started=assert(start(a));
assert(not started.ResourceConsent and started.Clearance[tostring(mid.index)].Resource==-1);
assert(mid.resource==-1 and mid.improvement==-1 and last.resource==-1,"not cleared at placement");
assert(mid.district==-1 and last.district==-1 and not started.Complete);
Events.DistrictBuildProgressChanged.Fire(0,1,7,0,0,a.district);
Events.LoadGameViewStateDone.Fire();finish(a);
assert(mid.resource==-1 and mid.improvement==-1 and last.resource==-1 and mid.district~=-1 and last.district~=-1);
print("PASS: resource visibility, mandatory consent, cancellation, stale state, rollback and completion");
print("CLEARANCE_REGRESSION_PASS");
'''
out=root/'build/clearance-acceptance.lua';out.write_text(fixture,encoding='utf-8')
r=subprocess.run(['node',str(repo/'node_modules/fengari-node-cli/src/lua-cli.js'),str(out),str(repo/'mod')],capture_output=True,text=True,encoding='utf-8',check=True)
print(r.stdout,end='');print(r.stderr,end='');assert not r.stderr and 'CLEARANCE_REGRESSION_PASS' in r.stdout
