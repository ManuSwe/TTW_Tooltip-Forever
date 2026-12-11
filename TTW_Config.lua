--[[
    Tooltip Wrangler Forever - Modern configuration interface
    Maintainer: ManuSwe

    The GUI is a front-end for the existing TTW settings and slash-command
    system. It intentionally keeps the original command handler as the single
    source of truth for pattern/profile operations.
]]

local ADDON_NAME = "Tooltip Wrangler"
local STYLE_LIST = {
    { label = "Mouse", key = "MOUSE", id = 0 },
    { label = "Crosshairs", key = "CROSSHAIRS", id = 4 },
    { label = "Smart", key = "SMART", id = 5 },
    { label = "Self", key = "SELF", id = 2 },
    { label = "Original", key = "ORIGINAL", id = 6 },
    { label = "Hide", key = "HIDE", id = 3 },
    { label = "Frame", key = "FRAME", id = 1 },
}
local ANCHORS = {
    { "Top Left", 1, "topleft" }, { "Top", 5, "top" }, { "Top Right", 2, "topright" },
    { "Left", 7, "left" }, { "Center", 9, "center" }, { "Right", 8, "right" },
    { "Bottom Left", 3, "bottomleft" }, { "Bottom", 6, "bottom" }, { "Bottom Right", 4, "bottomright" },
}
local STYLE_BY_ID = { [0]="MOUSE", [1]="FRAME", [2]="SELF", [3]="HIDE", [4]="CROSSHAIRS", [5]="SMART", [6]="ORIGINAL" }
local STYLE_ID = { MOUSE=0, FRAME=1, SELF=2, HIDE=3, CROSSHAIRS=4, SMART=5, ORIGINAL=6 }

TTW_SelectedStyle = TTW_SelectedStyle or "CROSSHAIRS"
TTW_SelectedAnchor = TTW_SelectedAnchor or 9
TTW_SelectedAnchorText = TTW_SelectedAnchorText or "Center"
TTW_HoverAnchorText = nil
anchorHoverText = nil

local UI = {}
local selectedPattern = "DEFAULTFILTER"
local patternNames = {}
local selectedProfile = nil
local generalAnchorButtons = {}
local patternAnchorButtons = {}
local generalAnchorLabel, patternAnchorLabel
local generalStyleButton, patternStyleButton
local patternEnabled, patternNameBox, patternXBox, patternYBox, patternFrameBox
local profileNameBox, profileCurrentText, profileSelectedText
local statusText
local lastCommandText
local UpdateAnchorButtons

local function CopyTable(source)
    if type(source) ~= "table" then return source end
    local result = {}
    for key, value in pairs(source) do
        result[key] = type(value) == "table" and CopyTable(value) or value
    end
    return result
end

local function Trim(value)
    return (string.gsub(tostring(value or ""), "^%s*(.-)%s*$", "%1"))
end

local function SetStatus(message, good)
    if statusText then
        statusText:SetText(message or "Ready")
        if good == false then statusText:SetTextColor(1, 0.42, 0.36)
        else statusText:SetTextColor(0.45, 0.88, 0.68) end
    end
end

local function StyleIdFromSettings(settings)
    if not settings then return 4 end
    return tonumber(settings.AnchorType) or 4
end

local function GetStyleLabel(id)
    for _, item in ipairs(STYLE_LIST) do
        if item.id == id then return item.label end
    end
    return "Crosshairs"
end

local function GetSettings(pattern)
    if not TTWState or not TTWState.frames then return nil end
    local entry = TTWState.frames[pattern]
    return entry and entry[2] or nil
end

local function SaveState()
    if TTW_SaveFromGUI then TTW_SaveFromGUI() end
end

local function ApplyGlobalSettings()
    if not TTWState or not TTWState.frames or not TTWState.frames.DEFAULTFILTER then return end
    local settings = TTWState.frames.DEFAULTFILTER[2]
    settings.Anchor = TTW_SelectedAnchor or 9
    settings.AnchorType = STYLE_ID[TTW_SelectedStyle] or 4
    settings.XOffset = tonumber(UI.generalX and UI.generalX:GetText() or "") or nil
    settings.YOffset = tonumber(UI.generalY and UI.generalY:GetText() or "") or nil
    if settings.XOffset == 0 then settings.XOffset = nil end
    if settings.YOffset == 0 then settings.YOffset = nil end

    -- Only invoke the addon's enable/disable command when the checkbox state
    -- actually changed. Saving ordinary settings must stay silent in chat.
    if TTW_ConfigFrame and TTW_ConfigFrame.EnableCheck then
        local requestedEnabled = not not TTW_ConfigFrame.EnableCheck:GetChecked()
        local wasEnabled = not not TTWState.Enabled
        if requestedEnabled ~= wasEnabled then
            if TTW_EnableFromGUI then
                TTW_EnableFromGUI(requestedEnabled)
            else
                TTWState.Enabled = requestedEnabled
            end
        end
    end
    SaveState()
end

function TTW_LoadCurrentSettings()
    if not TTWState or not TTWState.frames or not TTWState.frames.DEFAULTFILTER then return end
    local settings = TTWState.frames.DEFAULTFILTER[2]
    TTW_EnableChecked = not not TTWState.Enabled
    TTW_SelectedAnchor = settings.Anchor or 9
    TTW_SelectedAnchorText = ANCHORS[1][1]
    for _, item in ipairs(ANCHORS) do
        if item[2] == TTW_SelectedAnchor then TTW_SelectedAnchorText = item[1] break end
    end
    TTW_SelectedStyle = STYLE_BY_ID[StyleIdFromSettings(settings)] or "CROSSHAIRS"
end

function TTW_UpdateStyleRadioButtons()
    if generalStyleButton then
        generalStyleButton:SetText("Tooltip style:  " .. GetStyleLabel(STYLE_ID[TTW_SelectedStyle] or 4) .. "   v")
    end
end

function TTW_UpdateAnchorRadioButtons()
    UpdateAnchorButtons(generalAnchorButtons, TTW_SelectedAnchor or 9, generalAnchorLabel)
end

local function MakeBackdrop(frame, bg, border)
    frame:SetBackdrop({
        bgFile = "Interface\\Buttons\\WHITE8X8",
        edgeFile = "Interface\\Buttons\\WHITE8X8",
        tile = false, edgeSize = 1,
        insets = { left = 1, right = 1, top = 1, bottom = 1 }
    })
    frame:SetBackdropColor(bg[1], bg[2], bg[3], bg[4] or 1)
    frame:SetBackdropBorderColor(border[1], border[2], border[3], border[4] or 1)
end

local function MakeLabel(parent, text, x, y, size, color)
    local fs = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    fs:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    fs:SetText(text)
    fs:SetFont(STANDARD_TEXT_FONT, size or 12, "")
    if color then fs:SetTextColor(color[1], color[2], color[3]) end
    return fs
end

local function MakeButton(parent, text, x, y, w, h, onClick, accent)
    local button = CreateFrame("Button", nil, parent, "BackdropTemplate")
    button:SetSize(w or 120, h or 28)
    button:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    MakeBackdrop(button, accent and {0.12,0.30,0.27,1} or {0.12,0.15,0.20,1}, accent and {0.24,0.66,0.52,1} or {0.25,0.31,0.39,1})
    local label = button:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    label:SetPoint("CENTER")
    label:SetText(text)
    button.label = label
    -- Give custom buttons the same text API as WoW Button widgets.
    -- The label is a FontString child, so update it rather than calling a
    -- nonexistent Button:SetText method.
    button.SetText = function(self, value) self.label:SetText(value or "") end
    button.isSelected = false
    button:SetScript("OnEnter", function(self)
        if not self.isSelected then self:SetBackdropColor(0.19,0.25,0.32,1) end
    end)
    button:SetScript("OnLeave", function(self)
        if self.isSelected then
            self:SetBackdropColor(0.12,0.34,0.29,1)
        else
            self:SetBackdropColor(accent and 0.12 or 0.12, accent and 0.30 or 0.15, accent and 0.27 or 0.20, 1)
        end
    end)
    if onClick then button:SetScript("OnClick", onClick) end
    return button
end

local function MakeEditBox(parent, label, x, y, width, initial)
    MakeLabel(parent, label, x, y, 11, {0.70,0.77,0.85})
    local box = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    box:SetSize(width or 110, 24)
    box:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y - 18)
    box:SetAutoFocus(false)
    box:SetText(initial or "")
    box:SetMaxLetters(80)
    return box
end

local function MakeCheck(parent, label, x, y, checked, callback)
    local check = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    check:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    check:SetChecked(not not checked)
    local text = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    text:SetPoint("LEFT", check, "RIGHT", 4, 0)
    text:SetText(label)
    check.text = text
    if callback then check:SetScript("OnClick", callback) end
    return check
end

local function SetPage(name)
    for key, panel in pairs(UI.pages or {}) do panel:SetShown(key == name) end
    for key, button in pairs(UI.tabs or {}) do
        button.isSelected = (key == name)
        if button.isSelected then
            button:SetBackdropColor(0.12,0.34,0.29,1)
        else
            button:SetBackdropColor(0.12,0.15,0.20,1)
        end
    end
    UI.activePage = name
end

local function MakePage(name)
    local panel = CreateFrame("Frame", nil, TTW_ConfigFrame)
    panel:SetPoint("TOPLEFT", TTW_ConfigFrame, "TOPLEFT", 170, -82)
    panel:SetPoint("BOTTOMRIGHT", TTW_ConfigFrame, "BOTTOMRIGHT", -22, 58)
    panel:Hide()
    UI.pages[name] = panel
    return panel
end

local function BuildAnchorGrid(parent, x, y, onSelect, buttonStore, labelRef)
    local grid = CreateFrame("Frame", nil, parent, "BackdropTemplate")
    grid:SetSize(228, 132)
    grid:SetPoint("TOPLEFT", parent, "TOPLEFT", x, y)
    MakeBackdrop(grid, {0.075,0.09,0.12,1}, {0.22,0.29,0.36,1})
    local positions = {
        {1, 12, -12}, {5, 88, -12}, {2, 164, -12},
        {7, 12, -49}, {9, 88, -49}, {8, 164, -49},
        {3, 12, -86}, {6, 88, -86}, {4, 164, -86},
    }
    for _, pos in ipairs(positions) do
        local anchorID, bx, by = pos[1], pos[2], pos[3]
        local button = MakeButton(grid, "○", bx, by, 52, 30, function()
            onSelect(anchorID)
        end, false)
        buttonStore[#buttonStore + 1] = { id = anchorID, button = button }
    end
    local label = MakeLabel(parent, "Selected: Center", x, y - 144, 11, {0.58,0.84,0.76})
    if labelRef then labelRef(label) end
    return grid
end

UpdateAnchorButtons = function(buttons, selected, label)
    for _, entry in ipairs(buttons) do
        local active = entry.id == selected
        entry.button.label:SetText(active and "*" or "o")
        if active then entry.button:SetBackdropColor(0.12,0.34,0.29,1)
        else entry.button:SetBackdropColor(0.12,0.15,0.20,1) end
    end
    for _, item in ipairs(ANCHORS) do
        if item[2] == selected and label then label:SetText("Selected: " .. item[1]) end
    end
end

local function CycleStyle(current, includeFrame)
    local choices = includeFrame and STYLE_LIST or { STYLE_LIST[1], STYLE_LIST[2], STYLE_LIST[3], STYLE_LIST[4], STYLE_LIST[5], STYLE_LIST[6] }
    local index = 1
    for i, item in ipairs(choices) do if item.key == current then index = i break end end
    index = index + 1
    if index > #choices then index = 1 end
    return choices[index].key
end

local function RefreshGeneral()
    if not TTWState then return end
    TTW_LoadCurrentSettings()
    if UI.enableCheck then UI.enableCheck:SetChecked(TTWState.Enabled) end
    if UI.generalX then UI.generalX:SetText(tostring(TTWState.frames.DEFAULTFILTER[2].XOffset or 0)) end
    if UI.generalY then UI.generalY:SetText(tostring(TTWState.frames.DEFAULTFILTER[2].YOffset or 0)) end
    TTW_UpdateStyleRadioButtons()
    TTW_UpdateAnchorRadioButtons()
    if UI.lockButton then UI.lockButton:SetText(TTWState.Lock and "Unlock Crosshairs" or "Lock Crosshairs") end
end

local function SaveGeneral()
    ApplyGlobalSettings()
    RefreshGeneral()
    SetStatus("Default tooltip settings saved.")
end

local function RefreshPatternNames()
    patternNames = {}
    if TTWState and TTWState.frames then
        for name in pairs(TTWState.frames) do table.insert(patternNames, name) end
    end
    table.sort(patternNames, function(a,b)
        if a == "DEFAULTFILTER" then return true end
        if b == "DEFAULTFILTER" then return false end
        if a == "UIParent" then return true end
        if b == "UIParent" then return false end
        return string.lower(a) < string.lower(b)
    end)
    local found = false
    for _, name in ipairs(patternNames) do if name == selectedPattern then found = true break end end
    if not found then selectedPattern = patternNames[1] or "DEFAULTFILTER" end
    if UI.patternCount then UI.patternCount:SetText(#patternNames .. " saved patterns") end
    if UI.patternSelected then UI.patternSelected:SetText("Selected: " .. selectedPattern) end
end

local function LoadPatternEditor()
    RefreshPatternNames()
    local settings = GetSettings(selectedPattern)
    if not settings then return end
    UI.patternEnabled:SetChecked(settings.Enabled ~= false and settings.Enabled ~= nil)
    UI.patternStyle = STYLE_BY_ID[settings.AnchorType or 4] or "CROSSHAIRS"
    UI.patternAnchor = settings.Anchor or 4
    UI.patternX:SetText(tostring(settings.XOffset or 0))
    UI.patternY:SetText(tostring(settings.YOffset or 0))
    UI.patternFrame:SetText(settings.Target or "")
    UI.patternStyleButton:SetText("Tooltip style: " .. GetStyleLabel(STYLE_ID[UI.patternStyle] or 4) .. "   v")
    UpdateAnchorButtons(patternAnchorButtons, UI.patternAnchor, patternAnchorLabel)
    if UI.patternRemove then UI.patternRemove:SetEnabled(selectedPattern ~= "DEFAULTFILTER" and selectedPattern ~= "UIParent") end
end

local function ApplyPatternEditor()
    local settings = GetSettings(selectedPattern)
    if not settings then SetStatus("Select a valid pattern first.", false) return end
    settings.Enabled = UI.patternEnabled:GetChecked() and true or nil
    settings.AnchorType = STYLE_ID[UI.patternStyle] or 4
    settings.Anchor = UI.patternAnchor or 4
    settings.XOffset = tonumber(UI.patternX:GetText())
    settings.YOffset = tonumber(UI.patternY:GetText())
    if settings.XOffset == 0 then settings.XOffset = nil end
    if settings.YOffset == 0 then settings.YOffset = nil end
    if settings.AnchorType == 1 then
        local target = Trim(UI.patternFrame:GetText())
        if target == "" or not _G[target] then
            SetStatus("Frame style needs the name of an existing frame.", false)
            return
        end
        settings.Target = target
    else
        settings.Target = nil
    end
    SaveState()
    LoadPatternEditor()
    SetStatus("Pattern '" .. selectedPattern .. "' saved.")
end

local function RunCommand(command)
    command = Trim(command)
    if command == "" then return end
    if SlashCmdList and SlashCmdList.TTW then
        local originalPrint = print
        local hadError = false

        -- Validate the first token against the addon's real command names,
        -- configured patterns, and existing global frames. This catches an
        -- unknown name even on clients where print() cannot be intercepted.
        local first = string.match(command, "^(%S+)") or ""
        local firstLower = string.lower(first)
        local known = {
            help=true, enable=true, disable=true, lock=true, unlock=true,
            showname=true, list=true, profile=true, mouse=true,
            crosshairs=true, smart=true, self=true, original=true,
            hide=true, frame=true, add=true, remove=true, delete=true,
            reset=true, anchor=true, offset=true,
        }
        if firstLower == "default" then firstLower = "DEFAULTFILTER" end
        local isPattern = TTWState and TTWState.frames and TTWState.frames[firstLower]
        if not isPattern and TTWState and TTWState.frames then
            for patternName in pairs(TTWState.frames) do
                if string.lower(tostring(patternName)) == firstLower then
                    isPattern = true
                    break
                end
            end
        end
        local isFrame = _G[first] ~= nil
        local second = string.match(command, "^%S+%s+(%S+)")
        local isPatternAdd = second and string.lower(second) == "add"
        if not known[firstLower] and not isPattern and not isFrame and not isPatternAdd then
            hadError = true
        end
        -- Observe the addon's own feedback while preserving every chat message.
        print = function(...)
            local parts = {}
            for i = 1, select("#", ...) do
                parts[#parts + 1] = tostring(select(i, ...))
            end
            local message = table.concat(parts, " ")
            local lower = string.lower(message)
            if string.find(lower, "invalid command", 1, true)
                or string.find(lower, "not found", 1, true)
                or string.find(lower, "nothing changed", 1, true)
                or string.find(lower, "protected command", 1, true)
                or string.find(lower, "may not be deleted", 1, true)
                or string.find(lower, "valid anchors", 1, true) then
                hadError = true
            end
            originalPrint(...)
        end
        local ok, err = pcall(SlashCmdList.TTW, command)
        print = originalPrint
        if not ok then
            hadError = true
            originalPrint("Tooltip Wrangler command error: " .. tostring(err))
        end
        local color = hadError and "|cffff5555" or "|cff55e69a"
        if lastCommandText then
            lastCommandText:SetText("Last command: " .. color .. "/ttw " .. command .. "|r (" .. date("%H:%M:%S") .. ")")
        end
        if hadError then
            SetStatus("Unknown command or invalid arguments.", false)
        else
            SetStatus("Executed: /ttw " .. command)
        end
    else
        if lastCommandText then lastCommandText:SetText("Last command: |cffff5555/ttw " .. command .. "|r (" .. date("%H:%M:%S") .. ")") end
        SetStatus("Tooltip Wrangler command handler is not ready yet.", false)
    end
end

local function RefreshProfiles()
    local names = {}
    if TTWState_All then
        for name, value in pairs(TTWState_All) do
            if type(name) == "string" then table.insert(names, name) end
        end
    end
    table.sort(names, function(a,b) return string.lower(a) < string.lower(b) end)
    UI.profileNames = names
    if not selectedProfile or not TTWState_All or TTWState_All[selectedProfile] == nil then
        selectedProfile = names[1]
    end
    if UI.profileSelected then UI.profileSelected:SetText("Selected profile: " .. (selectedProfile or "None")) end
    if UI.profileCurrent then UI.profileCurrent:SetText("Current character profile: character-specific settings") end
    if UI.profilePrev and UI.profileNext then
        UI.profilePrev:SetEnabled(#names > 0)
        UI.profileNext:SetEnabled(#names > 0)
    end
end

local function CycleProfile(direction)
    RefreshProfiles()
    local names = UI.profileNames or {}
    if #names == 0 then return end
    local index = 1
    for i, name in ipairs(names) do if name == selectedProfile then index = i break end end
    index = index + direction
    if index < 1 then index = #names elseif index > #names then index = 1 end
    selectedProfile = names[index]
    RefreshProfiles()
end

local function BuildGeneralPage(panel)
    MakeLabel(panel, "GLOBAL TOOLTIP BEHAVIOUR", 8, -8, 15, {0.35,0.83,0.70})
    local globalHint = MakeLabel(panel, "Default behaviour when no pattern matches.", 8, -31, 11, {0.68,0.73,0.80})
    globalHint:SetWidth(245)
    globalHint:SetWordWrap(true)
    UI.enableCheck = MakeCheck(panel, "Enable Tooltip Wrangler", 8, -58, TTWState and TTWState.Enabled, function(self)
        if TTW_EnableFromGUI then TTW_EnableFromGUI(self:GetChecked()) end
        SetStatus(self:GetChecked() and "Tooltip Wrangler enabled." or "Tooltip Wrangler disabled.")
    end)

    generalStyleButton = MakeButton(panel, "Tooltip style: Crosshairs   v", 8, -105, 220, 32, function()
        TTW_SelectedStyle = CycleStyle(TTW_SelectedStyle, false)
        ApplyGlobalSettings()
        TTW_UpdateStyleRadioButtons()
        SetStatus("Tooltip style changed to " .. GetStyleLabel(STYLE_ID[TTW_SelectedStyle] or 4) .. ".")
    end, true)
    local styleHint = MakeLabel(panel, "Click to cycle tooltip styles", 8, -147, 11, {0.62,0.68,0.76})
    styleHint:SetWidth(245)
    styleHint:SetWordWrap(true)

    MakeLabel(panel, "ANCHOR POSITION", 270, -8, 13, {0.35,0.83,0.70})
    BuildAnchorGrid(panel, 270, -34, function(id)
        TTW_SelectedAnchor = id
        for _, item in ipairs(ANCHORS) do if item[2] == id then TTW_SelectedAnchorText = item[1] end end
        UpdateAnchorButtons(generalAnchorButtons, TTW_SelectedAnchor, generalAnchorLabel)
        TTW_UpdateAnchorRadioButtons()
    end, generalAnchorButtons, function(label) generalAnchorLabel = label end)

    MakeLabel(panel, "MOUSE OFFSETS", 8, -190, 13, {0.35,0.83,0.70})
    UI.generalX = MakeEditBox(panel, "X offset", 8, -215, 90, "0")
    UI.generalY = MakeEditBox(panel, "Y offset", 120, -215, 90, "0")
    MakeButton(panel, "Save default settings", 8, -286, 190, 32, SaveGeneral, true)

    MakeLabel(panel, "QUICK ACTIONS", 8, -344, 13, {0.35,0.83,0.70})
    UI.lockButton = MakeButton(panel, "Lock Crosshairs", 8, -370, 150, 30, function()
        RunCommand(TTWState.Lock and "unlock" or "lock")
        RefreshGeneral()
    end)
    MakeButton(panel, "Toggle frame names", 170, -370, 155, 30, function() RunCommand("showname") end)
    MakeButton(panel, "List patterns", 8, -410, 150, 30, function() RunCommand("list") end)
    MakeButton(panel, "Show help in chat", 170, -410, 155, 30, function() RunCommand("help") end)
end

local function BuildPatternsPage(panel)
    MakeLabel(panel, "PATTERN MANAGER", 8, -8, 15, {0.35,0.83,0.70})
    MakeLabel(panel, "Create rules for specific tooltip owners, then customize each rule.", 8, -31, 11, {0.68,0.73,0.80})
    UI.patternCount = MakeLabel(panel, "0 saved patterns", 8, -58, 11, {0.60,0.80,0.72})
    UI.patternSelected = MakeLabel(panel, "Selected: DEFAULTFILTER", 8, -82, 12, {1,0.82,0.40})
    MakeButton(panel, "<", 8, -110, 34, 28, function()
        RefreshPatternNames()
        local index = 1
        for i, name in ipairs(patternNames) do if name == selectedPattern then index = i break end end
        index = index - 1; if index < 1 then index = #patternNames end
        selectedPattern = patternNames[index] or "DEFAULTFILTER"
        LoadPatternEditor()
    end)
    MakeButton(panel, ">", 50, -110, 34, 28, function()
        RefreshPatternNames()
        local index = 1
        for i, name in ipairs(patternNames) do if name == selectedPattern then index = i break end end
        index = index + 1; if index > #patternNames then index = 1 end
        selectedPattern = patternNames[index] or "DEFAULTFILTER"
        LoadPatternEditor()
    end)
    patternNameBox = MakeEditBox(panel, "New pattern name", 110, -103, 170, "")
    MakeButton(panel, "Add pattern", 300, -110, 105, 28, function()
        local name = Trim(patternNameBox:GetText())
        if name == "" or string.find(name, "%s") then
            SetStatus("Enter one pattern token (no spaces).", false); return
        end
        RunCommand(name .. " add")
        selectedPattern = name
        patternNameBox:SetText("")
        LoadPatternEditor()
    end, true)

    MakeLabel(panel, "RULE SETTINGS", 8, -158, 13, {0.35,0.83,0.70})
    patternEnabled = MakeCheck(panel, "Pattern enabled", 8, -183, true)
    UI.patternEnabled = patternEnabled
    patternStyleButton = MakeButton(panel, "Tooltip style: Crosshairs   v", 8, -224, 220, 30, function()
        UI.patternStyle = CycleStyle(UI.patternStyle or "CROSSHAIRS", true)
        patternStyleButton:SetText("Tooltip style: " .. GetStyleLabel(STYLE_ID[UI.patternStyle] or 4) .. "   v")
    end, true)
    UI.patternStyleButton = patternStyleButton
    UI.patternFrame = MakeEditBox(panel, "Target frame (Frame style only)", 250, -217, 180, "")

    MakeLabel(panel, "ANCHOR POSITION", 8, -274, 12, {0.35,0.83,0.70})
    BuildAnchorGrid(panel, 8, -296, function(id)
        UI.patternAnchor = id
        UpdateAnchorButtons(patternAnchorButtons, UI.patternAnchor, patternAnchorLabel)
    end, patternAnchorButtons, function(label) patternAnchorLabel = label end)
    UI.patternX = MakeEditBox(panel, "X offset", 270, -300, 85, "0")
    UI.patternY = MakeEditBox(panel, "Y offset", 375, -300, 85, "0")
    MakeButton(panel, "Apply changes", 270, -370, 145, 30, ApplyPatternEditor, true)
    MakeButton(panel, "Reset pattern", 270, -410, 145, 30, function()
        RunCommand(selectedPattern .. " reset")
        LoadPatternEditor()
    end)
    UI.patternRemove = MakeButton(panel, "Remove pattern", 270, -450, 145, 30, function()
        if selectedPattern == "DEFAULTFILTER" or selectedPattern == "UIParent" then return end
        RunCommand(selectedPattern .. " remove")
        selectedPattern = "DEFAULTFILTER"
        LoadPatternEditor()
    end)
    MakeLabel(panel, "Examples: ActionButton*  ·  Character*Slot", 8, -500, 10, {0.60,0.66,0.74})
end

local function BuildProfilesPage(panel)
    MakeLabel(panel, "PROFILES", 8, -8, 15, {0.35,0.83,0.70})
    MakeLabel(panel, "Save, load, inspect and remove complete sets of Tooltip Wrangler settings.", 8, -31, 11, {0.68,0.73,0.80})
    UI.profileCurrent = MakeLabel(panel, "Current character profile: Loading...", 8, -70, 12, {0.60,0.80,0.72})
    UI.profileSelected = MakeLabel(panel, "Selected profile: None", 8, -101, 12, {1,0.82,0.40})
    UI.profilePrev = MakeButton(panel, "<", 8, -128, 34, 30, function() CycleProfile(-1) end)
    UI.profileNext = MakeButton(panel, ">", 50, -128, 34, 30, function() CycleProfile(1) end)
    profileNameBox = MakeEditBox(panel, "Profile name (one word)", 110, -120, 190, "")
    MakeButton(panel, "Save as new profile", 8, -190, 170, 32, function()
        local name = Trim(profileNameBox:GetText())
        if name == "" or string.find(name, "%s") then SetStatus("Enter a profile name without spaces.", false); return end
        RunCommand("profile save " .. name)
        selectedProfile = name
        RefreshProfiles()
    end, true)
    MakeButton(panel, "Load selected", 190, -190, 140, 32, function()
        if not selectedProfile then SetStatus("No profile selected.", false); return end
        RunCommand("profile load " .. selectedProfile)
        RefreshGeneral(); LoadPatternEditor(); RefreshProfiles()
    end)
    MakeButton(panel, "Show settings", 8, -235, 150, 32, function()
        if selectedProfile then RunCommand("profile show " .. selectedProfile) end
    end)
    MakeButton(panel, "Delete selected", 170, -235, 160, 32, function()
        if not selectedProfile then return end
        if selectedProfile == "default" then SetStatus("The default profile cannot be deleted.", false); return end
        RunCommand("profile remove " .. selectedProfile)
        selectedProfile = nil
        RefreshProfiles()
    end)
    MakeButton(panel, "List profiles in chat", 8, -280, 170, 30, function() RunCommand("profile list") end)
    MakeButton(panel, "Profile help", 190, -280, 140, 30, function() RunCommand("profile help") end)
    MakeLabel(panel, "The active profile is saved automatically with your character settings.", 8, -340, 11, {0.62,0.68,0.76})
end

local function BuildCommandsPage(panel)
    MakeLabel(panel, "COMMAND CENTER", 8, -8, 15, {0.35,0.83,0.70})
    MakeLabel(panel, "Run any existing /ttw command here. Enter the command without the slash.", 8, -31, 11, {0.68,0.73,0.80})
    UI.commandBox = MakeEditBox(panel, "Command", 8, -70, 350, "help")
    MakeButton(panel, "Run command", 375, -78, 115, 28, function() RunCommand(UI.commandBox:GetText()) end, true)
    UI.commandBox:SetScript("OnEnterPressed", function(self) RunCommand(self:GetText()); self:ClearFocus() end)
    lastCommandText = MakeLabel(panel, "Last command: |cff55e69aNone|r", 8, -122, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "GLOBAL", 8, -151, 12, {0.35,0.83,0.70})
    MakeLabel(panel, "/ttw enable     /ttw disable     /ttw lock     /ttw unlock", 8, -174, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "/ttw showname   /ttw list       /ttw help", 8, -195, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "PROFILES", 8, -233, 12, {0.35,0.83,0.70})
    MakeLabel(panel, "/ttw profile list | help | save <name> | load <name>", 8, -256, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "/ttw profile show <name> | remove <name> | delete <name>", 8, -277, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "STYLES", 8, -315, 12, {0.35,0.83,0.70})
    MakeLabel(panel, "/ttw <pattern> mouse | crosshairs | smart | self | original | hide", 8, -338, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "/ttw <pattern> frame <global-frame-name>", 8, -359, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "PATTERN SETTINGS", 8, -397, 12, {0.35,0.83,0.70})
    MakeLabel(panel, "/ttw <pattern> add | remove | delete | enable | disable | reset", 8, -420, 11, {0.85,0.88,0.92})
    MakeLabel(panel, "/ttw <pattern> anchor <topleft|top|topright|left|center|right|bottomleft|bottom|bottomright>", 8, -441, 10, {0.85,0.88,0.92})
    MakeLabel(panel, "/ttw <pattern> offset <x> <y>     ·     Aliases: /ttw, /tooltipwrangler, /ttwconfig", 8, -463, 10, {0.85,0.88,0.92})
    MakeButton(panel, "Open configuration help", 8, -501, 190, 30, function() RunCommand("help") end)
end

function TTW_CreateConfigUI()
    if TTW_ConfigFrame and TTW_ConfigFrame.Title then return end
    if not TTW_ConfigFrame then
        TTW_ConfigFrame = CreateFrame("Frame", "TTW_ConfigFrame", UIParent, "BackdropTemplate")
        TTW_ConfigFrame:SetSize(720, 680)
        TTW_ConfigFrame:SetPoint("CENTER")
        TTW_ConfigFrame:SetFrameStrata("DIALOG")
        TTW_ConfigFrame:SetClampedToScreen(true)
        TTW_ConfigFrame:SetMovable(true)
        TTW_ConfigFrame:EnableMouse(true)
        MakeBackdrop(TTW_ConfigFrame, {0.055,0.068,0.09,0.98}, {0.27,0.38,0.46,1})
        TTW_ConfigFrame:Hide()
        TTW_ConfigFrame:SetScript("OnMouseDown", function(self, button)
            if button == "LeftButton" then self:StartMoving() end
        end)
        TTW_ConfigFrame:SetScript("OnMouseUp", function(self)
            self:StopMovingOrSizing()
            if TTWState then
                local point, _, relativePoint, x, y = self:GetPoint()
                TTWState.ConfigWindow = { point = point, relativePoint = relativePoint, x = x, y = y }
                SaveState()
            end
        end)
    end

    local header = CreateFrame("Frame", nil, TTW_ConfigFrame, "BackdropTemplate")
    header:SetPoint("TOPLEFT", 1, -1); header:SetPoint("TOPRIGHT", -1, -1); header:SetHeight(66)
    header:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8"}); header:SetBackdropColor(0.09,0.13,0.18,1)
    header:EnableMouse(true)
    header:SetScript("OnMouseDown", function() TTW_ConfigFrame:StartMoving() end)
    header:SetScript("OnMouseUp", function()
        TTW_ConfigFrame:StopMovingOrSizing()
        if TTWState then
            local point, _, relativePoint, x, y = TTW_ConfigFrame:GetPoint()
            TTWState.ConfigWindow = { point = point, relativePoint = relativePoint, x = x, y = y }
            SaveState()
        end
    end)
    local title = header:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 22, -15); title:SetText("TOOLTIP WRANGLER")
    title:SetTextColor(0.48,0.90,0.76); title:SetFont(STANDARD_TEXT_FONT, 18, "OUTLINE")
    TTW_ConfigFrame.Title = title
    local subtitle = header:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 1, -5)
    subtitle:SetText("FOREVER  ·  VERSION " .. tostring(TTW_VERSION or "3.0.2") .. "  ·  Tooltip control centre")
    subtitle:SetTextColor(0.66,0.73,0.81)
    local close = CreateFrame("Button", nil, TTW_ConfigFrame, "UIPanelCloseButton")
    close:SetPoint("TOPRIGHT", -5, -5)

    UI.pages, UI.tabs = {}, {}
    local tabNames = { {"General","General"}, {"Patterns","Patterns"}, {"Profiles","Profiles"}, {"Commands","Commands"} }
    for index, info in ipairs(tabNames) do
        local key, label = info[1], info[2]
        local tab = MakeButton(TTW_ConfigFrame, label, 18, -88 - ((index-1)*43), 132, 34, function() SetPage(key) end)
        UI.tabs[key] = tab
    end

    local contentBG = CreateFrame("Frame", nil, TTW_ConfigFrame, "BackdropTemplate")
    contentBG:SetPoint("TOPLEFT", 160, -76); contentBG:SetPoint("BOTTOMRIGHT", -12, 48)
    MakeBackdrop(contentBG, {0.075,0.09,0.12,0.75}, {0.18,0.24,0.31,1})

    BuildGeneralPage(MakePage("General"))
    BuildPatternsPage(MakePage("Patterns"))
    BuildProfilesPage(MakePage("Profiles"))
    BuildCommandsPage(MakePage("Commands"))

    local footer = CreateFrame("Frame", nil, TTW_ConfigFrame)
    footer:SetPoint("BOTTOMLEFT", 14, 12); footer:SetPoint("BOTTOMRIGHT", -14, 12); footer:SetHeight(28)
    statusText = footer:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    statusText:SetPoint("LEFT", 6, 0); statusText:SetText("Ready")
    statusText:SetTextColor(0.45,0.88,0.68)
    local version = footer:CreateFontString(nil, "OVERLAY", "GameFontDisableSmall")
    version:SetPoint("RIGHT", -4, 0); version:SetText("TTW FOREVER  ·  v" .. tostring(TTW_VERSION or "3.0.2") .. "  ·  CONFIG")

    TTW_ConfigFrame.EnableCheck = UI.enableCheck
    anchorHoverText = generalAnchorLabel
    RefreshGeneral()
    LoadPatternEditor()
    RefreshProfiles()
    SetPage("General")
end

function TTW_ToggleConfigUI()
    TTW_CreateConfigUI()
    if TTW_ConfigFrame:IsShown() then
        TTW_ConfigFrame:Hide()
    else
        if TTW_LoadCurrentSettings then TTW_LoadCurrentSettings() end
        RefreshGeneral()
        LoadPatternEditor()
        RefreshProfiles()
        TTW_ConfigFrame:Show()
    end
end

function TTW_CreateMinimapButton()
    if TTW_MinimapButton or not Minimap then return end
    local button = CreateFrame("Button", "TTW_MinimapButton", Minimap)
    TTW_MinimapButton = button
    button:SetSize(28, 28)
    button:SetFrameStrata("MEDIUM")
    button:SetMovable(true)
    button:EnableMouse(true)
    button:RegisterForClicks("AnyUp")
    button:RegisterForDrag("LeftButton")
    -- Keep the minimap button at the exact angle chosen by the user.  Store
    -- the angle in a dedicated SavedVariable as well as the character state,
    -- so profile changes cannot reset its position.
    local angle = tonumber(TTW_MinimapAngle)
        or (TTWState and tonumber(TTWState.MinimapAngle))
        or 2.4
    local radius = 105
    button.angle = angle
    button:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle)*radius, math.sin(angle)*radius)
    button:SetNormalTexture("Interface\\AddOns\\TTW_Tooltip\\Media\\TTW_Minimap")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    button:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", function(dragButton)
            local mx, my = Minimap:GetCenter()
            local cx, cy = GetCursorPosition()
            local scale = UIParent:GetScale()
            cx, cy = cx/scale, cy/scale
            local angleNow = math.atan2(cy-my, cx-mx)
            dragButton.angle = angleNow
            dragButton:ClearAllPoints()
            dragButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angleNow)*radius, math.sin(angleNow)*radius)
        end)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
        -- Recalculate on release so a very short drag cannot save a stale angle.
        local mx, my = Minimap:GetCenter()
        local cx, cy = GetCursorPosition()
        local scale = UIParent:GetScale()
        cx, cy = cx/scale, cy/scale
        local angleNow = math.atan2(cy-my, cx-mx)
        self.angle = angleNow
        self:ClearAllPoints()
        self:SetPoint("CENTER", Minimap, "CENTER", math.cos(angleNow)*radius, math.sin(angleNow)*radius)
        TTW_MinimapAngle = angleNow
        if TTWState then TTWState.MinimapAngle = angleNow; SaveState() end
    end)
    local tip = CreateFrame("GameTooltip", "TTWMinimapTooltip", UIParent, "GameTooltipTemplate")
    button:SetScript("OnEnter", function(self)
        tip:SetOwner(self, "ANCHOR_NONE")
        tip:ClearAllPoints(); tip:SetPoint("TOP", self, "BOTTOM", 0, -2)
        tip:SetText("Tooltip Wrangler")
        tip:AddLine("Left-drag: move button", 1,1,1)
        tip:AddLine("Right-click: open configuration", 1,1,1)
        tip:Show()
    end)
    button:SetScript("OnLeave", function() tip:Hide() end)
    button:SetScript("OnClick", function(_, mouseButton)
        if mouseButton == "RightButton" then TTW_ToggleConfigUI() end
    end)
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_LOGIN")
    if not TTWState then return end
    TTW_CreateMinimapButton()
end)
