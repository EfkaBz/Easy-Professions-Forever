-- Easy Professions (Forever): "Forever" theme (the game's own look, as in Books on map Forever:
-- portrait window with the addon icon, title and version in the top strip, red close button,
-- spellbook parchment holding a dark gold-bordered box for the content, small dark panels with a
-- thin gold border, game buttons and drop-down menus, gold and brown palette). The "default" theme
-- is the addon's own skin (Skin.lua). Chosen in the title bar; applied at ADDON_LOADED (a reload
-- switches theme), it replaces the skin constructors so every window keeps the same calls.
local _, ns = ...
local S = ns.Skin
local C = S.C

S.BLIZZ = false

-- Blizzard colors: gold titles, white text, dark brown boxes, red-brown active pills
local PALETTE = {
  bg1 = { 0.07, 0.055, 0.04, 0.96 }, bg2 = { 0.03, 0.022, 0.015, 0.96 },
  well = { 0.04, 0.03, 0.02, 0.92 },
  trim = { 0.6, 0.5, 0.2, 0.85 }, ring = { 0.9, 0.75, 0.3, 1 },
  rule = { 0.45, 0.37, 0.18, 1 },
  gold = { 1, 0.82, 0, 1 }, accent = { 1, 0.82, 0, 1 },
  text = { 1, 1, 1, 1 }, muted = { 0.72, 0.7, 0.64, 1 }, dim = { 0.86, 0.84, 0.78, 1 },
  good = { 0.25, 1, 0.25, 1 }, bad = { 1, 0.3, 0.3, 1 },
  btn1 = { 0.16, 0.12, 0.08, 1 }, btn2 = { 0.07, 0.05, 0.03, 1 },
  primary1 = { 0.55, 0.1, 0.04, 1 }, primary2 = { 0.3, 0.05, 0.02, 1 },
  pill1 = { 0.55, 0.1, 0.04, 1 }, pill2 = { 0.3, 0.05, 0.02, 1 },
}

local count = 0
local function uniqueName(kind)
  count = count + 1
  return "EasyProfessionsForever" .. kind .. count
end

-- small panels: dark dialog background, thin gold border
local SMALL_BACKDROP = {
  bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
  edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
  tile = true, tileSize = 32, edgeSize = 16,
  insets = { left = 4, right = 4, top = 4, bottom = 4 },
}
local DIALOG_BACKDROP = {
  bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background-Dark",
  edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Gold-Border",
  tile = true, tileSize = 32, edgeSize = 24,
  insets = { left = 6, right = 6, top = 6, bottom = 6 },
}

local function addBackdrop(f, def)
  if not f.SetBackdrop and BackdropTemplateMixin then
    Mixin(f, BackdropTemplateMixin)
    f:HookScript("OnSizeChanged", f.OnBackdropSizeChanged)
  end
  if f.SetBackdrop then f:SetBackdrop(def) return true end
end

-- one parchment page behind the whole window: the spellbook's left page, cut before the
-- spine and stretched, so there is no fold in the middle
local function parchment(f)
  local page = f:CreateTexture(nil, "BACKGROUND", nil, 2)
  page:SetPoint("TOPLEFT", 4, -22)
  page:SetPoint("BOTTOMRIGHT", -4, 4)
  local info = C_Texture and C_Texture.GetAtlasInfo and C_Texture.GetAtlasInfo("spellbook-background-evergreen-left")
  if type(info) == "table" and info.file then
    local l, r = info.leftTexCoord or 0, info.rightTexCoord or 1
    local t, b = info.topTexCoord or 0, info.bottomTexCoord or 1
    page:SetTexture(info.file)
    page:SetTexCoord(l + (r - l) * 0.04, l + (r - l) * 0.8, t + (b - t) * 0.02, b - (b - t) * 0.02)
  else
    page:SetTexture("Interface\\Spellbook\\Spellbook-Page-1")
    page:SetTexCoord(0.02, 0.7, 0.02, 0.88)
  end
end

local function child(f, key)
  local v = rawget(f, key)
  if type(v) == "table" then return v end
end

local function setPortrait(f)
  local pc = child(f, "PortraitContainer")
  local tex = (pc and child(pc, "portrait")) or child(f, "portrait")
  if not tex then
    tex = f:CreateTexture(nil, "OVERLAY")
    tex:SetSize(58, 58)
    tex:SetPoint("TOPLEFT", -5, 7)
  end
  tex:SetTexture(ns.ICON)
  if tex.SetMask then pcall(tex.SetMask, tex, "Interface\\CharacterFrame\\TempPortraitAlphaMask") end
end

-- Constructors -------------------------------------------------------------------
local B = {}

-- dark box with a thin gold border (lists, cards, menus); tiny ones: a 1px gold frame
function B.Rounded(f, r, _, _, border)
  if (r or 12) <= 5 then
    S.Box(f, { PALETTE.pill1, PALETTE.pill2 }, border and PALETTE.ring or PALETTE.trim)
    return f
  end
  if addBackdrop(f, SMALL_BACKDROP) then
    f:SetBackdropColor(1, 1, 1, 0.95)
    f.borders = {}
    f.SetBorderColor = function(self, red, g, b, a) self:SetBackdropBorderColor(red, g, b, a or 1) end
    f:SetBorderColor(1, 1, 1, 1)
  else
    S.Box(f, PALETTE.well, PALETTE.trim)
  end
  return f
end

function B.Shadow(f) return f end
function B.EdgeGlow() end

function B.CloseButton(parent, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelCloseButton")
  b:SetSize(26, 26)
  b:SetScript("OnClick", onClick or function() S.Close(parent) end)
  return b
end

function B.Button(parent, text, width, height, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(width or 120, height or 24)
  b:SetText((text and text ~= "") and text or " ")
  b.text = child(b, "Text") or b:GetFontString()
  if not b.text then
    b.text = b:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    b.text:SetPoint("CENTER")
    b:SetFontString(b.text)
  end
  b:SetText(text or "")
  b.fitWidth = (width or 120) - 8
  b:SetScript("OnClick", onClick)
  return b
end

-- the dark box the content of a big window sits in, drawn on the window itself (above the
-- parchment, under every text): rounded fill + gold edge, from `top` px under the top edge
local HEADER = 60
local function darkBox(f, top)
  local box = CreateFrame("Frame", nil, f)
  box:SetPoint("TOPLEFT", 8, -top)
  box:SetPoint("BOTTOMRIGHT", -8, 8)
  for _, t in pairs(S.Slice9(f, S.MEDIA .. "RoundFill", 64, 16, 8, "BACKGROUND", 3, box)) do
    t:SetVertexColor(0.03, 0.025, 0.02, 0.88)
  end
  for _, t in pairs(S.Slice9(f, S.MEDIA .. "RoundEdge", 64, 16, 8, "BACKGROUND", 4, box)) do
    t:SetVertexColor(0.6, 0.5, 0.2, 0.9)
  end
  return box
end

-- big windows: portrait frame with the parchment; small ones: dialog box with a title row
function B.Window(name, parent, width, height, title)
  local f
  if width >= 500 then
    local ok, frame = pcall(CreateFrame, "Frame", name, parent or UIParent, "PortraitFrameTemplate")
    if ok then
      f = frame
    else
      f = CreateFrame("Frame", name, parent or UIParent)
      addBackdrop(f, DIALOG_BACKDROP)
    end
    setPortrait(f)
    parchment(f)
    f.inset = darkBox(f, HEADER + 2)
    f.portraitFrame = true
    -- the title band (drag handle) runs from the portrait to the close button
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", 58, 0)
    bar:SetPoint("TOPRIGHT", -26, 0)
    bar:SetHeight(22)
    f.titleBar = bar
    local tc = child(f, "TitleContainer")
    local t = child(f, "TitleText") or (tc and child(tc, "TitleText"))
    if not t then
      t = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
      t:SetPoint("TOP", 0, -5)
    end
    f.title = t
  else
    f = CreateFrame("Frame", name, parent or UIParent)
    addBackdrop(f, DIALOG_BACKDROP)
    local bar = CreateFrame("Frame", nil, f)
    bar:SetPoint("TOPLEFT", 8, -6)
    bar:SetPoint("TOPRIGHT", -8, -6)
    bar:SetHeight(28)
    f.titleBar = bar
    f.title = bar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    f.title:SetPoint("LEFT", 8, -2)
  end
  f.title:SetText(title or "")
  f.close = child(f, "CloseButton")
  if not f.close then
    f.close = B.CloseButton(f)
    f.close:SetPoint("TOPRIGHT", -4, -4)
  end
  f.close:SetScript("OnClick", function() S.Close(f) end)
  f:SetSize(width, height)
  f:EnableMouse(true)
  f:SetClampedToScreen(true)
  f:HookScript("OnShow", function(self) S.AnimateOpen(self, self.openDX, self.openDY) end)
  return f
end

-- the game's drop-down menu; options = { {value, button text, menu text, language of its font} }
-- (the old UIDropDownMenu may be missing on this client: the addon's own menu then, in the
-- theme's colors)
local ownDropdown
function B.Dropdown(parent, options, width, menuWidth, getValue, onSelect, tooltip)
  local name = uniqueName("DropDown")
  local ok, dd = false, nil
  if UIDropDownMenu_Initialize and UIDropDownMenu_SetWidth and UIDropDownMenu_AddButton then
    ok, dd = pcall(CreateFrame, "Frame", name, parent, "UIDropDownMenuTemplate")
  end
  if not ok or not dd then
    return ownDropdown(parent, options, width, menuWidth, getValue, onSelect, tooltip)
  end
  UIDropDownMenu_SetWidth(dd, math.max(44, width - 20))
  local function refresh()
    local v = getValue()
    for _, o in ipairs(options) do
      if o[1] == v then UIDropDownMenu_SetText(dd, o[2]) end
    end
  end
  UIDropDownMenu_Initialize(dd, function(_, level)
    local v = getValue()
    for _, o in ipairs(options) do
      local info = UIDropDownMenu_CreateInfo()
      info.text, info.value, info.checked = o[3] or o[2], o[1], o[1] == v
      -- each language is written in its own alphabet
      if o[4] then info.fontObject = S.Font(12, o[4]) end
      info.func = function()
        CloseDropDownMenus()
        onSelect(o[1])
        refresh()
      end
      UIDropDownMenu_AddButton(info, level)
    end
  end)
  local btn = child(dd, "Button") or _G[name .. "Button"]
  if tooltip and btn then
    btn:HookScript("OnEnter", function(self)
      GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
      GameTooltip:AddLine(tooltip, 1, 1, 1)
      GameTooltip:Show()
    end)
    btn:HookScript("OnLeave", function() GameTooltip:Hide() end)
  end
  function dd:SetText(t) UIDropDownMenu_SetText(self, t) end
  dd.Refresh = refresh
  refresh()
  return dd
end

-- theme: "default" (the addon's own skin) or "forever" (the game's interface)
function ns.ApplyTheme(theme)
  if theme ~= "forever" then return end
  S.BLIZZ = true
  ownDropdown = S.Dropdown
  for k, v in pairs(PALETTE) do C[k] = v end
  C.border, C.card, C.bg = C.trim, C.well, C.bg2
  for k, fn in pairs(B) do S[k] = fn end
end
