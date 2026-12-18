local cameraType = 0;
local currentItemDisplay = 0;
local isInitialized = false;
local lastLink = nil;
local updateInterval = TOOLTIP_UPDATE_TIME;

local dressUpFrame = nil; 
local mainFrame = CreateFrame("Frame", "AppearanceInfoPreviewFrame", UIParent);

local function ShouldShowFrame()
	if (not lastLink) then
		return false
	end

	local _, _, _, _, _, class, subclass = GetItemInfo(lastLink);

	if ((class == "Armor" or class == "Weapon") and subclass ~= "Miscellaneous" and GameTooltip:IsShown()) then
		return true;
	end

	return false;
end

local function AddIsKnownLine(itemDisplay)
	local count = TransmogGetNumAppearances() or 0;

	for i = 1, count do
		local displayId = TransmogGetAppearanceInfo(i);

		if (itemDisplay == displayId) then
			GameTooltip:AddLine("|cffff80ffAppearance already known.|r");

			return;
		end
	end
end

local function AddAppearanceIDLine(self)
	local _, link = self:GetItem();
	local displayId = GetItemDisplayID(link);
	local _, _, _, _, _, class, subclass, _, inventoryType = GetItemInfo(link);

	if ((class == "Armor" or class == "Weapon") and subclass ~= "Miscellaneous") then
		GameTooltip:AddDoubleLine("|cff88aaffDisplayID:|r", "|cff88aaff"..displayId.."|r");
		AddIsKnownLine(displayId);
	end

	if (inventoryType == "INVTYPE_SHIELD") then
		cameraType = 1;
	elseif (inventoryType == "INVTYPE_RANGED") then
		cameraType = 2;
	elseif (inventoryType == "INVTYPE_RANGEDRIGHT") then
		cameraType = 3;
	elseif (inventoryType == "INVTYPE_CLOAK") then
		cameraType = 4;
	else
		cameraType = 0;
	end
end

local function AppearanceInfo_SetupFrame()
	if (isInitialized) then
		return
	end

	isInitialized = true;
	dressUpFrame = CreateFrame("DressUpModel", "AppearanceInfoPreviewDressUpFrame", mainFrame);

	mainFrame:SetSize(192, 256);
	dressUpFrame:SetPoint("TOPLEFT", "AppearanceInfoPreviewFrame", "TOPLEFT");
	dressUpFrame:SetSize(192, 256);

	mainFrame.texture = mainFrame:CreateTexture();
	mainFrame.texture:SetAllPoints();
	mainFrame.texture:SetTexture("Interface\\AddOns\\AppearanceInfo\\AppearanceInfoPreviewBackground");
	mainFrame.texture:SetTexCoord(0, 0.75, 0, 1);
	
	mainFrame:Hide();
end

local function AppearanceInfo_UpdateItemDisplay()
	local _, link = GameTooltip:GetItem();
	local displayId = GetItemDisplayID(link);

	if (not dressUpFrame.unitLoaded) then
		dressUpFrame:SetUnit("player");

		dressUpFrame.unitLoaded = true;
	end

	if (not lastLink or lastLink ~= link) then
		lastLink = link;
	end

	if (cameraType == 1) then
		dressUpFrame:SetFacing(-2.094395);
	elseif (cameraType == 2) then
		dressUpFrame:SetFacing(-1.5708);
	elseif (cameraType == 3) then
		dressUpFrame:SetFacing(1.5708);
	elseif (cameraType == 4) then
		dressUpFrame:SetFacing(3.14159);
	else
		dressUpFrame:SetFacing(0);
	end

	if (currentItemDisplay ~= displayId) then
		dressUpFrame:Undress();
		dressUpFrame:TryOn(lastLink);

		currentItemDisplay = displayId;
	end
end

local function GameTooltip_OnSetItem(self)
	AddAppearanceIDLine(self);
	AppearanceInfo_UpdateItemDisplay();
end

local function GameTooltip_OnClear(self)
	local tooltipType = nil;

	if (lastLink) then
		tooltipType = string.match(lastLink,"item");
	end

	if (not tooltipType or tooltipType ~= "item") then
		mainFrame:Hide();
	end
end

GameTooltip:HookScript("OnTooltipSetItem", GameTooltip_OnSetItem);
GameTooltip:HookScript("OnTooltipCleared", GameTooltip_OnClear);
GameTooltip:SetScript("OnShow", function(self)
	if (IsControlKeyDown() and not mainFrame:IsShown() and ShouldShowFrame()) then
		mainFrame:SetToplevel(1);
		mainFrame:Show();
	end
end);
mainFrame:RegisterEvent("ADDON_LOADED");
mainFrame:RegisterEvent("MODIFIER_STATE_CHANGED");
mainFrame:SetScript("OnEvent", function(self, event, ...)
	local arg1, arg2 = ...;

	if (event == "ADDON_LOADED" and arg1 == "AppearanceInfo") then
		AppearanceInfo_SetupFrame();
	elseif (event == "MODIFIER_STATE_CHANGED") then
		if (arg1 == "LCTRL") then
			if (arg2 == 1 and ShouldShowFrame()) then
				mainFrame:SetToplevel(1);
				mainFrame:Show();
				AppearanceInfo_UpdateItemDisplay();
			else
				mainFrame:Hide();
			end
		end
	end
end);
mainFrame:SetScript("OnShow", function(self)
	local point = GameTooltip:GetPoint();

	if (point == "BOTTOMLEFT") then
		mainFrame:ClearAllPoints();
		mainFrame:SetPoint("TOPLEFT", "GameTooltip", "TOPRIGHT", 0, 1);
	elseif (point == "BOTTOMRIGHT") then
		mainFrame:ClearAllPoints();
		mainFrame:SetPoint("TOPRIGHT", "GameTooltip", "TOPLEFT", 0, 1);
	end

	if (lastLink) then
		dressUpFrame:Undress();
		dressUpFrame:TryOn(lastLink);

		currentItemDisplay = GetItemDisplayID(lastLink);
	end
end)
mainFrame:SetScript("OnUpdate", function(self, elapsed)
	updateInterval = updateInterval - elapsed;

	if (updateInterval > 0) then
		return;
	end

	updateInterval = TOOLTIP_UPDATE_TIME;

	if (not ShouldShowFrame()) then
		mainFrame:Hide();
	end
end)
