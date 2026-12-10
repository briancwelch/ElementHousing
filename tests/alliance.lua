-- Exercise native faction requirements, complete vendor coverage, and combined sidebar state.
EH:Initialize(); Check(EH:Show("catalog"), "Alliance controls construct")
Check(not EH.filters.allianceOnly, "Alliance filtering defaults off")
local pvpIndex
for index, control in ipairs(EH.filterLayout) do
    if control.button == EH.hidePvPButton then pvpIndex = index end
end
Check(pvpIndex and EH.filterLayout[pvpIndex + 1].button == EH.allianceOnlyButton,
    "Alliance Only sits immediately below the PvP toggle")
Enum.TooltipDataLineType = { ItemName = 22, UsageRequirement = 43 }
Enum.TooltipDataUsageRequirementType = { Faction = 1, Level = 5 }
ITEM_REQ_HORDE, ITEM_REQ_ALLIANCE = "Horde Only", "Alliance Only"
local tooltips = {}
C_TooltipInfo = { GetItemByID = function(id) return tooltips[id] end }
-- Create real normalized entries with a stable public item ID.
local function Decor(id, source)
    return EH:MakeEntry({ recordID = id, entryType = 1, itemID = id,
        name = "Horde-themed chair", sourceText = source or "" })
end
-- Return a native usage requirement, keeping other line types distinguishable.
local function Requirement(text, lineType, requirementType)
    return { lines = { { type = lineType or 43, requirementType = requirementType or 1, leftText = text } } }
end
tooltips[60001], tooltips[60002] = Requirement(ITEM_REQ_HORDE), Requirement(ITEM_REQ_ALLIANCE)
tooltips[60003], tooltips[60004] = Requirement("Horde Only", 22), Requirement("Horde Only", 43, 5)
tooltips[60005], tooltips[60006] = Requirement("SECRET"), { lines = "SECRET" }
Check(Decor(60001).isHordeOnly, "Native Horde-only faction requirement is excluded")
for id = 60002, 60007 do Check(not Decor(id).isHordeOnly, "Alliance/shared/flavor/restricted/pending data remains visible " .. id) end
ITEM_REQ_HORDE = "Horde uniquement"
tooltips[60008] = Requirement(ITEM_REQ_HORDE)
Check(Decor(60008).isHordeOnly, "Native faction requirements use the client's localized label")
ITEM_REQ_HORDE = "Horde Only"; tooltips[60008] = Requirement(ITEM_REQ_HORDE)
local entry = Decor(60009)
entry.sources, entry.vendorNames = { vendor = true }, { Seller = true }
entry.libraryVendors = { { vendorName = "Seller", faction = "H" } }
Check(EH:IsHordeOnlyDecor(entry), "An exclusively known Horde vendor is excluded")
for _, faction in ipairs({ "A", "N", "" }) do
    entry.libraryVendors[2] = { vendorName = "Seller", faction = faction }
    Check(not EH:IsHordeOnlyDecor(entry), "An alternate Alliance/neutral/unknown route stays visible")
end
entry.libraryVendors[2] = nil; entry.vendorNames.Unresolved = true
Check(not EH:IsHordeOnlyDecor(entry), "An unresolved alternative vendor stays visible")
entry.vendorNames.Unresolved = nil; entry.sources.quest = true
Check(not EH:IsHordeOnlyDecor(entry), "An alternate non-vendor acquisition route stays visible")
entry.sources.quest = nil; entry.libraryVendors = {}
Check(not EH:IsHordeOnlyDecor(entry), "Missing vendor faction evidence stays visible")
EH.entries = { Decor(60001), Decor(60002), Decor(60007), Decor(60008) }
EH:ApplyFilters(); Check(#EH.results == 4, "Disabled filter retains every faction")
EH.allianceOnlyButton.scripts.OnClick()
Check(EH.filters.allianceOnly and #EH.results == 2 and EH.allianceOnlyButton.text:GetText() == "Enabled",
    "Actual toggle excludes Horde-only decor and updates its caption")
EH.entries[2].isPvP = true; EH.hidePvPButton.scripts.OnClick()
Check(#EH.results == 1 and EH.results[1].info.recordID == 60007, "Alliance and PvP toggles combine")
EH:SavePreset("Alliance without PvP"); EH:ResetFilters()
Check(not EH.filters.allianceOnly and #EH.results == 4, "Reset restores every faction")
EH:LoadPreset("Alliance without PvP")
Check(EH.filters.allianceOnly and EH.filters.hidePvP and #EH.results == 1, "Presets restore combined toggles")
EH:SetFilter("allianceOnly", false)
Check(EH.db.presets["Alliance without PvP"].allianceOnly, "Current changes do not mutate the preset")
EH.db.presets.Legacy = { search = "" }; EH:LoadPreset("Legacy")
Check(EH.filters.allianceOnly == false, "Older presets receive the disabled default")
