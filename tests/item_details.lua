-- Exercise the lower-right item action through its actual selected-item and dialog behavior.
EH:Initialize(); EH:Show(); Drain()
EH.selected = nil; EH:RenderDetails()
Check(not EH.wowheadButton.enabled, "Wowhead copy is unavailable without a selected item")
local info = { recordID = 66200, entryType = 1, itemID = 245284, name = "Selected chair", sourceText = "" }
EH.selected = EH:MakeEntry(info); EH:RenderDetails()
Check(EH.wowheadButton.enabled and EH.wowheadButton.parent == EH.details, "Selected item exposes Wowhead in the details panel")
EH.wowheadButton.scripts.OnClick()
Check(EH.textDialog:IsShown() and EH.textDialog.edit:GetText() == "https://www.wowhead.com/item=245284",
    "Copy dialog contains the item ID rather than the decor record ID")
Check(EH.textDialog.edit.focus and EH.textDialog.edit.highlighted and not EH.textDialog.ok:IsShown(),
    "Link opens selected and focused for native Ctrl+C with no Save action")
Check(EH.frame.state_SetFrameStrata[1] == "DIALOG" and EH.textDialog.state_SetFrameStrata[1] == "FULLSCREEN_DIALOG",
    "Copy dialog uses a display layer above the main window")
EH.textDialog:SetFrameStrata("DIALOG")
info.itemID = 245285; EH:RenderDetails(); EH.wowheadButton.scripts.OnClick()
Check(EH.textDialog.edit:GetText() == "https://www.wowhead.com/item=245285", "Copy action follows the currently viewed item")
Check(EH.textDialog.state_SetFrameStrata[1] == "FULLSCREEN_DIALOG", "Reopening the shared dialog restores its upper display layer")
EH.textDialog.cancel.scripts.OnClick()
Check(not EH.textDialog:IsShown() and not EH.textDialog.edit.focus, "Closing the copy dialog releases keyboard focus")
for _, id in ipairs({ 0, -1, 1.5, math.huge, -math.huge, 0/0, "245284", "SECRET", false }) do
    Check(EH:WowheadURL({ info = { itemID = id } }) == nil, "Invalid or restricted IDs cannot create item links")
end
info.itemID = nil; EH:RenderDetails()
Check(not EH.wowheadButton.enabled and EH:WowheadURL(EH.selected) == nil, "Missing item IDs leave copying disabled")
EH.wowheadButton.scripts.OnClick()
Check(not EH.textDialog:IsShown(), "An absent ID cannot reopen a stale item's link")
