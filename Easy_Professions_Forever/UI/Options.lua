-- Easy Professions (Forever): page in the game's options (Esc > Options > AddOns) and entry in the
-- game's addon menu (button at the top right of the minimap): both open the guide window, so the
-- minimap button can stay hidden
local _, ns = ...
local L, S = ns.L, ns.Skin

local TITLE = "Easy Professions (Forever)"

local function closeGameSettings()
  if SettingsPanel and SettingsPanel:IsShown() then HideUIPanel(SettingsPanel) end
  if InterfaceOptionsFrame and InterfaceOptionsFrame:IsShown() then HideUIPanel(InterfaceOptionsFrame) end
  if GameMenuFrame and GameMenuFrame:IsShown() then HideUIPanel(GameMenuFrame) end
end

local function openGuides()
  closeGameSettings()
  ns.Browser:Toggle(true)
end

-- built at its first display: theme and language are loaded by then
local function buildSettingsPanel(panel)
  local icon = S.Icon(panel, 40)
  icon:SetPoint("TOPLEFT", 16, -16)
  icon.tex:SetTexture(ns.ICON)
  icon.tex:SetTexCoord(0, 1, 0, 1)
  local title = S.Text(panel, 18, "gold")
  title:SetPoint("LEFT", icon, "RIGHT", 12, 4)
  title:SetText(TITLE)
  local version = S.Text(panel, 12, "muted")
  version:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -3)
  version:SetText("v" .. ns.VERSION)

  local hint = S.Text(panel, 13, "text")
  hint:SetPoint("TOPLEFT", icon, "BOTTOMLEFT", 0, -18)
  hint:SetPoint("RIGHT", panel, "RIGHT", -16, 0)
  hint:SetJustifyH("LEFT")
  hint:SetText(L("Tous les réglages sont dans la fenêtre de l'addon. Tu peux aussi l'ouvrir avec /epf.",
    "All settings are in the addon window. You can also open it with /epf."))

  local open = S.Button(panel, L("Ouvrir les guides", "Open the guides"), 200, 28, openGuides, true)
  open:SetPoint("TOPLEFT", hint, "BOTTOMLEFT", 0, -14)
end

local function registerSettings()
  local panel = CreateFrame("Frame")
  panel.name = TITLE
  panel:SetScript("OnShow", function(self)
    if not self.built then self.built = true; buildSettingsPanel(self) end
  end)
  if Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory then
    local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
  elseif InterfaceOptions_AddCategory then
    InterfaceOptions_AddCategory(panel)
  end
end
registerSettings()

-- addon menu of the game: always there, even when the minimap button is hidden
ns.On("LOGIN", function()
  if not (AddonCompartmentFrame and AddonCompartmentFrame.RegisterAddon) then return end
  pcall(AddonCompartmentFrame.RegisterAddon, AddonCompartmentFrame, {
    text = "Easy Professions",
    icon = ns.ICON,
    notCheckable = true,
    func = function(_, input)
      local btn = type(input) == "table" and input.buttonName or input
      if btn == "RightButton" then ns.Tracker:Toggle() else ns.Browser:Toggle() end
    end,
    funcOnEnter = function(button)
      GameTooltip:SetOwner(button, "ANCHOR_LEFT")
      GameTooltip:AddLine("Easy Professions |cff8e9ac0Forever|r")
      GameTooltip:AddLine(L("Clic gauche : tous les guides", "Left-click: all guides"), 1, 1, 1)
      GameTooltip:AddLine(L("Clic droit : fenêtre de suivi", "Right-click: tracking window"), 1, 1, 1)
      GameTooltip:Show()
    end,
    funcOnLeave = function() GameTooltip:Hide() end,
  })
end)
