-- LootBarsF4 Addon
-- Enables auto-loot, all action bars, and places /camp macro on F4 binding.
-- Anniversary/Classic-compatible with slot scanning and corrected slot ID mapping.

-- Ensure CVars for auto-loot and nameplates
if C_CVar and C_CVar.SetCVar then
    pcall(C_CVar.SetCVar, "autoLootDefault", 1)
    pcall(C_CVar.SetCVar, "nameplateShowEnemies", 1)
end

-- Enable all action bars safely
local function EnableAllActionBars()
    if SetActionBarToggles then
        pcall(SetActionBarToggles, 1, 1, 1, 1)
    end
    if MultiActionBar_Update then
        pcall(MultiActionBar_Update)
    end
    local frames = {"MainMenuBar", "MultiBarBottomLeft", "MultiBarBottomRight", "MultiBarLeft", "MultiBarRight"}
    for _, name in ipairs(frames) do
        local f = _G[name]
        if f and type(f.Show) == "function" then
            pcall(function() f:Show() end)
        end
    end
    if InterfaceOptions_UpdateMultiActionBars then
        pcall(InterfaceOptions_UpdateMultiActionBars)
    end
end

function InterfaceOptions_UpdateMultiActionBars()
    if SetActionBarToggles then
        pcall(SetActionBarToggles, 1, 1, 1, 1)
    end
    if MultiActionBar_Update then
        pcall(MultiActionBar_Update)
    end
end

-- Slash command
SLASH_LOOTBARSF41 = "/lootbarsf4"
SlashCmdList["LOOTBARSF4"] = function(msg)
    msg = (msg or ""):lower()
    if msg:match("enable") or msg == "" then
        EnableAllActionBars()
        print("|cff00ff00[LootBarsF4]|r All action bars enabled.")
    elseif msg:match("status") then
        print("|cff00ff00[LootBarsF4]|r You can enable all action bars with |cffffff00/lootbarsf4 enable|r.")
    else
        print("|cff00ff00[LootBarsF4]|r Commands: |cffffff00/lootbarsf4 enable|r, |cffffff00/lootbarsf4 status|r")
    end
end

-- --- /camp macro handling for F4 binding ---

local function FindCampMacro()
    local numGlobal, numPerChar = GetNumMacros()
    for i = 1, numGlobal + numPerChar do
        local name, _, body = GetMacroInfo(i)
        if body and body:lower():find("/camp") then
            return i
        end
    end
    return nil
end

local function FindF4Slot()
    local prefixes = {
        "ACTIONBUTTON",           -- main bar
        "MULTIACTIONBAR1BUTTON",  -- bar 2
        "MULTIACTIONBAR2BUTTON",  -- bar 3
        "MULTIACTIONBAR3BUTTON",  -- bar 4
        "MULTIACTIONBAR4BUTTON",  -- bar 5
    }
    for _, prefix in ipairs(prefixes) do
        for i = 1, 12 do
            local action = prefix .. i
            local keys = { GetBindingKey(action) }
            for _, key in ipairs(keys) do
                if key and key:upper() == "F4" then
                    return action, i
                end
            end
        end
    end
    return nil, nil
end

local function ActionToSlot(action, index)
    -- Corrected mapping: MULTIACTIONBAR1 and MULTIACTIONBAR2 are swapped for Anniversary
    if action:find("ACTIONBUTTON") then
        return tonumber(index) -- 1-12
    elseif action:find("MULTIACTIONBAR2BUTTON") then
        return 48 + tonumber(index) -- MULTIACTIONBAR2 -> 49-60
    elseif action:find("MULTIACTIONBAR1BUTTON") then
        return 60 + tonumber(index) -- MULTIACTIONBAR1 -> 61-72
    elseif action:find("MULTIACTIONBAR3BUTTON") then
        return 72 + tonumber(index) -- 73-84
    elseif action:find("MULTIACTIONBAR4BUTTON") then
        return 84 + tonumber(index) -- 85-96
    end
    return nil
end

local function SetupCampOnF4()
    local action, idx = FindF4Slot()
    if not action then
        print("|cffff0000[LootBarsF4]|r Could not detect what F4 is bound to.")
        return
    end

    local slot = ActionToSlot(action, idx)
    if not slot then
        print("|cffff0000[LootBarsF4]|r F4 detected on " .. action .. " but no slot mapping found.")
        return
    end

    -- Check if slot already has a /camp macro
    local t, id, subType = GetActionInfo(slot)
    if t == "macro" and id then
        local _, _, body = GetMacroInfo(id)
        if body and body:lower():find("/camp") then
            print("|cff00ff00[LootBarsF4]|r /camp macro already present on " .. action .. " (slot " .. slot .. ").")
            return
        end
    end

    -- Ensure /camp macro exists
    local macroIndex = FindCampMacro()
    if not macroIndex then
        macroIndex = CreateMacro("LootBarsCamp", "INV_MISC_QUESTIONMARK", "/camp", true)
    end
    if macroIndex then
        PickupMacro(macroIndex)
        PlaceAction(slot)
        ClearCursor()
        print("|cff00ff00[LootBarsF4]|r Placed /camp macro on " .. action .. " (slot " .. slot .. ") bound to F4.")
    end
end

-- Frame for initialization with delayed detection
local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ADDON_LOADED")
frame:SetScript("OnEvent", function(self, event, addonName)
    if event == "PLAYER_LOGIN" or (event == "ADDON_LOADED" and (addonName == "LootBarsF4" or addonName == nil)) then
        EnableAllActionBars()
        if C_Timer and C_Timer.After then
            C_Timer.After(1, SetupCampOnF4)
        else
            SetupCampOnF4()
        end
        self:UnregisterEvent("PLAYER_LOGIN")
        self:UnregisterEvent("ADDON_LOADED")
    end
end)