-- Exercise sourced coordinates on a fresh account, including ambiguous names and safe fallback priority.
local function Decor(id, source)
    return { recordID = id, entryType = 1, itemID = 900000 + id, name = "Library decor", sourceText = source,
        totalNumStored = 0, totalNumPlaced = 0, remainingRedeemable = 0, categoryIDs = {}, subcategoryIDs = {}, dataTagsByID = {} }
end

EH:Initialize()
Check(#EH.vendorLibrary == 283 and next(EH.db.vendorSources) == nil, "Fresh install loads sourced vendor data without merchant visits")
for _, route in ipairs(EH.vendorLibrary) do
    maps[route.mapID] = { mapID = route.mapID, name = route.zone, mapType = 3, parentMapID = 1 }
    Check(EH:VendorPoint(route.mapID, route.x, route.y) ~= nil, "Every bundled position is a valid native coordinate")
    Check(route.npcID == nil or route.npcID > 0, "Synthetic upstream IDs are never exposed as NPC IDs")
    Check(route.cost == nil and route.currencyType == nil, "Coordinate data never guesses an inventory or price")
end
for index, route in ipairs(EH.vendorLibrary) do
    local sourced = EH:MakeEntry(Decor(67000 + index, "Vendor: " .. route.name .. "|nZone: " .. route.zone))
    local found = false
    for _, candidate in ipairs(sourced.libraryVendors) do
        if candidate.mapID == route.mapID and candidate.x == route.x and candidate.y == route.y then found = true end
    end
    Check(found, "Every bundled vendor resolves from native source text without an observation")
end
currentMap, playerPositions[2393] = 2393, { x = .5, y = .5 }
local entry = EH:MakeEntry(Decor(66000, "Vendor: Dethelin"))
local point = EH:VendorDestination(entry)
Check(point and point.source == "library" and point.mapID == 2393 and point.x == .524 and point.y == .474,
    "Dethelin resolves before any shop visit when native tracking has no destination")
Check(entry.maps[2393] and entry.zoneNames["Silvermoon City"], "Known vendor maps enrich source zone browsing")
Check(not next(entry.currencyTypes) and EH:CostText(entry) == "Unknown", "Unseen merchant prices remain unknown")
Check(next(EH.db.vendorSources) == nil, "Bundled routes are not copied into account observations")
EH:SetFilter("vendor", "Someone else")
Check(EH:VendorDestination(entry) == nil, "Library waypoints honor the selected vendor")
EH:ResetFilters()
locations[66000] = { status = 0, mapID = 2393, x = .6, y = .7, targetType = 1 }
vendors[66000] = { creatureName = "Dethelin" }
point = EH:VendorDestination(entry)
Check(point.x == .6 and point.source == nil, "Current native tracking takes priority over the bundled position")
locations[66000] = { status = 1, mapID = 2393 }
Check(EH:VendorDestination(entry).source == "library", "Pending tracking can use an already known library destination")
locations[66000] = nil
EH.db.vendorSources[66000] = { visit = { vendorName = "Dethelin", mapID = 2393, x = .51, y = .49, costs = {} } }
Check(EH:VendorDestination(entry).x == .51, "An observed merchant route remains preferred to static coordinates")
EH.db.vendorSources[66000] = nil
local previous = { mapID = 100, x = .2, y = .3 }; waypoint = previous
EH:VendorWaypoint(entry)
Check(waypoint ~= previous and not StaticPopupDialogs.ELEMENTHOUSING_WAYPOINT, "Library navigation immediately replaces the current pin without prompting")
waypoint = previous; combat = true; EH:VendorWaypoint(entry)
Check(waypoint == previous, "Library navigation still checks combat")
combat = false; EH:VendorWaypoint(entry)
Check(waypoint.mapID == 2393 and waypoint.x == .524 and supertracked, "Library route uses native waypoint and supertracking APIs immediately")
local canSet = C_Map.CanSetUserWaypointOnMap
C_Map.CanSetUserWaypointOnMap = function() return false end
waypoint = previous; EH:VendorWaypoint(entry)
Check(waypoint == previous, "Unsupported library maps leave an existing waypoint intact")
C_Map.CanSetUserWaypointOnMap = canSet
local tracking = C_ContentTracking; C_ContentTracking = nil
Check(EH:VendorDestination(entry).source == "library", "Bundled waypoints work when optional tracking getters are unavailable")
C_ContentTracking = tracking
local ambiguous = EH:MakeEntry(Decor(66001, "Vendor: Pascal-K1N6"))
Check(#ambiguous.libraryVendors == 0, "A vendor name shared by different zones cannot guess the seller")
ambiguous = EH:MakeEntry(Decor(66002, "Vendor: Pascal-K1N6\nZone: Founder's Point"))
Check(#ambiguous.libraryVendors == 1 and ambiguous.libraryVendors[1].mapID == 2352,
    "An explicit zone distinguishes the endeavor vendor from the Mechagon NPC")
ambiguous = EH:MakeEntry(Decor(66003, "Vendor: Pascal-K1N6\nZone: Razorwind Shores"))
Check(#ambiguous.libraryVendors == 1 and ambiguous.libraryVendors[1].mapID == 2351,
    "Sourced alternate neighborhood coordinates resolve without a synthetic NPC ID")
Check(#EH:MakeEntry(Decor(66004, "Vendor: Dethelin's assistant")).libraryVendors == 0, "Name substrings cannot infer selling routes")
Check(#EH:MakeEntry(Decor(66005, "Profession: Dethelin")).libraryVendors == 0, "A vendor name cannot reclassify a profession source")
UnitFactionGroup = function() return "Horde" end
local alliance = EH:MakeEntry(Decor(66006, "Vendor: Innkeeper Belm"))
Check(EH:VendorDestination(alliance) == nil, "Opposite-faction library destinations are not chosen automatically")
UnitFactionGroup = function() return "Alliance" end
Check(EH:VendorDestination(alliance).mapID == 27, "Eligible faction can use its sourced destination")

local plural = EH:MakeEntry(Decor(66100, "|cff00ff00Vendors: Selfira Ambergrove, Sylvia Hartshorn|r|nZone: Val'sharah"))
Check(plural.vendorNames["Selfira Ambergrove"] and plural.vendorNames["Sylvia Hartshorn"],
    "Native escaped newlines and plural labels preserve each seller")
Check(not plural.vendorNames["Selfira Ambergrove, Sylvia Hartshorn"] and #plural.libraryVendors == 2,
    "Each seller resolves independently against bundled positions")
currentMap, playerPositions[641] = 641, { x = .54, y = .72 }
point = EH:VendorDestination(plural)
Check(point and point.source == "library" and point.mapID == 641 and point.x == .543,
    "Unvisited plural vendors choose the nearest supported location")
EH.filters.vendor = "Sylvia Hartshorn"
point = EH:VendorDestination(plural)
Check(point and point.vendorName == "Sylvia Hartshorn" and point.x == .546,
    "A selected plural seller has its own working waypoint before a visit")
EH:ResetFilters()
Check(not next(EH.db.vendorSources), "Escaped and plural catalog sources need no saved merchant observations")
local repeated = EH:MakeEntry(Decor(66101, "Vendor: Unquestionably Griftah|nZone: Founder's Point\nZone: Razorwind Shores"))
Check(#repeated.libraryVendors == 2, "One vendor can retain multiple native source zones")
local scoped = EH:MakeEntry(Decor(66102, "Vendor: Pascal-K1N6|nZone: Founder's Point|nVendor: Someone else|nZone: Mechagon"))
Check(#scoped.libraryVendors == 1 and scoped.libraryVendors[1].mapID == 2352,
    "Another merchant's zone cannot redirect an ambiguous vendor")
local singular = EH:MakeEntry(Decor(66103, "Vendor: Someone, the Merchant|nZone: Val'sharah"))
Check(singular.vendorNames["Someone, the Merchant"] and not singular.vendorNames.Someone,
    "A singular vendor's comma remains part of its name")
local refreshed = EH:MakeEntry(Decor(66104, "Vendor: Throska|nZone: Razorwind Shores"))
point = EH:VendorDestination(refreshed)
Check(point and point.source == "library" and point.mapID == 2351 and point.x == .39,
    "Refreshed coordinates cover previously unlisted merchants without a visit")
