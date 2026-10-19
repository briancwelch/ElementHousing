local _, EH = ...
EH.vendorMapIcon = "Interface\\AddOns\\ElementHousing\\Media\\VendorPin.tga"
local pinCount = 0
local textures = { brand = "VendorPin", emerald = "VendorPin-Emerald", amber = "VendorPin-Amber", rose = "VendorPin-Rose" }

-- Resolve only bundled style names, retaining the original artwork for missing or invalid preferences.
function EH:VendorMapTexture()
    return "Interface\\AddOns\\ElementHousing\\Media\\" .. (textures[self.db.settings.vendorPinStyle] or textures.brand) .. ".tga"
end

-- Accept finite normalized source coordinates without requiring waypoint support on the map.
local function Coordinate(value, maximum)
    return EH:Readable(value) and type(value) == "number" and value == value and value >= 0 and value <= maximum
end

-- Combine colocated vendors, retaining faction eligibility and conditional source notes.
function EH:VendorMapGroups()
    local groups, faction = {}, self:Call(UnitFactionGroup, "player")
    -- Merge a public static or observed location without trusting saved markup or invalid coordinates.
    local function add(route, name)
        if type(route) ~= "table" or not Coordinate(route.mapID, 100000) or route.mapID < 1 or route.mapID % 1 ~= 0
            or not Coordinate(route.x, 1) or not Coordinate(route.y, 1) or route.x == 0 and route.y == 0 then return end
        if faction == "Alliance" and route.faction == "H" or faction == "Horde" and route.faction == "A" then return end
        name = self:Plain(name)
        if name == "" then return end
        local key = string.format("%d:%.6f:%.6f", route.mapID, route.x, route.y)
        local group = groups[key]
        if not group then
            group = { key = key, mapID = route.mapID, x = route.x, y = route.y, names = {}, notes = {}, zone = self:Plain(route.zone or route.zoneName) }
            groups[key] = group
        end
        group.names[name] = true
        local note = self:Plain(route.note)
        if note ~= "" then group.notes[note] = true end
    end
    for _, route in ipairs(self.vendorLibrary or {}) do add(route, route.name) end
    for _, routes in pairs(self.db.vendorSources) do
        if type(routes) == "table" then
            for _, route in pairs(routes) do
                if type(route) == "table" then add(route, route.vendorName) end
            end
        end
    end
    local result = {}
    for _, group in pairs(groups) do
        group.label = self:SourceValues(group.names)
        result[#result + 1] = group
    end
    table.sort(result, function(a, b) return a.key < b.key end)
    return result
end

-- Show source names and coordinates without inferring current stock or unlock requirements.
local function Tooltip(pin)
    local group = pin.group
    if not group then return end
    pin:SetAlpha(1)
    GameTooltip:SetOwner(pin, "ANCHOR_RIGHT")
    GameTooltip:SetText("ElementHousing vendors", .25, .78, .92)
    GameTooltip:AddLine(group.label, 1, 1, 1, true)
    local info = EH:Call(C_Map and C_Map.GetMapInfo, group.mapID)
    GameTooltip:AddLine(string.format("%s: %.1f, %.1f", info and info.name or group.zone, group.x * 100, group.y * 100), .8, .8, .8)
    local notes = EH:SourceValues(group.notes)
    if notes ~= "" then GameTooltip:AddLine(notes, 1, .8, .3, true) end
    GameTooltip:AddLine("Known vendor location; stock and availability may vary.", .7, .7, .7, true)
    GameTooltip:AddLine("Click to set a vendor waypoint.", .25, .78, .92)
    GameTooltip:Show()
end

-- Create one reusable, branded icon for each map surface; libraries own positioning and visibility.
local function Pin(size)
    pinCount = pinCount + 1
    -- Collectors such as WindTools exclude names containing Pin; these are map objects, not launchers.
    local pin = CreateFrame("Button", "ElementHousingVendorPin" .. pinCount, UIParent)
    pin:SetSize(size, size); pin:SetAlpha(.9); pin:RegisterForClicks("LeftButtonUp")
    pin.icon = pin:CreateTexture(nil, "ARTWORK"); pin.icon:SetAllPoints(); pin.icon:SetTexture(EH.vendorMapIcon)
    pin:SetScript("OnEnter", Tooltip)
    -- Restore the normal icon opacity and close only the marker's tooltip.
    pin:SetScript("OnLeave", function(widget) widget:SetAlpha(.9); GameTooltip:Hide() end)
    -- Use the shared native/TomTom/Waypoint UI destination path without opening the catalog.
    pin:SetScript("OnClick", function(widget)
        local placed, reason = EH:SetWaypoint(widget.group, widget.group and widget.group.label)
        EH:Notify(placed and ("Vendor waypoint set: " .. widget.group.label) or reason)
    end)
    pin:Hide()
    return pin
end

-- Refresh only this addon's pooled map icons, preserving other addons' pins and respecting combat.
function EH:RefreshVendorPins()
    if not self.initialized then return end
    if InCombatLockdown() then self.vendorPinsDeferred = true; return end
    self.vendorPinsDeferred = nil
    self.vendorMapIcon = self:VendorMapTexture()
    local size = self:Clamp(self.db.settings.vendorMinimapSize, 12, 48, 22)
    local pins = LibStub("HereBeDragons-Pins-2.0", true)
    if not pins then return end
    pins:RemoveAllWorldMapIcons(self); pins:RemoveAllMinimapIcons(self)
    self.vendorMapPins = self.vendorMapPins or {}
    for _, pair in pairs(self.vendorMapPins) do pair.world:Hide(); pair.mini:Hide() end
    if not self.db.settings.vendorWorldMap and not self.db.settings.vendorMinimap then return end
    for _, group in ipairs(self:VendorMapGroups()) do
        local pair = self.vendorMapPins[group.key]
        if not pair then
            pair = { world = Pin(26), mini = Pin(size) }; self.vendorMapPins[group.key] = pair
        end
        pair.mini:SetSize(size, size)
        pair.world.icon:SetTexture(self.vendorMapIcon); pair.mini.icon:SetTexture(self.vendorMapIcon)
        pair.world.group, pair.mini.group = group, group
        if self.db.settings.vendorWorldMap then
            pins:AddWorldMapIconMap(self, pair.world, group.mapID, group.x, group.y, HBD_PINS_WORLDMAP_SHOW_CONTINENT)
        end
        if self.db.settings.vendorMinimap then
            pins:AddMinimapIconMap(self, pair.mini, group.mapID, group.x, group.y, true, false)
        end
    end
end
