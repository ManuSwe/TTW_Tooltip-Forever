--[[
    Tooltip Wrangler
    Original Author: Fallen
    Maintainer: Thomas Watts

    Forever compatibility fixes:
    - Replaced GetCVar("realmName") with GetRealmName()
    - Removed deprecated XML Backdrop definition
    - Removed unsupported GetBackdropColor() calls

    Modified by: ManuSwe
    Date: 2026-12-01
--]]

--------------------------------------------------------------------------------------------------
-- Localizable strings
--------------------------------------------------------------------------------------------------
local TTW_LOCK;
local TTW_UNLOCK;
local TTW_HELP;
local TTW_FOLLOWMOUSE;
local TTW_USETARGET;
local TTW_RESET;
local TTW_ENABLE;
local TTW_DISABLE;
local TTW_ANCHOR;
local TTW_OFFSET;
local TTW_INVALID;
local TTW_HIDE;
local TTW_DISABLE_MSG;
local TTW_ENABLE_MSG;
local TTW_HELP_MSGS;
local TTW_ANCHOR_INFO_MSG;
local TTW_ANCHORTYPE_LOCALIZED;
local TTW_ANCHOR_LOCALIZED;
local TTW_SMART;
local TTW_SELF;
local TTW_SAVE_VERSION_RESET_MSG;
local TTW_SHOWFRAMENAME;
local TTW_BLIZZARD;
local TTW_REMOVE;
local TTW_ADD;
local TTW_FRAME;
local TTW_LIST;
local TTW_LOADCONFIG;
local TTW_LOADCONFIG_STRING;
local TTW_SAVECONFIG;
local TTW_SAVECONFIG_STRING;
local TTW_COMMANDLIST = {};
local TTW_DELETE = string.lower(DELETE);
local TTW_PROFILE;
local TTW_SHOW;
local TTW_PATTERN_INFO_SHORT;

local TTW_LOCALIZATION = GetLocale();
if( TTW_LOCALIZATION == "NEED TRANSLATIONS" ) then
else --Default translation - ENGLISH
	-- must all be lowercase
	TTW_LOCK = "lock";
	TTW_UNLOCK = "unlock";
	TTW_HELP = "help";
	TTW_ENABLE = "enable";
	TTW_DISABLE = "disable";
	TTW_SHOWFRAMENAME = "showname";
	TTW_LIST = "list";
	TTW_LOADCONFIG = "load";
	TTW_SAVECONFIG = "save";
	TTW_PROFILE = "profile";
	TTW_SHOW = "show";

	--styles
	TTW_FOLLOWMOUSE = "mouse";
	TTW_SMART = "smart";
	TTW_SELF = "self";
	TTW_BLIZZARD = "original";
	TTW_USETARGET = "crosshairs";
	TTW_HIDE = "hide";
	TTW_FRAME = "frame";

	TTW_REMOVE = "remove";
	TTW_ADD = "add";
	TTW_RESET = "reset";
	TTW_ANCHOR = "anchor";
	TTW_OFFSET = "offset";

	--first order commands and pattern commands only
	TTW_COMMANDLIST = {	TTW_LOCK, TTW_UNLOCK, TTW_HELP, TTW_ENABLE, TTW_DISABLE, TTW_SHOWFRAMENAME, TTW_LIST, TTW_FOLLOWMOUSE, TTW_SMART,
						TTW_SELF, TTW_BLIZZARD, TTW_USETARGET, TTW_HIDE, TTW_FRAME, TTW_REMOVE, TTW_ADD, TTW_RESET, TTW_ANCHOR, TTW_OFFSET,
						TTW_PROFILE, TTW_DELETE };

	TTW_INVALID = "Tooltip Wrangler: Invalid command. Type /ttw help for a list of valid commands.";
	TTW_DISABLE_MSG = "Tooltip Wrangler: Disabled.";
	TTW_ENABLE_MSG = "Tooltip Wrangler: Enabled.";
	TTW_ANCHOR_INFO_MSG = "Tooltip Wrangler:\n  Pattern: |cff0000ff%s|r, %s\n  Tooltip style: |cff772377%s|r\n  Anchored by: |cff007777%s|r%s\n  Offsets: |cff777700%d|r, |cff777700%d|r";
	TTW_PATTERN_INFO_SHORT = "  |cff0000ff%s|r, %s, |cff772377%s|r, |cff007777%s|r%s, X:|cff777700%d|r, Y:|cff777700%d|r";
	TTW_SAVE_VERSION_RESET_MSG = "Tooltip Wrangler:\n  old version %s  new version %s\n  Settings have been reset.  We apologize for the inconvenience.";
	TTW_LOADCONFIG_STRING = "Tooltip Wrangler: Loaded configuration for %s.";
	TTW_SAVECONFIG_STRING = "Tooltip Wrangler: %s configuration saved as %s.";
	TTW_HELP_MSGS = {
		"Tooltip Wrangler: Valid command list \(use /ttw <|cff772377command|r>\)", --1
		"  |cff772377disable|r: |cffff0000Disables|r TooltipWrangler.",
		"  |cff772377enable|r: |cff00ff00Enables|r TooltipWrangler.",
		"  |cff772377help|r: Lists valid TooltipWrangler |cff772377commands|r.",
		"  |cff772377list|r: Lists valid |cff0000ffpatterns|r.",
		"  |cff772377lock|r: Hides the crosshairs.", --6
		"  |cff772377profile|r: See Below for profile commands.",
		"  |cff772377showname|r: Toggles output of frame names in General chat window.",
		"  |cff772377unlock|r: Shows the crosshairs.", --9
		"Profile commands: \(use /ttw profile <|cff007777command|r>\)", --10
		"  |cff007777help|r: Shows this help section.", --11
		"  |cff007777list|r: Lists available profiles.",
		"  |cff007777load|r <|cff772277profile|r>: Loads specified profile.",
		"  |cff007777save|r <|cff772277profile|r>: Saves profile. Must be a string.",
		"  |cff007777show|r <|cff772277profile|r>: Shows profile settings. (spammy)",
		"  |cff007777remove|r or |cff007777delete|r <|cff772277profile|r>: Removes the profile.", --16
		"Available tooltip styles: \(use /ttw <|cff0000ffpattern|r> <|cff00ff00style|r>\)", --17
		"  |cff00ff00crosshairs|r: Tooltip will stick to the crosshairs.",
		"  |cff00ff00frame|r <frame>: Tooltip will anchor to the frame specified.",
		"  |cff007777help|r: Shows this help section.",
		"  |cff00ff00hide|r: Hides the tooltip on mouseover.",
		"  |cff00ff00mouse|r: Attaches the tooltip to the mouse cursor.",
		"  |cff00ff00original|r: Default position and orientation.",
		"  |cff00ff00self|r: Attaches tooltip to owner if able.", --23
		"  |cff00ff00smart|r: Tooltip shifts to center screen.", --24
		"Miscellaneous commands: \(use /ttw <|cff0000ffpattern|r> <|cff007777command|r>\)", --25
		"  |cff007777add|r: Adds the pattern.",
		"  |cff007777anchor|r <position>: Sets the corner tooltip anchors from.", --28
		"  |cff007777disable|r: |cffff0000Disables|r the pattern.",
		"  |cff007777enable|r: |cff00ff00Enables|r the pattern.",
		"  |cff007777help|r: Shows this help section.",
		"  |cff007777offset|r <|cff777700x|r> <|cff777700y|r>: Sets tooltip offset to x, y.",
		"  |cff007777remove|r or |cff007777delete|r: Removes the pattern.", --34
		"  |cff007777reset|r: Resets the pattern to default settings.",
	};

	--must remain in the same order of the IDs given to the anchor buttons in XML
	TTW_ANCHOR_LOCALIZED = {
		"topleft",
		"topright",
		"bottomleft",
		"bottomright",
		"top",
		"bottom",
		"left",
		"right",
		"center",
	};

	--must remain in order of anchor types below
	TTW_ANCHORTYPE_LOCALIZED = {
		"Mouse with offsets",
		"Frame",
		"Self",
		"Hidden",
		"Crosshairs",
		"Smart",
		"Original",
	};
end

--------------------------------------------------------------------------------------------------
-- Local Variables
--------------------------------------------------------------------------------------------------
local TTW_MOUSE	= 0;
local TTW_TARGET = 1;
local TTW_SELFANCHOR = 2;
local TTW_HIDETT = 3;
local TTW_CROSSHAIRS = 4;
local TTW_SMARTANCHOR = 5;
local TTW_BLIZZARDANCHOR = 6;

local TTW_ISHOVERING = false;

local TTW_SAVESTATE = {};

local TTW_SAVE_VERSION = "2010E";
local TTW_Current_Config = nil;

--Anchor, flipAnchor, athX, athY, anchorX, anchorY
--must remain in the same order of the IDs given to the anchor buttons in XML
local TTW_ANCHOR_INFO = {
	{ "TOPLEFT", "BOTTOMRIGHT", -1, 1, "LEFT", "TOP" },
	{ "TOPRIGHT", "BOTTOMLEFT", 1, 1, "RIGHT", "TOP" },
	{ "BOTTOMLEFT", "TOPRIGHT", -1, -1, "LEFT", "BOTTOM" },
	{ "BOTTOMRIGHT", "TOPLEFT", 1, -1, "RIGHT", "BOTTOM" },
	{ "TOP", "BOTTOM", 0, 1, "", "TOP" },
	{ "BOTTOM", "TOP", 0, -1, "", "BOTTOM" },
	{ "LEFT", "RIGHT", -1, 0, "LEFT", "" },
	{ "RIGHT", "LEFT", 1, 0, "RIGHT", "" },
	{ "CENTER", "CENTER", 0, 0, "", "" },
};

--Saved functions
local oldGameTooltipHide;
local oldGameTooltipSetOwner;
local oldGameTooltipSetPoint;
--local oldGameTooltipSetAnchorType;
local oldGameTooltipGetAnchorType;

local isRequestingOrig = false;
local savedDCF = DEFAULT_CHAT_FRAME.AddMessage;
local function print(...)
	savedDCF(DEFAULT_CHAT_FRAME, ...);
end

--Global Saved Variables
TTWState = nil;
TTWState_All = nil;

--------------------------------------------------------------------------------------------------
-- Internal functions
--------------------------------------------------------------------------------------------------
local TTW_TooltipSetOwner; --stub

local function TTW_CreateComplexPattern(origStr)
	local tokens = {};
	string.gsub(origStr, "[^%*]*", function(w) if( w and w:len() == 0 ) then table.insert(tokens, "*"); else table.insert(tokens, w); end end);
	table.remove(tokens); --remove the last index, it's always an extra empty
	if( table.getn(tokens) <= 1 ) then
		return nil;
	end
	return tokens;
end

--saves settings under specific name and realm
local function TTW_TooltipSaveConfiguration()
	TTWState_All[TTW_Current_Config] = TTWState;
end

--retrieves settings based on the string parent passed
--tries to find the best match based on successful partial match lengths
--always tries to find exact match first, then partials
--Character*Slot would be better than Character*
--force returns a value even if the pattern is disabled
--returns settings or nil, what it tried to retrieve, what it did retrieve
local function TTW_TooltipRetrieveSettings(parent, force, isNum, profile)
	if( not parent ) then
		return nil, nil;
	end
	local talentPool;
	if( not profile ) then
		talentPool = TTWState.frames;
	else
		talentPool = TTWState_All[profile];
		talentPool = talentPool.frames;
	end
	if( parent == "DEFAULTFILTER" ) then
		return talentPool["DEFAULTFILTER"][2], "DEFAULTFILTER";
	end
	if( parent == "UIParent" ) then
		return talentPool["UIParent"][2], "UIParent";
	end
	--exact matches
	if( talentPool[parent] and (talentPool[parent][2].Enabled or force) ) then
		return talentPool[parent][2], parent;
	end

	if( isNum ) then
		if( isNum < 1 ) then
			return nil, nil;
		end
		local currIndex = 1;
		for key, value in pairs(talentPool) do
			if( currIndex == isNum and (value[2].Enabled or force) ) then
				return value[2], key;
			end
			currIndex = currIndex + 1;
		end
		--if it gets here, we could find the index
		--we could also get here if someone named their frame a number, "2"
		return nil, nil;
	end

	local pKey, pValue = nil, nil;
	local foundmatch = 0;
	local tokens, retA, retB, found, goodCount, shouldStart;
	for key, value in pairs(talentPool) do
		tokens = value[1];
		if( tokens ) then
			found = false;
			goodCount = 0;
			shouldStart = 1;
			for index, str in ipairs(tokens) do
				--minimum of one character needs to be matched with a '*'
				if( str == "*" ) then
					shouldStart = shouldStart + 1;
				else
					retA, retB = string.find(parent, str, shouldStart);
					if( retA and retA >= shouldStart ) then
						--goodCount is number of characters matched
						goodCount = goodCount + (retB - retA) + 1;
						found = true;
						shouldStart = retB + 1;
					else
						found = false;
						break;
					end
				end
			end
			--if another pattern matches more characters, it is a better pattern
			if( found and goodCount > foundmatch ) then
				pKey = key;
				pValue = value[2];
				foundmatch = goodCount;
			end
		end
	end
	if( pKey and pValue ) then
		if( pValue.Enabled or force ) then
			return pValue, pKey;
		end
	end
	return nil, nil;
end

--saves the settings for the pattern parent
--exact matches only, DEFAULTFILTER and UIParent may not be removed or nil
--returns key to which it saved the settings
local function TTW_TooltipSaveSettings(parent, settings)
	if( not parent ) then
		return nil;
	end
	if( parent == "DEFAULTFILTER" ) then
		if( not settings ) then
			return nil;
		end
		TTWState.frames["DEFAULTFILTER"][2] = settings;
	elseif( parent == "UIParent" ) then
		if( not settings ) then
			return nil;
		end
		TTWState.frames["UIParent"][2] = settings;
	elseif( TTWState.frames[parent] ) then
		if( settings ) then
			TTWState.frames[parent][2] = settings;
		else --removal of key
			TTWState.frames[parent] = nil;
		end
	end
	TTW_TooltipSaveConfiguration();
	return parent;
end

local function TTW_ClearOwnedAndHovering()
	TTW_ISHOVERING = false;
end

local TTW_LASTFRAME = nil;
--addons could call only SetPoint or only SetOwner, or both in either order, usually SetOwner first
local function TTW_TooltipSetPoint(tooltip, tAnchor, frame, fAnchor, x, y)
	--if SetPoint gets called before SetOwner, call SetOwner
	frame = (type(frame) == "string" and getglobal(frame) or frame);
	if( isRequestingOrig ) then
		return oldGameTooltipSetPoint(tooltip, tAnchor, frame, fAnchor, x, y);
	else
		TTW_TooltipSetOwner(tooltip, frame, tAnchor, x, y);
	end

	--original style lets the frame set it's own points
	if( isRequestingOrig ) then
		return oldGameTooltipSetPoint(tooltip, tAnchor, frame, fAnchor, x, y);
	elseif( TTW_SAVESTATE.SetPoint ) then
		local tsp = TTW_SAVESTATE.SetPoint;
		return oldGameTooltipSetPoint(tooltip, tsp[1], tsp[2], tsp[3], tsp[4], tsp[5]);
	end
end

--stub declaration above, actual function below
function TTW_TooltipSetOwner(tooltip, parent, anchorStyle, x, y)
	--if no tooltip or no parent, then just set what was sent and bug out.
	TTW_SAVESTATE.SetPoint = nil;
	if( (not tooltip) or (not parent) ) then
		tooltip:ClearAllPoints();
		return oldGameTooltipSetOwner(tooltip, parent, anchorStyle, x, y);
	end

	--could blow up here if parent is nil, etc
	local pType = type(parent);
	--not all valid objects have GetName, such as AceOO objects, in those cases use tostring or nil
	local pStr = (pType == "string" and parent or (parent.GetName and parent:GetName() or nil));
	local settings, whatIs = TTW_TooltipRetrieveSettings(pStr);
	if( not settings ) then
		settings, whatIs = TTW_TooltipRetrieveSettings("DEFAULTFILTER");
	end

	if( TTW_SAVESTATE.ShowFrameName ) then
		if( pStr ~= nil ) then
			print("Frame name is |cff0000ff"..pStr.."|r");
		else
			print("|cffff0000Frame is not named|r");
		end
	end

	TTW_SAVESTATE.tooltip = tooltip;
	TTW_UpdateListener:SetScript("OnUpdate", TTW_PT_ANCHOR_ALPHA_HIDE);
	TTW_ClearOwnedAndHovering();

	if( settings.AnchorType == TTW_BLIZZARDANCHOR ) then
		tooltip:ClearAllPoints();
		isRequestingOrig = true;
		return oldGameTooltipSetOwner(tooltip, parent, anchorStyle, x, y);
	end

	local scale = tooltip:GetEffectiveScale();
	local anchorA, flip = settings.Anchor, nil;
	TTW_SAVESTATE.uiscale = scale;
	TTW_SAVESTATE.anchor = TTW_ANCHOR_INFO[anchorA];
	TTW_SAVESTATE.xOffset = (settings.XOffset or 0);
	TTW_SAVESTATE.yOffset = (settings.YOffset or 0);

	--don't expect an X or Y, may have been phased out
	oldGameTooltipSetOwner(tooltip, parent, "ANCHOR_NONE", x, y);
	isRequestingOrig = false;

	--BOTTOMRIGHT appears do be the default blizzard anchor
	if( not anchorStyle ) then
		anchorStyle = "ANCHOR_BOTTOMRIGHT";
	end

	local xPos =  (settings.XOffset or 0) / scale;
	local yPos =  (settings.YOffset or 0) / scale;
	if( settings.AnchorType == TTW_HIDETT ) then
		tooltip:Hide();
	elseif( settings.AnchorType == TTW_TARGET ) then
		flip = TTW_ANCHOR_INFO[anchorA][2];
		local athX = TTW_ANCHOR_INFO[anchorA][3];
		local athY = TTW_ANCHOR_INFO[anchorA][4];
		local ancX = TTW_ANCHOR_INFO[anchorA][5];
		local ancY = TTW_ANCHOR_INFO[anchorA][6];
		anchorA = TTW_ANCHOR_INFO[anchorA][1];

		tooltip:ClearAllPoints();
		oldGameTooltipSetPoint(tooltip, anchorA, settings.Target, flip, xPos, yPos);
		TTW_SAVESTATE.SetPoint = { anchorA, settings.Target, flip, xPos, yPos };
	elseif( settings.AnchorType == TTW_SMARTANCHOR ) then
		local target = nil;
		flip = TTW_ANCHOR_INFO[anchorA][2];
		local athX = TTW_ANCHOR_INFO[anchorA][3];
		local athY = TTW_ANCHOR_INFO[anchorA][4];
		local ancX = TTW_ANCHOR_INFO[anchorA][5];
		local ancY = TTW_ANCHOR_INFO[anchorA][6];

		target = parent;

		if( target ~= nil ) then
			local leftOwn = target:GetLeft();
			local rightOwn = target:GetRight();
			local topOwn = target:GetTop();
			local bottomOwn = target:GetBottom();
			local UIhorizontal = (UIParent:GetRight() + UIParent:GetLeft()) / 2;
			local UIvertical   = (UIParent:GetTop() + UIParent:GetBottom()) / 2;
			--anchor position check
			if( athX == -1 ) then
				if( xPos + rightOwn > UIhorizontal ) then --right side check, UIright
					ancX = "RIGHT";
					--xPos = 0;
				end
			elseif( athX == 1 ) then
				if( xPos + leftOwn < UIhorizontal ) then --left side check, UIleft
					ancX = "LEFT";
					--xPos = 0;
				end
			elseif( athX == 0 ) then
				if( xPos + leftOwn < UIhorizontal ) then --left side check, UIleft
					ancX = "LEFT";
					--xPos = 0;
				end
				if( xPos + rightOwn > UIhorizontal ) then --right side check, UIright
					ancX = "RIGHT";
					--xPos = 0;
				end
			end
			if( athY == -1 ) then
				if( yPos + topOwn > UIvertical ) then --top side check, UItop
					ancY = "TOP";
					--yPos = 0;
				end
			elseif( athY == 1 ) then
				if( yPos + bottomOwn < UIvertical ) then --bottom side check, UIbottom
					ancY = "BOTTOM";
					--yPos = 0;
				end
			elseif( athY == 0 ) then
				if( yPos + bottomOwn < UIvertical ) then --bottom side check, UIbottom
					ancY = "BOTTOM";
					--yPos = 0;
				end
				if( yPos + topOwn > UIvertical ) then --top side check, UItop
					ancY = "TOP";
					--yPos = 0;
				end
			end
		end
		anchorA = ancY .. ancX;
		for key, value in ipairs(TTW_ANCHOR_INFO) do
			if( value[1] == anchorA ) then
				flip = value[2];
				break;
			end
		end

		tooltip:ClearAllPoints();
		oldGameTooltipSetPoint(tooltip, anchorA, parent, flip, xPos, yPos);
		TTW_SAVESTATE.SetPoint = { anchorA, parent, flip, xPos, yPos };
	elseif( settings.AnchorType == TTW_SELFANCHOR ) then
		flip = TTW_ANCHOR_INFO[anchorA][2];
		local athX = TTW_ANCHOR_INFO[anchorA][3];
		local athY = TTW_ANCHOR_INFO[anchorA][4];
		local ancX = TTW_ANCHOR_INFO[anchorA][5];
		local ancY = TTW_ANCHOR_INFO[anchorA][6];
		anchorA = TTW_ANCHOR_INFO[anchorA][1];

		tooltip:ClearAllPoints();
		oldGameTooltipSetPoint(tooltip, anchorA, parent, flip, xPos, yPos);
		TTW_SAVESTATE.SetPoint = { anchorA, parent, flip, xPos, yPos };
	elseif(settings.AnchorType == TTW_MOUSE) then
		--mouse positioning setup, SetPoint in OnUpdate listener
		TTW_ISHOVERING = true;
		TTW_SAVESTATE.xPos = -1;
		TTW_SAVESTATE.yPos = -1;
		TTW_UpdateListener:SetScript("OnUpdate", TTW_PT_ANCHOR_MOUSE);
	else --if(settings.AnchorType == TTW_CROSSHAIRS) then --crosshairs
		anchorA = TTW_ANCHOR_INFO[anchorA][1];

		tooltip:ClearAllPoints();
		oldGameTooltipSetPoint(tooltip, anchorA, "TTW_RecticleFrame", "CENTER", xPos, yPos);
		TTW_SAVESTATE.SetPoint = { anchorA, "TTW_RecticleFrame", "CENTER", xPos, yPos };
	end
	tooltip.default = 1;
end

--only called currently when comparing items in the auction house
local function TTW_TooltipGetAnchorType(frame, anchor, x, y)
	return false;
end

local function TTW_Reset(parent)
	TTW_UpdateListener:SetScript("OnUpdate", nil);
	TTW_ClearOwnedAndHovering();

	local settings, whatIs = TTW_TooltipRetrieveSettings(parent, true);
	if( not settings ) then
		settings = {};
	end
	settings.Enabled = true;
	settings.Anchor = 4;
	settings.XOffset = nil;
	settings.YOffset = nil;
	settings.Target = nil;
	settings.AnchorType = TTW_CROSSHAIRS;
	local scheck = nil;
	scheck = TTW_TooltipSaveSettings(parent, settings);
	if( scheck ) then
		print(scheck.." settings reset to default.");
	end
end

local function TTW_TooltipHide(frame)
	TTW_UpdateListener:SetScript("OnUpdate", nil);
	oldGameTooltipHide(frame);
	TTW_ClearOwnedAndHovering();
	isRequestingOrig = false;
	TTW_LASTFRAME = nil;
end

local function TTW_TooltipEnableAddOn(override)
	if( TTWState.Enabled and not override ) then
		return;
	end
	GameTooltip:Hide();
	TTWState.Enabled = true;
	if( TTWState.Lock ) then
		TTW_RecticleFrame:Hide();
	else
		TTW_RecticleFrame:Show();
	end
	if( GameTooltip.Hide ~= TTW_TooltipHide ) then
		oldGameTooltipHide = GameTooltip.Hide;
		GameTooltip.Hide = TTW_TooltipHide;
	end
	if( GameTooltip.SetOwner ~= TTW_TooltipSetOwner ) then
		oldGameTooltipSetOwner = GameTooltip.SetOwner;
		GameTooltip.SetOwner = TTW_TooltipSetOwner;
	end
	if( GameTooltip.SetPoint ~= TTW_TooltipSetPoint ) then
		oldGameTooltipSetPoint = GameTooltip.SetPoint;
		GameTooltip.SetPoint = TTW_TooltipSetPoint;
	end
	if( GameTooltip.GetAnchorType ~= TTW_TooltipGetAnchorType ) then
		oldGameTooltipGetAnchorType = GameTooltip.GetAnchorType;
		GameTooltip.GetAnchorType = TTW_TooltipGetAnchorType;
	end
	print(TTW_ENABLE_MSG);
end

local function TTW_TooltipDisableAddOn(override)
	if( not TTWState.Enabled and not override ) then
		return;
	end
	GameTooltip:Hide();
	TTWState.Enabled = false;
	TTW_RecticleFrame:Hide();
	if( GameTooltip.Hide == TTW_TooltipHide ) then
		GameTooltip.Hide = oldGameTooltipHide;
		oldGameTooltipHide = nil;
	end
	if( GameTooltip.SetOwner == TTW_TooltipSetOwner ) then
		GameTooltip.SetOwner = oldGameTooltipSetOwner;
		oldGameTooltipSetOwner = nil;
	end
	if( GameTooltip.SetPoint == TTW_TooltipSetPoint ) then
		GameTooltip.SetPoint = oldGameTooltipSetPoint;
		oldGameTooltipSetPoint = nil;
	end
	if( GameTooltip.GetAnchorType == TTW_TooltipGetAnchorType ) then
		GameTooltip.GetAnchorType = oldGameTooltipGetAnchorType;
		oldGameTooltipGetAnchorType = nil;
	end
	print(TTW_DISABLE_MSG);
end

local function TTW_PrintProfilePattern(profile, pattern)
	local settings, whatIs = TTW_TooltipRetrieveSettings(pattern, true, false, profile);
	local tat = "";
	if( settings.AnchorType == TTW_TARGET ) then
		tat = string.format(" to |cff0000ff%s|r", settings.Target);
	end
	local anchortype = TTW_ANCHORTYPE_LOCALIZED[settings.AnchorType + 1];
	local anchor = TTW_ANCHOR_LOCALIZED[settings.Anchor];
	local isEnabled = (settings.Enabled and "|cff00ff00Enabled|r" or "|cffff0000Disabled|r");
	local outInfo = string.format(
									TTW_PATTERN_INFO_SHORT,
									whatIs,
									isEnabled,
									anchortype,
									anchor,
									tat,
									(settings.XOffset or 0),
									(settings.YOffset or 0)
								);
	print(outInfo);
end

local function TTW_PrintFilterSettings(parent, shortPrint)
	if( shortPrint ) then
		print(parent.." has been changed.");
		return;
	end
	local settings, whatIs = TTW_TooltipRetrieveSettings(parent, true);
	if( not settings ) then
		return;
	end
	
	local tat = "";
	if( settings.AnchorType == TTW_TARGET ) then
		tat = string.format(" to |cff0000ff%s|r", settings.Target);
	end
	local anchortype = TTW_ANCHORTYPE_LOCALIZED[settings.AnchorType + 1];
	local anchor = TTW_ANCHOR_LOCALIZED[settings.Anchor];
	local isEnabled = (settings.Enabled and "|cff00ff00Enabled|r" or "|cffff0000Disabled|r");
	local outInfo = string.format(
									TTW_ANCHOR_INFO_MSG,
									whatIs,
									isEnabled,
									anchortype,
									anchor,
									tat,
									(settings.XOffset or 0),
									(settings.YOffset or 0)
								);
	print(outInfo);
end

local function TTW_ShowHelp(hs, he)
	if( not hs ) then
		hs = 1;
	end
	if( not he ) then
		he = 99;
	end
	local index = 1;
	for _, line in ipairs(TTW_HELP_MSGS) do
		if( index >= hs and index <= he ) then
			print(line);
		end
		index = index + 1;
	end
end

--Shamelessly stolen from ACUI_MyBank
--It's awesome, use it.
local function TTW_ACUI_MyBank_Trim(s)
	return (string.gsub(s, "^%s*(.-)%s*$", "%1"));
end

local function TTW_CopyTable(tbl)
	if( type(tbl) ~= "table" ) then --should only reach this possibly the first call, otherwise tbl will always be a table
		return tbl;
	end
	local temp = {};
	for key, value in pairs(tbl) do
		if( type(value) ~= "table" ) then
			temp[key] = value;
		else
			temp[key] = TTW_CopyTable(value);
		end
	end
	return temp;
end

local function bingeandpurge()
	TTWState = {};
	TTWState.frames = {};
	TTWState.frames["UIParent"] = { nil, {} };
	TTW_Reset("UIParent");
	TTWState.frames["DEFAULTFILTER"] = { nil, {} };
	TTW_Reset("DEFAULTFILTER");
	TTWState.Enabled = true;
	TTWState.SaveVersion = TTW_SAVE_VERSION;
end

local function TTW_TooltipLoadConfiguration(loadConfig)
	--load playerName config only if it exists
	if( not loadConfig ) then
		loadConfig = TTW_Current_Config;
	end
	if( TTWState_All[loadConfig] ) then
		TTWState = TTW_CopyTable(TTWState_All[loadConfig]);
		if( type(TTWState) == "string" ) then --load config specified by the string
			loadConfig = TTWState;
			TTWState = TTW_CopyTable(TTWState_All[loadConfig]);
		end
		if( type(TTWState) == "string" ) then --if it's still a string, load default, otherwise could cause infinite loop
			loadConfig = "default"; --ie. load A, A says load B, B says load C, C says load A, etc
			TTWState = TTW_CopyTable(TTWState_All[loadConfig]);
		end
	elseif( TTWState_All["default"] ) then --if a config isn't found, load the default
		loadConfig = "default";
		TTWState = TTW_CopyTable(TTWState_All[loadConfig]);
	end
	if( not TTWState ) then --will reach here if TTWState is a nil, default settings do not exist
		loadConfig = TTW_Current_Config;
		bingeandpurge(); --reset to fallback settings
	elseif( TTWState.SaveVersion ~= TTW_SAVE_VERSION ) then --old version, can't count on default
		loadConfig = TTW_Current_Config;
		local lastSaveVersion = TTWState.SaveVersion;
		bingeandpurge(); --reset to fallback settings
		local out = string.format(TTW_SAVE_VERSION_RESET_MSG, (lastSaveVersion or UNKNOWN), TTW_SAVE_VERSION);
		print(out);
	end
	if( loadConfig == TTW_Current_Config ) then --reset settings or using non redirected configuration
		TTW_TooltipSaveConfiguration();
	else
		TTWState_All[TTW_Current_Config] = loadConfig;
		loadConfig = TTW_Current_Config.." |cffff0000"..loadConfig.."|r";
	end
	local out = string.format(TTW_LOADCONFIG_STRING, loadConfig);
	print(out);

	if(TTWState.Enabled) then
		TTW_TooltipEnableAddOn(true);
	else
		TTW_TooltipDisableAddOn(true);
	end
end

local function TTW_SlashCommandHandler(msg, shortPrint)
	if( not msg or msg == "" or msg == TTW_HELP ) then
		TTW_ShowHelp(1, 36);
		return;
	end
	local tokens = {};
	string.gsub(msg, "([%S]+)", function(w) table.insert(tokens, w); end);

	local command = string.lower(tokens[1]);
	local foundCommand = false;
	if( command == TTW_HELP or not tokens[1] ) then
		TTW_ShowHelp(1, 36);
		return;
	elseif( command == TTW_ENABLE ) then
		TTW_TooltipEnableAddOn();
		foundCommand = true;
	elseif( command == TTW_DISABLE ) then
		TTW_TooltipDisableAddOn();
		foundCommand = true;
	elseif( command == TTW_LOCK ) then
		if( not TTWState.Lock ) then
			TTW_RecticleFrame:Hide();
			TTWState.Lock = true;
			GameTooltip:Hide();
			foundCommand = true;
		end
	elseif( command == TTW_UNLOCK ) then
		if( TTWState.Lock ) then
			TTWState.Lock = nil;
			TTW_RecticleFrame:Show();
			GameTooltip:Hide();
			foundCommand = true;
		end
	elseif( command == TTW_SHOWFRAMENAME ) then
		TTWState.ShowFrameName = nil;
		TTW_SAVESTATE.ShowFrameName = (not TTW_SAVESTATE.ShowFrameName) or nil;
		return; --not persistent
	elseif( command == TTW_LIST ) then --list PATTERNS
		local index = 1;
		local outTxt;
		print("Available patterns:");
		for key, value in pairs(TTWState.frames) do
			outTxt = index..": "..key;
			if( not value[2].Enabled ) then
				outTxt = outTxt.." |cffff0000DISABLED|r";
			end
			print(outTxt);
			index = index + 1;
		end
		return;
	elseif( command == TTW_PROFILE ) then
		local command2 = tokens[2];
		if( command2 ) then
			command2 = string.lower(command2);
		else --show profile help
			TTW_ShowHelp(10, 16);
			return;
		end
		if( command2 == TTW_LIST ) then
			print("Available profiles:");
			local index = 1;
			local outTxt;
			for config, values in pairs(TTWState_All) do
				outTxt = index..": "..config;
				if( type(values) == "string" ) then
					outTxt = outTxt.." |cffff0000"..values.."|r";
				end
				print(outTxt);
				index = index + 1;
			end
			return;
		elseif( command2 == TTW_HELP ) then --show profile help
			TTW_ShowHelp(10, 16);
			return;
		end
		local profileName = tokens[3];
		local profileIsNum = tonumber(profileName);
		if( command2 == TTW_SAVECONFIG ) then
			if( not profileName or profileIsNum ) then
				profileName = "default";
			end
			if( profileName ~= TTW_Current_Config ) then
				TTWState_All[profileName] = TTWState;
				TTWState_All[TTW_Current_Config] = profileName;
			end
			local out = string.format(TTW_SAVECONFIG_STRING, TTW_Current_Config, profileName);
			print(out);
			return;
		end
		if( not profileName ) then
			TTW_ShowHelp(10, 16);
			return;
		end
		local tPro = string.lower(profileName);
		local index = 1;
		profileName = nil;
		for config, values in pairs(TTWState_All) do
			if( profileIsNum and profileIsNum == index ) then
				profileName = config;
				break;
			elseif( string.find(string.lower(config), tPro, 1, true) ) then
				profileName = config;
				break;
			end
			index = index + 1;
		end
		if( not profileName ) then
			print("TooltipWrangler: "..tPro.." not found.");
			return;
		end
		if( command2 == TTW_REMOVE or command2 == TTW_DELETE ) then
			local tcc = string.lower(TTW_Current_Config);
			if( profileName == "default" or string.find(tcc, profileName, 1, true) ) then
				print("TooltipWrangler: "..profileName.." may not be deleted at this time.");
				return;
			end
			index = 1;
			tcc = TTWState_All[TTW_Current_Config];
			if( type(tcc) == "string" and string.lower(tcc) == profileName ) then
				TTW_TooltipLoadConfiguration("default");
			end
			local tempC;
			for config, values in pairs(TTWState_All) do
				--removes the specified config and sets those that refer to it to default
				tempC = string.lower(config);
				if( string.find(tempC, profileName, 1, true) ) then
					TTWState_All[config] = nil;
				elseif( type(values) == "string" and string.find(string.lower(values), profileName, 1, true) ) then
					TTWState_All[config] = "default";
				end
				index = index + 1;
			end
			print("TooltipWrangler: "..profileName.." profile deleted.");
			return;
		elseif( command2 == TTW_LOADCONFIG ) then
			TTW_TooltipLoadConfiguration(profileName);
			return;
		elseif( command2 == TTW_SHOW ) then
			local talentPool = TTWState_All[profileName];
			if( type(talentPool) == "string" ) then
				profileName = talentPool;
				talentPool = TTWState_All[talentPool];
			end
			for pattern, values in pairs(talentPool.frames) do
				TTW_PrintProfilePattern(profileName, pattern);
			end
			return;
		end
	end
	if( foundCommand ) then
		foundCommand = false;
		TTW_TooltipSaveConfiguration();
		return;
	end
	if( not TTWState.Enabled ) then
		print(TTW_DISABLE_MSG);
		return;
	end

	local filter = tokens[1];
	if( filter == "default" ) then
		filter = "DEFAULTFILTER";
	end
	local isNum = tonumber(filter);
	local settings, whatIs = TTW_TooltipRetrieveSettings(filter, true, isNum);
	if( whatIs ) then
		filter = whatIs;
	end
	if( not settings ) then
		if( tokens[2] == TTW_ADD ) then
			for key, value in ipairs(TTW_COMMANDLIST) do
				if( filter == value ) then
					print(filter.." is a protected command and may not be used.");
					return;
				end
			end
			local searchStr = TTW_CreateComplexPattern(filter);
			TTWState.frames[filter] = { searchStr, {} };
			TTW_Reset(filter);
			print(filter.." added to patterns.");
			return;
		else
			for key, value in ipairs(TTW_COMMANDLIST) do
				if( filter == value ) then
					TTW_SlashCommandHandler(("DEFAULTFILTER "..msg), true);
					TTW_SlashCommandHandler(("UIParent "..msg), true);
					return;
				end
			end
			print(filter.." not found.  Nothing changed.");
			return;
		end
	elseif( not tokens[2] ) then
		TTW_PrintFilterSettings(filter, shortPrint);
		return;
	end

	if( not tokens[2] ) then
		print(TTW_INVALID);
		return;
	end

	command = string.lower(tokens[2]);
	foundCommand = false;
	--check and set styles, or remove the pattern
	if( command == TTW_HELP ) then --styles help
		TTW_ShowHelp(17, 24);
		return;
	elseif( command == TTW_ADD ) then
		print(filter.." already exists.  Nothing changed.");
		return;
	elseif( command == TTW_REMOVE or command == TTW_DELETE ) then
		foundCommand = TTW_TooltipSaveSettings(filter, nil);
		if( foundCommand ) then
			print(filter.." removed from patterns.");
		else
			print(filter.." is a persistent pattern and may not be removed.");
		end
		return;
	elseif( command == TTW_FOLLOWMOUSE ) then
		settings.AnchorType = TTW_MOUSE;
		foundCommand = true;
	elseif( command == TTW_SMART ) then
		settings.AnchorType = TTW_SMARTANCHOR;
		foundCommand = true;
	elseif( command == TTW_SELF ) then
		settings.AnchorType = TTW_SELFANCHOR;
		foundCommand = true;
	elseif( command == TTW_BLIZZARD ) then
		settings.AnchorType = TTW_BLIZZARDANCHOR;
		foundCommand = true;
	elseif( command == TTW_USETARGET ) then
		settings.AnchorType = TTW_CROSSHAIRS;
		foundCommand = true;
	elseif( command == TTW_HIDE ) then
		settings.AnchorType = TTW_HIDETT;
		foundCommand = true;
	elseif( command == TTW_FRAME ) then
		local target = getglobal(tokens[3]);
		if( not target ) then
			print((tokens[3] or "nil").." not found.  Frame does not exist.");
			print(TTW_HELP_MSGS[17]);
			print(TTW_HELP_MSGS[19]);
			return;
		end
		settings.AnchorType = TTW_TARGET;
		settings.Target = tokens[3];
		foundCommand = true;
	end
	if( foundCommand ) then
		filter = TTW_TooltipSaveSettings(filter, settings);
		TTW_PrintFilterSettings(filter, shortPrint);
		return;
	end

	local modifier = nil;
	if( tokens[3] ~= nil ) then
		modifier = string.lower(tokens[3]);
	end
	if( command == TTW_HELP ) then --pattern help
		TTW_ShowHelp(25, 36);
		return;
	elseif( command == TTW_ENABLE ) then
		settings.Enabled = true;
	elseif( command == TTW_DISABLE ) then
		settings.Enabled = nil;
	elseif ( command == TTW_RESET ) then
		TTW_Reset(filter);
	elseif( command == TTW_ANCHOR ) then
		if( not modifier ) then
			modifier = "FOO";
		end
		local foundPoint = false;
		for index, value in ipairs(TTW_ANCHOR_LOCALIZED) do
			if( modifier == value ) then
				foundPoint = true;
				settings.Anchor = index;
				break;
			end
		end
		if( not foundPoint ) then
			print(TTW_HELP_MSGS[25]);
			print(TTW_HELP_MSGS[28]);
			print("Valid anchors are:");
			print(table.concat(TTW_ANCHOR_LOCALIZED, ", "));
			return;
		end
	elseif( command == TTW_OFFSET ) then
		if( not modifier or not tokens[4] ) then
			print(TTW_HELP_MSGS[25]);
			print(TTW_HELP_MSGS[33]);
			return;
		end
		local xoff = tonumber(modifier);
		local yoff = tonumber(tokens[4]);
		if( xoff ) then
			if( xoff ~= 0 ) then
				settings.XOffset = xoff;
			else
				settings.XOffset = nil;
			end
		end
		if( yoff ) then
			if( yoff ~= 0 ) then
				settings.YOffset = yoff;
			else
				settings.YOffset = nil;
			end
		end
	else
		print(TTW_INVALID);
		return;
	end
	filter = TTW_TooltipSaveSettings(filter, settings);
	TTW_PrintFilterSettings(filter, shortPrint);
	return;
end

--------------------------------------------------------------------------------------------------
-- Handler functions
--------------------------------------------------------------------------------------------------

--Alpha&HideHackOnUpdate, stopping updates when mouseover fades out
function TTW_PT_ANCHOR_ALPHA_HIDE(frame, elapsed)
	local tooltip = TTW_SAVESTATE.tooltip;
	if( tooltip and (not tooltip:IsShown()) ) then
		tooltip:Hide();
		return;
	end
end

--MouseOnUpdate
function TTW_PT_ANCHOR_MOUSE(frame, elapsed)
	TTW_PT_ANCHOR_ALPHA_HIDE(frame, elapsed);
	if( TTW_ISHOVERING ) then -- mouse positioning
		local xPos, yPos = GetCursorPosition();
		--if cursor didn't move, do nothing
		if( xPos ~= TTW_SAVESTATE.xPos or yPos ~= TTW_SAVESTATE.yPos ) then
			local tooltip = TTW_SAVESTATE.tooltip;
			local uiscale = TTW_SAVESTATE.uiscale;

			TTW_SAVESTATE.xPos = xPos;
			TTW_SAVESTATE.yPos = yPos;
			xPos = (xPos + TTW_SAVESTATE.xOffset) / uiscale;
			yPos = (yPos + TTW_SAVESTATE.yOffset) / uiscale;
			tooltip:ClearAllPoints();
			oldGameTooltipSetPoint(tooltip, TTW_SAVESTATE.anchor[1], "UIParent", "BOTTOMLEFT", xPos, yPos);
		end
	end
	return;
end

--OnEvent
function TTW_TooltipOnEvent(frame, event)
	if( event == "PLAYER_LOGIN" ) then
		--load and check TTWState if available
		if( not TTWState_All ) then
			TTWState_All = {};
		end
		TTW_Current_Config = (UnitName("player").."|"..TTW_ACUI_MyBank_Trim(GetRealmName()));
		TTW_TooltipLoadConfiguration(TTW_Current_Config);

		--Not really needed, just a nitpick
		frame:UnregisterEvent("PLAYER_LOGIN");
		frame:SetScript("OnEvent", nil);
	end
end

--OnMouseDown
function TTW_TooltipOnMouseDown(frame)
	GameTooltip:Hide();
	frame:StartMoving();
end

--OnMouseUp
function TTW_TooltipOnMouseUp(frame)
	GameTooltip:Hide();
	frame:StopMovingOrSizing();
end

--OnLoad
function TTW_TooltipOnLoad(frame)
	-- Register our slash command
	SLASH_TTW1 = "/tooltipwrangler";
	SLASH_TTW2 = "/ttw";
	SlashCmdList["TTW"] = TTW_SlashCommandHandler;

	frame:SetScript("OnEvent", TTW_TooltipOnEvent);
	frame:RegisterEvent("PLAYER_LOGIN");
	frame:SetScript("OnLoad", nil);
end

--Make sweet sweet hate with EnhTooltip
if( EnhTooltip ) then
function EnhTooltip.AddLine(lineText, moneyAmount, embed, bExact)
	EnhancedTooltip.curEmbed = true;
	local text = "";
	if (moneyAmount) then
		text = lineText .. ": " .. EnhTooltip.GetTextGSC(moneyAmount, bExact);
	else
		text = lineText;
	end
	table.insert(EnhTooltip.Private.embedLines, {text});
end
end
