-- Verify source grouping, branded map registrations, immediate navigation, and visibility settings.
UnitFactionGroup = function() return "Alliance" end
EH.vendorLibrary = {
    { name = "First vendor", mapID = 100, x = .2, y = .3, faction = "N", note = "Endeavor vendor" },
    { name = "Second vendor", mapID = 100, x = .2, y = .3, faction = "A" },
    { name = "Opposing vendor", mapID = 200, x = .4, y = .5, faction = "H" },
    { name = "Unavailable map vendor", mapID = 99999, x = .4, y = .5, faction = "N" },
    { name = "Invalid vendor", mapID = 100, x = 0/0, y = .4 },
    { name = "Restricted vendor", mapID = 100, x = "SECRET", y = .4 },
}
EH:Initialize()
local pins = LibStub("HereBeDragons-Pins-2.0")
local groups = EH:VendorMapGroups()
Check(#groups == 2 and groups[1].names["First vendor"] and groups[1].names["Second vendor"],
    "Colocated vendors share one icon, with invalid and opposite-faction routes excluded")
local pair = EH.vendorMapPins[groups[1].key]
Check(pair.world ~= pair.mini and pair.world:IsShown() and pair.mini:IsShown(), "World map and minimap use separate registered frames")
Check(pair.world.icon.texture == EH.vendorMapIcon and pair.mini.icon.texture == EH.vendorMapIcon,
    "All map surfaces use the original branded vendor icon regardless of nMediaTag")
Check(pins.world[EH][pair.world].x == .2 and pins.mini[EH][pair.mini].y == .3, "Map libraries receive normalized source coordinates")
pair.world.scripts.OnEnter(pair.world)
Check(GameTooltip.textValue == "ElementHousing vendors" and pair.world.alpha == 1, "Hover identifies the addon and highlights the vendor icon")
local tooltip = table.concat(GameTooltip.tooltipLines, "\n")
Check(tooltip:find("First vendor", 1, true) and tooltip:find("Second vendor", 1, true)
    and tooltip:find("Endeavor vendor", 1, true), "Grouped tooltip retains vendor names and conditional availability")
local old = { mapID = 200, x = .1, y = .1 }; waypoint = old
pair.world.scripts.OnClick(pair.world)
Check(waypoint ~= old and waypoint.mapID == 100 and waypoint.x == .2, "A world-map vendor icon immediately places its waypoint")
waypoint = old; pair.mini.scripts.OnClick(pair.mini)
Check(waypoint ~= old and waypoint.y == .3, "A minimap vendor icon uses the same navigation path")
waypoint = old; combat = true; pair.world.scripts.OnClick(pair.world)
Check(waypoint == old, "Combat prevents a map-icon waypoint change")
combat = false
local other = {}
pins.world[other] = { unrelated = true }; pins.mini[other] = { unrelated = true }
EH:SetSetting("vendorWorldMap", false)
Check(not pair.world:IsShown() and pair.mini:IsShown(), "World-map visibility toggles independently of minimap vendors")
EH:SetSetting("vendorMinimap", false)
Check(not pair.mini:IsShown() and pins.world[other].unrelated and pins.mini[other].unrelated,
    "Disabling vendor icons removes only ElementHousing registrations")
local count = #frames
EH:SetSetting("vendorWorldMap", true); EH:SetSetting("vendorMinimap", true)
EH:RefreshVendorPins(); EH:RefreshVendorPins()
Check(#frames == count, "Repeated map refreshes reuse existing icon frames")
combat = true; EH:SetSetting("vendorWorldMap", false)
Check(EH.vendorPinsDeferred and pair.world:IsShown(), "Map changes requested during combat are deferred")
combat = false; EH.events.scripts.OnEvent(EH.events, "PLAYER_REGEN_ENABLED")
Check(not EH.vendorPinsDeferred and not pair.world:IsShown(), "Deferred map changes apply when combat ends")
EH.db.vendorSources[1] = { observed = { vendorName = "Observed vendor", mapID = 100, x = .2, y = .3 } }
EH:RefreshVendorPins()
Check(pair.world.group.names["Observed vendor"] and #EH:VendorMapGroups() == 2,
    "Merchant observations enrich existing map icons without duplicate markers")
local unsupported = EH.vendorMapPins[groups[2].key]
waypoint = old; unsupported.world.scripts.OnClick(unsupported.world)
Check(waypoint == old, "Known vendor information stays visible on maps that cannot accept native waypoints")
UnitFactionGroup = function() return "Horde" end
EH.events.scripts.OnEvent(EH.events, "NEUTRAL_FACTION_SELECT_RESULT")
local opposing = false
for _, group in ipairs(EH:VendorMapGroups()) do if group.names["Opposing vendor"] then opposing = true end end
Check(opposing and not pair.world.group.names["Second vendor"], "Faction changes refresh vendor eligibility")
Check(EH.defaults.settings.vendorPinStyle == "brand" and EH.defaults.settings.vendorMinimapSize == 22,
    "Existing icon colors and 22-pixel minimap size remain the defaults")
EH:SetSetting("vendorMinimapSize", 36)
Check(pair.mini:GetWidth() == 36 and pair.mini:GetHeight() == 36 and pair.world:GetWidth() == 26,
    "The size slider immediately scales minimap vendor pins without resizing world-map icons")
for style, name in pairs({ brand = "VendorPin.tga", emerald = "VendorPin-Emerald.tga", amber = "VendorPin-Amber.tga", rose = "VendorPin-Rose.tga" }) do
    EH:SetSetting("vendorPinStyle", style)
    Check(EH.vendorMapIcon:sub(-#name) == name and pair.world.icon.texture == EH.vendorMapIcon
        and pair.mini.icon.texture == EH.vendorMapIcon, "Every color choice updates existing map icons immediately")
end
EH.db.settings.vendorPinStyle = "unknown"; EH.db.settings.vendorMinimapSize = 0/0
EH:RefreshVendorPins()
Check(EH.vendorMapIcon:find("Media\\VendorPin.tga", 1, true) and pair.mini:GetWidth() == 22,
    "Invalid saved color and size values fall back to the original artwork and scale")
EH:SetSetting("vendorMinimapSize", 999)
Check(pair.mini:GetWidth() == 48, "The minimap size remains within practical bounds")
Check(EH.options.args.waypoints.args.vendorWorldMap.type == "toggle"
    and EH.options.args.waypoints.args.vendorMinimap.type == "toggle", "Map icons expose independent on/off controls")
if WindToolsIgnores then
    local launcher = LibStub("LibDBIcon-1.0"):GetMinimapButton("ElementHousing")
    Check(not WindToolsIgnores(launcher), "WindTools can still collect the single real ElementHousing launcher")
    local anonymous = CreateFrame("Button", nil, Minimap)
    Check(not WindToolsIgnores(anonymous), "Reproduce the anonymous marker classification that caused launcher duplication")
    for _, icons in pairs(EH.vendorMapPins) do
        for _, pin in pairs(icons) do
            for _ = 1, 3 do
                pin:Hide(); pin:Show()
                Check(WindToolsIgnores(pin) == true, "Installed WindTools ignores vendor pins through visibility changes during minimap zoom")
            end
        end
    end
end
EH:SetSetting("vendorWorldMap", false); EH:SetSetting("vendorMinimap", false)
EH:SetSetting("vendorPinStyle", "brand"); EH:SetSetting("vendorMinimapSize", 22)
Check(not pair.world:IsShown() and not pair.mini:IsShown(), "Changing style or size never reenables disabled vendor icons")
