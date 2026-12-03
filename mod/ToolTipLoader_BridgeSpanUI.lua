-- ToolTipHelper loads ToolTipLoader_* in the host UI context.
local context = ContextPtr and ContextPtr:GetID();
local adapters = {
    ProductionPanel = "ProductionPanel_BridgeSpan",
    WorldInput = "WorldInput_BridgeSpan",
    CityPanelOverview = "BS_CityOverview",
    ReportScreen = "BS_ReportScreen",
    MapPinPopup = "MapPinPopup_BridgeSpan",
};
local adapter = adapters[context];
if not adapter or BS_BridgeUIRegistered then return; end
BS_BridgeUIRegistered = true;

-- At include time the host is still defining its functions. Attach after
-- startup, including when the UI is reloaded in an already running game.
local function install()
    Events.LoadGameViewStateDone.Remove(install);
    Events.GameCoreEventPublishComplete.Remove(install);
    include(adapter);
end
Events.LoadGameViewStateDone.Add(install);
Events.GameCoreEventPublishComplete.Add(install);
