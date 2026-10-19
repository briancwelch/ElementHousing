-- Exercise optional navigation APIs and prompt-free replacement through the actual placement paths.
ElementHousingDB = { settings = { waypointConfirm = true } }
EH:Initialize()
Check(EH.db.settings.waypointConfirm == nil and EH.defaults.settings.waypointConfirm == nil,
    "Existing accounts retire the confirmation setting")
Check(EH.options.args.waypoints.args.waypointConfirm == nil and not StaticPopupDialogs.ELEMENTHOUSING_WAYPOINT
    and not StaticPopupDialogs.ELEMENTHOUSING_MAP_WAYPOINT, "No waypoint prompt option or dialog remains")
-- Any replacement prompt is a test failure, even when the account previously enabled confirmations.
StaticPopup_Show = function() error("Waypoint placement must never prompt") end
local added, removed, arrows, navigations, pins

-- Model documented provider calls, retaining opaque TomTom UIDs and their coordinate/title deduplication.
local function Providers(tomtom, waypointUI)
    added, removed, arrows, navigations, pins = {}, {}, {}, {}, {}
    EH.tomtomWaypoint, EH.tomtomOwner = nil, nil
    TomTom, WaypointUIAPI = nil, nil
    if tomtom then
        TomTom = {
            -- TomTom accepts normalized coordinates and returns an opaque, reusable UID.
            AddWaypoint = function(self, mapID, x, y, options)
                Check(self == TomTom, "TomTom AddWaypoint uses method calling convention")
                added[#added + 1] = { mapID = mapID, x = x, y = y, options = options }
                local key = mapID .. ":" .. x .. ":" .. y .. ":" .. options.title
                pins[key] = pins[key] or {}
                return pins[key]
            end,
            -- Removal targets the exact prior UID instead of clearing the user's entire TomTom list.
            RemoveWaypoint = function(self, uid)
                Check(self == TomTom, "TomTom RemoveWaypoint uses method calling convention")
                removed[#removed + 1] = uid
            end,
            -- Arrow changes are explicit so the Waypoint UI TomTom bridge is never invoked with both loaded.
            SetCrazyArrow = function(self, uid, distance, title)
                Check(self == TomTom and type(uid) == "table" and distance == 10, "TomTom arrow receives its UID and arrival radius")
                arrows[#arrows + 1] = { uid = uid, title = title }
            end,
        }
    end
    if waypointUI then
        WaypointUIAPI = { Navigation = {
            -- Waypoint UI's public function accepts one options table with percentage coordinates.
            NewUserNavigation = function(options)
                Check(type(options) == "table" and options.mapID == 100, "Waypoint UI uses function calling convention")
                navigations[#navigations + 1] = options
                return options
            end,
        } }
    end
end

locations[66250] = { status = 0, mapID = 100, x = .4, y = .6, targetType = 1 }
vendors[66250] = { creatureName = "Integration vendor" }
local entry = EH:MakeEntry({ recordID = 66250, entryType = 1, itemID = 245284,
    name = "Integration chair", sourceText = "Vendor: Integration vendor" })
for _, tomtom in ipairs({ false, true }) do
    for _, waypointUI in ipairs({ false, true }) do
        for _, tracked in ipairs({ false, true }) do
            Providers(tomtom, waypointUI)
            EH.db.settings.superTrack, supertracked = tracked, false
            waypoint = { mapID = 200, x = .1, y = .2 }
            Check(EH:VendorWaypoint(entry) and waypoint.mapID == 100 and waypoint.x == .4,
                "Every provider combination immediately replaces the native destination")
            Check(supertracked == tracked, "Explicit native navigation follows the tracking preference")
            Check(#added == (tomtom and 1 or 0), "TomTom receives a pin whenever it is available")
            Check(#navigations == (waypointUI and tracked and 1 or 0), "Waypoint UI receives navigation only when tracking is enabled")
            Check(#arrows == (tomtom and tracked and not waypointUI and 1 or 0),
                "Waypoint UI handles navigation when both addons are loaded, avoiding its TomTom prompt")
            if tomtom then
                local call = added[1]
                Check(call.mapID == 100 and call.x == .4 and call.y == .6 and call.options.title == "Integration vendor",
                    "TomTom receives native coordinates and the resolved vendor name")
                Check(call.options.from == "ElementHousing" and call.options.persistent == false
                    and call.options.silent == true and call.options.crazy == false,
                    "TomTom pins are temporary and cannot autoqueue through Waypoint UI's bridge")
            end
            if #navigations > 0 then
                local call = navigations[1]
                Check(call.x == 40 and call.y == 60 and call.name == "Integration vendor" and call.flags == "ElementHousing",
                    "Waypoint UI receives percentage coordinates and a named ElementHousing destination")
            end
        end
    end
end

Providers(true, false); EH.db.settings.superTrack = true
EH:VendorWaypoint(entry)
local first = EH.tomtomWaypoint
locations[66250].x = .2; EH:VendorWaypoint(entry)
Check(#removed == 1 and removed[1] == first, "A new destination replaces only the prior ElementHousing TomTom pin")
local second = EH.tomtomWaypoint
EH:VendorWaypoint(entry)
Check(EH.tomtomWaypoint == second and #removed == 1 and #arrows == 3,
    "Repeated navigation reactivates an existing TomTom pin without removing it")
-- A third-party arrow cleanup hook may clear native navigation while removing the old TomTom pin.
TomTom.RemoveWaypoint = function() waypoint = nil end
locations[66250].x = .3
Check(EH:VendorWaypoint(entry) and waypoint and waypoint.x == .3,
    "The new native destination is placed after optional cleanup hooks")
locations[66250].x = .2

Providers(true, true)
TomTom.AddWaypoint = function() error("Optional provider failure") end
Check(EH:VendorWaypoint(entry) and waypoint.x == .2 and #navigations == 1,
    "TomTom errors cannot prevent the native waypoint or direct Waypoint UI navigation")
Providers(true, true)
WaypointUIAPI.Navigation.NewUserNavigation = function() error("Optional provider failure") end
Check(EH:VendorWaypoint(entry) and waypoint.x == .2 and #added == 1 and #arrows == 0,
    "Waypoint UI errors retain the native destination without invoking its TomTom prompt bridge")
local isLoaded = C_AddOns.IsAddOnLoaded
C_AddOns.IsAddOnLoaded = function(name) return name == "WaypointUI" end
WaypointUIAPI.Navigation.NewUserNavigation = nil
Check(EH:VendorWaypoint(entry) and waypoint.x == .2 and #arrows == 0,
    "A loaded Waypoint UI with an unavailable API still cannot trigger its TomTom replacement prompt")
C_AddOns.IsAddOnLoaded = isLoaded
local before, count = waypoint, #added
combat = true
Check(not EH:VendorWaypoint(entry) and waypoint == before and #added == count, "Combat prevents all native and optional waypoint changes")
combat = false
Check(not EH:SetWaypoint({ mapID = 100, x = 0/0, y = .5 }, "Invalid") and waypoint == before and #added == count,
    "Invalid coordinates never reach optional providers")
Check(not EH:SetWaypoint({ mapID = 99999, x = .5, y = .5 }, "Unsupported") and waypoint == before,
    "Unsupported maps preserve all destinations")

Providers(true, true)
C_Housing = C_Housing or {}
C_Housing.GetCurrentNeighborhoodGUID = function() return "CURRENT" end
C_Housing.GetUIMapIDForNeighborhood = function() return 100 end
Check(EH:NeighborhoodWaypoint({ mapID = 100, x = .12, y = .34, label = "Plot 7", neighborhoodGUID = "CURRENT" }),
    "Neighborhood map destinations use the shared prompt-free placement path")
Check(#added == 1 and added[1].x == .12 and added[1].options.title == "Plot 7"
    and #navigations == 1 and navigations[1].x == 12 and navigations[1].y == 34,
    "Neighborhood destinations reach both optional providers with their required coordinate units")
