local _, EH = ...

-- Replace a validated native pin immediately and notify optional waypoint addons through public APIs.
function EH:SetWaypoint(point, title)
    if InCombatLockdown() then return false, "Map waypoints are unavailable during combat." end
    local location = point and self:VendorPoint(point.mapID, point.x, point.y)
    if not location or not C_Map.SetUserWaypoint or not UiMapPoint or not UiMapPoint.CreateFromCoordinates then
        return false, "This map location cannot accept a user waypoint."
    end
    title = self:Plain(title)
    if title == "" then title = "ElementHousing waypoint" end
    local navigation = WaypointUIAPI and WaypointUIAPI.Navigation
    local hasWaypointUI = navigation and type(navigation.NewUserNavigation) == "function"
    local waypointUILoaded = hasWaypointUI or self:Call(C_AddOns and C_AddOns.IsAddOnLoaded, "WaypointUI") == true
    local tomtom, tomtomUID = TomTom
    if tomtom and type(tomtom.AddWaypoint) == "function" then
        -- Disable autoqueue so Waypoint UI's TomTom bridge cannot open a replacement prompt.
        local uid = self:Call(tomtom.AddWaypoint, tomtom, location.mapID, location.x, location.y,
            { title = title, from = self.name, persistent = false, silent = true, crazy = false })
        if uid then
            if self.tomtomWaypoint and self.tomtomWaypoint ~= uid then
                self:Call(self.tomtomOwner.RemoveWaypoint, self.tomtomOwner, self.tomtomWaypoint)
            end
            self.tomtomWaypoint, self.tomtomOwner = uid, tomtom
            tomtomUID = uid
        end
    end
    -- Place the native fallback after TomTom cleanup, whose arrow hooks can clear an older native pin.
    C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(location.mapID, location.x, location.y))
    if self.db.settings.superTrack and C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
        C_SuperTrack.SetSuperTrackedUserWaypoint(true)
    end
    -- Activate TomTom explicitly, including when AddWaypoint returns an existing pin.
    if self.db.settings.superTrack and tomtomUID and not waypointUILoaded then
        self:Call(tomtom.SetCrazyArrow, tomtom, tomtomUID, 10, title)
    end
    if self.db.settings.superTrack and hasWaypointUI then
        -- Waypoint UI accepts percentages; native pins and TomTom use normalized coordinates.
        self:Call(navigation.NewUserNavigation, { name = title, mapID = location.mapID,
            x = location.x * 100, y = location.y * 100, flags = "ElementHousing" })
    end
    return true
end
