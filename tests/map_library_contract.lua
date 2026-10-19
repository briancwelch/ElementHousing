-- Stand in for Blizzard's map renderer behind the bundled HereBeDragons public interface.
-- The real library sources are syntax/hash checked; these contracts do not simulate world projection.
LibStub:NewLibrary("HereBeDragons-2.0", 100000)
local pins = LibStub:NewLibrary("HereBeDragons-Pins-2.0", 100000)
pins.world, pins.mini = {}, {}
HBD_PINS_WORLDMAP_SHOW_CONTINENT = 2

-- Record native normalized positions and reject the wrong public library calling convention.
local function Add(registry, ref, icon, mapID, x, y)
    assert(type(ref) == "table" and icon.SetPoint and type(mapID) == "number")
    assert(x >= 0 and x <= 1 and y >= 0 and y <= 1)
    registry[ref] = registry[ref] or {}
    registry[ref][icon] = { mapID = mapID, x = x, y = y }
    icon:Show()
    return true
end

-- Remove only a single addon's registered icons.
local function Remove(registry, ref)
    for icon in pairs(registry[ref] or {}) do icon:Hide() end
    registry[ref] = {}
end

-- Follow the world-map API including its continent visibility flag.
function pins:AddWorldMapIconMap(ref, icon, mapID, x, y, showFlag)
    assert(showFlag == HBD_PINS_WORLDMAP_SHOW_CONTINENT)
    return Add(self.world, ref, icon, mapID, x, y)
end

-- Follow the minimap API including parent-zone visibility and hidden out-of-range pins.
function pins:AddMinimapIconMap(ref, icon, mapID, x, y, showInParentZone, floatOnEdge)
    assert(showInParentZone == true and floatOnEdge == false)
    return Add(self.mini, ref, icon, mapID, x, y)
end

-- Clear this addon's world-map registry.
function pins:RemoveAllWorldMapIcons(ref) Remove(self.world, ref) end

-- Clear this addon's minimap registry.
function pins:RemoveAllMinimapIcons(ref) Remove(self.mini, ref) end
