local OPTIONS_BG = Material("scpunity/menus/2d/MainMenu_CustomGame_Background.png", "smooth")
local BUTTON_PRIMARY_DEFAULT = Material("scpunity/menus/2d/MainMenu_Button_Primary_Default.png", "smooth")
local BUTTON_PRIMARY_HOVER = Material("scpunity/menus/2d/MainMenu_Button_Primary_Hover.png", "smooth")
local BUTTON_PRIMARY_PRESS = Material("scpunity/menus/2d/MainMenu_Button_Primary_Press.png", "smooth")
local BUTTON_SPECIAL_DEFAULT = Material("scpunity/menus/2d/MainMenu_Button_Special_Default.png", "smooth")
local BUTTON_SPECIAL_HOVER = Material("scpunity/menus/2d/MainMenu_Button_Special_Hover.png", "smooth")

CreateClientConVar("scp_crosshair_enabled", "1", true, false, "Enable SCP Unity crosshair.", 0, 1)
CreateClientConVar("scp_crosshair_r", "255", true, false, "Crosshair red channel.", 0, 255)
CreateClientConVar("scp_crosshair_g", "255", true, false, "Crosshair green channel.", 0, 255)
CreateClientConVar("scp_crosshair_b", "255", true, false, "Crosshair blue channel.", 0, 255)
CreateClientConVar("scp_crosshair_a", "200", true, false, "Crosshair alpha channel.", 0, 255)
CreateClientConVar("scp_audio_ambient", "1", true, false, "Ambient music volume.", 0, 1)
CreateClientConVar("scp_audio_ui", "0.5", true, false, "UI music volume.", 0, 1)
CreateClientConVar("scp_audio_ui_migrated", "0", true, false, "Migrates UI music volume default.")
CreateClientConVar("scp_audio_ui_migrated_v2", "0", true, false, "Migrates UI music volume default v2.")
CreateClientConVar("scp_audio_chase", "1", true, false, "Chase music volume.", 0, 1)
CreateClientConVar("scp_menu_music", "default", true, false, "Main menu music selection.")

local uiVolumeMigration = GetConVar("scp_audio_ui_migrated_v2")
if uiVolumeMigration and uiVolumeMigration:GetInt() == 0 then
  local uiVolume = GetConVar("scp_audio_ui")
  local numeric = uiVolume and uiVolume:GetFloat() or 1
  if numeric >= 0.99 then
    RunConsoleCommand("scp_audio_ui", "0.5")
  end

  RunConsoleCommand("scp_audio_ui_migrated_v2", "1")
end

local MENU_MUSIC_OPTIONS = {
  { key = "default", label = "Default (menu_alt.mp3)" },
  { key = "anniversary", label = "Anniversary (menu.mp3)" },
  { key = "trailer", label = "Trailer (menuevent1.mp3)" },
  { key = "cinematic", label = "Cinematic (menuevent2.mp3)" },
  { key = "holiday", label = "Holiday (menuxmas.mp3)" }
}

surface.CreateFont("SCPUnityOptionsTitle", {
  font = "Titillium Web Light",
  size = 60,
  weight = 300,
  antialias = true
})

surface.CreateFont("SCPUnityOptionsHeader", {
  font = "Open Sans Semibold",
  size = 28,
  weight = 600,
  antialias = true
})

surface.CreateFont("SCPUnityOptionsLabel", {
  font = "Open Sans Light",
  size = 20,
  weight = 400,
  antialias = true
})

surface.CreateFont("SCPUnityOptionsNote", {
  font = "Open Sans Italic",
  size = 18,
  weight = 300,
  antialias = true
})

surface.CreateFont("SCPUnityOptionsButton", {
  font = "Open Sans Semibold",
  size = 22,
  weight = 600,
  antialias = true
})

local optionsPanel
local popupPanel

local function CreateOptionSlider(parent, label, convar, min, max, decimals, posX, posY, width)
  local slider = vgui.Create("DNumSlider", parent)
  slider:SetPos(posX, posY)
  slider:SetSize(width, 28)
  slider:SetText(label)
  slider:SetMin(min)
  slider:SetMax(max)
  slider:SetDecimals(decimals)
  slider:SetConVar(convar)

  slider.Label:SetFont("SCPUnityOptionsLabel")
  slider.TextArea:SetFont("SCPUnityOptionsLabel")
  slider.TextArea:SetWide(50)

  function slider:Paint(w, h)
    return true
  end

  return slider
end

local function CreateOptionCheckbox(parent, label, convar, posX, posY)
  local checkbox = vgui.Create("DCheckBoxLabel", parent)
  checkbox:SetPos(posX, posY)
  checkbox:SetText(label)
  checkbox:SetConVar(convar)
  checkbox:SetFont("SCPUnityOptionsLabel")
  checkbox:SizeToContents()
  return checkbox
end

local function CreateOptionDropdown(parent, label, options, convar, posX, posY, width)
  local dropdownLabel = vgui.Create("DLabel", parent)
  dropdownLabel:SetFont("SCPUnityOptionsLabel")
  dropdownLabel:SetText(label)
  dropdownLabel:SizeToContents()
  dropdownLabel:SetPos(posX, posY)

  local combo = vgui.Create("DComboBox", parent)
  combo:SetPos(posX, posY + 26)
  combo:SetSize(width, 28)
  combo:SetFont("SCPUnityOptionsLabel")
  combo:SetSortItems(false)

  for _, option in ipairs(options) do
    combo:AddChoice(option.label, option.key)
  end

  local cvar = GetConVar(convar)
  local currentKey = cvar and cvar:GetString() or options[1].key
  local currentLabel = options[1].label
  for _, option in ipairs(options) do
    if option.key == currentKey then
      currentLabel = option.label
      break
    end
  end

  combo:SetValue(currentLabel)

  function combo:OnSelect(_, _, data)
    RunConsoleCommand(convar, data)
  end

  return combo, dropdownLabel
end

local function CreateMenuButton(parent, label, style, posX, posY, width, height, onClick)
  local button = vgui.Create("DButton", parent)
  button:SetText("")
  button:SetPos(posX, posY)
  button:SetSize(width, height)
  button.Label = label
  button.DoClick = onClick or function() end

  function button:Paint(w, h)
    local material
    local hovered = self:IsHovered()
    local pressed = self:IsDown()

    if style == "special" then
      material = hovered and BUTTON_SPECIAL_HOVER or BUTTON_SPECIAL_DEFAULT
    else
      if pressed then
        material = BUTTON_PRIMARY_PRESS
      elseif hovered then
        material = BUTTON_PRIMARY_HOVER
      else
        material = BUTTON_PRIMARY_DEFAULT
      end
    end

    surface.SetMaterial(material)
    local alpha = style == "special" and 200 or 255
    surface.SetDrawColor(255, 255, 255, alpha)
    surface.DrawTexturedRect(0, 0, w, h)

    draw.SimpleText(self.Label, "SCPUnityOptionsButton", w * 0.5, h * 0.5, Color(245, 245, 245), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  end

  return button
end

local function ApplyMenuMusicVolume()
  local uiVolume = 1
  local cvar = GetConVar("scp_audio_ui")
  if cvar then
    uiVolume = math.Clamp(cvar:GetFloat(), 0, 1)
  end

  if SCPUnity and SCPUnity.UpdateMenuMusicVolume then
    SCPUnity.UpdateMenuMusicVolume(uiVolume)
  end
end

cvars.AddChangeCallback("scp_audio_ui", function(_, _, newValue)
  if not newValue then
    return
  end

  local volume = tonumber(newValue) or 1
  if SCPUnity and SCPUnity.UpdateMenuMusicVolume then
    SCPUnity.UpdateMenuMusicVolume(math.Clamp(volume, 0, 1))
  end
end, "SCPUnityMenuMusicVolume")

local function DrawOptionsBackground(panel, w, h)
  surface.SetMaterial(OPTIONS_BG)
  surface.SetDrawColor(255, 255, 255, 255)
  surface.DrawTexturedRect(0, 0, w, h)

end

SCPUnity = SCPUnity or {}

function SCPUnity.OpenOptionsMenu()
  if IsValid(optionsPanel) then
    optionsPanel:Remove()
  end

  optionsPanel = vgui.Create("DPanel")
  optionsPanel:SetSize(ScrW(), ScrH())
  optionsPanel:SetPos(0, 0)
  optionsPanel:SetMouseInputEnabled(true)
  optionsPanel:SetKeyboardInputEnabled(true)
  optionsPanel:MakePopup()

  function optionsPanel:Paint(w, h)
    surface.SetDrawColor(0, 0, 0, 180)
    surface.DrawRect(0, 0, w, h)
  end

  if IsValid(SCPUnity.MenuPanel) then
    SCPUnity.MenuPanel:SetMouseInputEnabled(false)
    SCPUnity.MenuPanel:SetKeyboardInputEnabled(false)
  end

  local panelW = ScrW() * 0.72
  local panelH = ScrH() * 0.76

  popupPanel = vgui.Create("DPanel", optionsPanel)
  popupPanel:SetSize(panelW, panelH)
  popupPanel:Center()

  function popupPanel:Paint(w, h)
    DrawOptionsBackground(self, w, h)
  end

  local leftX = panelW * 0.08
  local rightX = panelW * 0.52
  local startY = panelH * 0.18
  local sectionSpacing = panelH * 0.1
  local sliderWidth = panelW * 0.36
  local settingsOffset = -40
  local settingsStartY = startY + settingsOffset

  local crosshairHeader = vgui.Create("DLabel", popupPanel)
  crosshairHeader:SetFont("SCPUnityOptionsHeader")
  crosshairHeader:SetText("CROSSHAIR")
  crosshairHeader:SizeToContents()
  crosshairHeader:SetPos(leftX, settingsStartY - 46)

  CreateOptionCheckbox(popupPanel, "Enable in-game crosshair?", "scp_crosshair_enabled", leftX, settingsStartY)
  CreateOptionSlider(popupPanel, "Red", "scp_crosshair_r", 0, 255, 0, leftX, settingsStartY + 36, sliderWidth)
  CreateOptionSlider(popupPanel, "Green", "scp_crosshair_g", 0, 255, 0, leftX, settingsStartY + 82, sliderWidth)
  CreateOptionSlider(popupPanel, "Blue", "scp_crosshair_b", 0, 255, 0, leftX, settingsStartY + 128, sliderWidth)
  CreateOptionSlider(popupPanel, "Transparency", "scp_crosshair_a", 0, 255, 0, leftX, settingsStartY + 174, sliderWidth)

  local previewW = panelW * 0.2
  local previewH = panelH * 0.2
  local previewPanel = vgui.Create("DPanel", popupPanel)
  previewPanel:SetSize(previewW, previewH)
  previewPanel:SetPos(rightX, settingsStartY + 36)

  function previewPanel:Paint(w, h)
    local r = GetConVar("scp_crosshair_r"):GetInt()
    local g = GetConVar("scp_crosshair_g"):GetInt()
    local b = GetConVar("scp_crosshair_b"):GetInt()
    local a = GetConVar("scp_crosshair_a"):GetInt()

    local centerX = w * 0.5
    local centerY = h * 0.5
    local size = 28
    local gap = 10

    surface.SetDrawColor(r, g, b, a)
    surface.DrawLine(centerX - gap - size, centerY, centerX - gap, centerY - size * 0.6)
    surface.DrawLine(centerX - gap - size, centerY, centerX - gap, centerY + size * 0.6)
    surface.DrawLine(centerX + gap + size, centerY, centerX + gap, centerY - size * 0.6)
    surface.DrawLine(centerX + gap + size, centerY, centerX + gap, centerY + size * 0.6)
  end

  local audioHeaderY = settingsStartY + 210 + sectionSpacing
  local audioHeader = vgui.Create("DLabel", popupPanel)
  audioHeader:SetFont("SCPUnityOptionsHeader")
  audioHeader:SetText("AUDIO")
  audioHeader:SizeToContents()
  audioHeader:SetPos(leftX, audioHeaderY)

  local audioNote = vgui.Create("DLabel", popupPanel)
  audioNote:SetFont("SCPUnityOptionsNote")
  audioNote:SetText("Note: For the best experience we recommend leaving the music sliders at full.")
  audioNote:SizeToContents()
  audioNote:SetPos(leftX, audioHeaderY + 32)

  CreateOptionSlider(popupPanel, "Ambient Music", "scp_audio_ambient", 0, 1, 2, leftX, audioHeaderY + 74, sliderWidth)
  CreateOptionSlider(popupPanel, "UI Music", "scp_audio_ui", 0, 1, 2, leftX, audioHeaderY + 118, sliderWidth)
  CreateOptionSlider(popupPanel, "Chase Music", "scp_audio_chase", 0, 1, 2, leftX, audioHeaderY + 162, sliderWidth)
  CreateOptionDropdown(popupPanel, "Main Menu Music", MENU_MUSIC_OPTIONS, "scp_menu_music", leftX, audioHeaderY + 210, sliderWidth)

  local gmodButtonWidth = panelW * 0.22
  local gmodButtonHeight = gmodButtonWidth * (BUTTON_SPECIAL_DEFAULT:Height() / BUTTON_SPECIAL_DEFAULT:Width())
  local gmodButtonY = startY + 210 + sectionSpacing + 260
  CreateMenuButton(popupPanel, "Open GMod Options", "primary", leftX, gmodButtonY, gmodButtonWidth, gmodButtonHeight, function()
    if RunGameUICommand then
      RunGameUICommand("openoptionsdialog")
      return
    end

    if gui and gui.ActivateGameUI then
      gui.ActivateGameUI()
    else
      RunConsoleCommand("gameui_activate")
    end

    timer.Simple(0, function()
      RunConsoleCommand("gamemenucommand", "openoptionsdialog")
      RunConsoleCommand("gamemenucommand", "resizetogame")
    end)
  end)

  local backButtonWidth = panelW * 0.14
  local backButtonHeight = backButtonWidth * (BUTTON_PRIMARY_DEFAULT:Height() / BUTTON_PRIMARY_DEFAULT:Width())
  CreateMenuButton(popupPanel, "Back", "primary", panelW - backButtonWidth - panelW * 0.08, panelH - backButtonHeight - panelH * 0.08, backButtonWidth, backButtonHeight, function()
    SCPUnity.CloseOptionsMenu()
  end)

  ApplyMenuMusicVolume()
end

function SCPUnity.CloseOptionsMenu()
  if IsValid(optionsPanel) then
    optionsPanel:Remove()
  end

  if IsValid(SCPUnity.MenuPanel) then
    SCPUnity.MenuPanel:SetMouseInputEnabled(true)
    SCPUnity.MenuPanel:SetKeyboardInputEnabled(true)
  end
end

