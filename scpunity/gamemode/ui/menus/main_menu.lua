local MENU_BG = Material("scpunity/menus/2d/MainMenu_Background_Faded.png", "smooth")
local MENU_LOGO = Material("scpunity/menus/SCP_Unity_logo_Faded.png", "smooth")
local MENU_DISCORD_PANEL_BG = Material("scpunity/menus/2d/PatreonRewards_Offices-Background.png", "smooth")
local MENU_DISCORD_BUTTON_BG = Material("scpunity/menus/2d/Button_Patreon-Background-NoShadow.png", "smooth")

local MENU_MUSIC_TRACKS = {
  ["default"] = "scpunity/music/ost/menu_alt.mp3",
  ["anniversary"] = "scpunity/music/ost/menu.mp3",
  ["trailer"] = "scpunity/music/ost/menuevent1.mp3",
  ["cinematic"] = "scpunity/music/ost/menuevent2.mp3",
  ["holiday"] = "scpunity/music/ost/menuxmas.mp3"
}

local MENU_SCENE_POS = Vector(9808.602539, 213.352432, 283.297882)
local MENU_SCENE_ANG = Angle(13.282525, 138.351059, 0)

surface.CreateFont("SCPUnityMenuTitle", {
  font = "Titillium Web Light",
  size = 140,
  weight = 300,
  antialias = true
})

surface.CreateFont("SCPUnityMenuSubtitle", {
  font = "Open Sans Light",
  size = 60,
  weight = 300,
  antialias = true
})

surface.CreateFont("SCPUnityMenuButton", {
  font = "Open Sans Light",
  size = 42,
  weight = 600,
  antialias = true
})

surface.CreateFont("SCPUnityMenuPanelTitle", {
  font = "Open Sans Semibold",
  size = 24,
  weight = 600,
  antialias = true
})

surface.CreateFont("SCPUnityMenuPanelText", {
  font = "Open Sans Light",
  size = 20,
  weight = 300,
  antialias = true
})

surface.CreateFont("SCPUnityMenuPanelButton", {
  font = "Open Sans Semibold",
  size = 22,
  weight = 600,
  antialias = true
})


local menuPanel
local menuSound
local StopMenuSound
local StartMenuSound
local spectateFadeActive = false
local spectateFadeStart = 0
local spectateFadeDuration = 0.4
local spectateFadeHold = 0.1
local spectateFadePanel

local function GetMenuMusicPath()
  local cvar = GetConVar("scp_menu_music")
  local key = cvar and cvar:GetString() or "default"
  local track = MENU_MUSIC_TRACKS[key]
  if not track then
    track = MENU_MUSIC_TRACKS["default"]
  end

  return track
end

local function GetMenuMusicVolume()
  local cvar = GetConVar("scp_audio_ui")
  if cvar then
    return math.Clamp(cvar:GetFloat(), 0, 1)
  end

  return 1
end

local function UpdateMenuMusicVolume(volume)
  local clamped = math.Clamp(volume, 0, 1)
  if clamped <= 0 then
    if menuSound then
      menuSound:ChangeVolume(0, 0)
    end
    return
  end

  if menuSound then
    if menuSound.IsPlaying and not menuSound:IsPlaying() then
      menuSound:PlayEx(clamped, 100)
    else
      menuSound:ChangeVolume(clamped, 0)
    end
  elseif IsValid(menuPanel) then
    StartMenuSound()
  end
end

StopMenuSound = function()
  if menuSound then
    menuSound:Stop()
    menuSound = nil
  end

  timer.Remove("SCPUnityMenuMusicLoop")
end

StartMenuSound = function()
  if not IsValid(LocalPlayer()) then
    return
  end

  StopMenuSound()

  local volume = GetMenuMusicVolume()

  local track = GetMenuMusicPath()
  menuSound = CreateSound(LocalPlayer(), track)
  if menuSound then
    menuSound:PlayEx(volume, 100)
  end

  local duration = SoundDuration(track)
  if duration and duration > 0 then
    timer.Create("SCPUnityMenuMusicLoop", duration, 0, function()
      if menuSound then
        local loopVolume = GetMenuMusicVolume()
        if loopVolume <= 0 then
          menuSound:ChangeVolume(0, 0)
          return
        end

        menuSound:Stop()
        menuSound:PlayEx(loopVolume, 100)
        menuSound:ChangeVolume(loopVolume, 0)
      end
    end)
  end
end

local function SendMenuState(state)
  if not IsValid(LocalPlayer()) then
    return
  end

  local messageId = util.NetworkStringToID("SCPUnityMenuState")
  if not messageId or messageId == 0 then
    timer.Simple(0.1, function()
      if IsValid(LocalPlayer()) then
        SendMenuState(state)
      end
    end)
    return
  end

  net.Start("SCPUnityMenuState")
  net.WriteBool(state)
  net.SendToServer()
end

local function SendSpectateState(state)
  if not IsValid(LocalPlayer()) then
    timer.Simple(0.1, function()
      SendSpectateState(state)
    end)
    return
  end

  local messageId = util.NetworkStringToID("SCPUnitySpectate")
  if not messageId or messageId == 0 then
    timer.Simple(0.1, function()
      if IsValid(LocalPlayer()) then
        SendSpectateState(state)
      end
    end)
    return
  end

  net.Start("SCPUnitySpectate")
  net.WriteBool(state)
  net.SendToServer()
end

local function StartSpectateTransition()
  spectateFadeActive = true
  spectateFadeStart = CurTime()
  SendSpectateState(true)

  if IsValid(spectateFadePanel) then
    spectateFadePanel:Remove()
  end

  spectateFadePanel = vgui.Create("DPanel")
  spectateFadePanel:SetSize(ScrW(), ScrH())
  spectateFadePanel:SetPos(0, 0)
  spectateFadePanel:SetMouseInputEnabled(false)
  spectateFadePanel:SetKeyboardInputEnabled(false)
  spectateFadePanel:SetPaintBackground(false)
  spectateFadePanel:SetDrawOnTop(true)
  spectateFadePanel:MoveToFront()

  function spectateFadePanel:Think()
    self:SetSize(ScrW(), ScrH())
  end

  function spectateFadePanel:Paint(w, h)
    if not spectateFadeActive then
      self:Remove()
      return
    end

    local elapsed = CurTime() - spectateFadeStart
    local outDuration = spectateFadeDuration
    local holdDuration = spectateFadeHold
    local inDuration = spectateFadeDuration
    local alpha = 0

    if elapsed < outDuration then
      alpha = math.Clamp(elapsed / outDuration, 0, 1) * 255
    elseif elapsed < outDuration + holdDuration then
      alpha = 255
    elseif elapsed < outDuration + holdDuration + inDuration then
      local t = (elapsed - outDuration - holdDuration) / inDuration
      alpha = (1 - math.Clamp(t, 0, 1)) * 255
    else
      spectateFadeActive = false
      self:Remove()
      return
    end

    surface.SetDrawColor(0, 0, 0, alpha)
    surface.DrawRect(0, 0, w, h)
  end
end

local function EnableMenuScene()
  hook.Add("CalcView", "SCPUnityMenuScene", function(_, _, _, fov)
    if not IsValid(menuPanel) then
      return
    end

    return {
      origin = MENU_SCENE_POS,
      angles = MENU_SCENE_ANG,
      fov = fov or 75,
      drawviewer = true
    }
  end)

  hook.Add("ShouldDrawLocalPlayer", "SCPUnityMenuScene", function()
    if IsValid(menuPanel) then
      return false
    end
  end)
end

local function DisableMenuScene()
  hook.Remove("CalcView", "SCPUnityMenuScene")
  hook.Remove("ShouldDrawLocalPlayer", "SCPUnityMenuScene")
end

local function CreateMenuButton(parent, label, onClick)
  local button = vgui.Create("DButton", parent)
  button:SetText("")
  button.Label = label
  button.DoClick = onClick or function() end

  function button:Paint(w, h)
    local hovered = self:IsHovered()
    local alpha = 255
    local parentPanel = self:GetParent()
    if parentPanel and parentPanel.MainAlpha then
      alpha = math.floor(255 * parentPanel.MainAlpha)
    end

    local textColor = hovered and Color(207, 163, 58, alpha) or Color(240, 240, 240, alpha)
    draw.SimpleText(self.Label, "SCPUnityMenuButton", 0, h * 0.5, textColor, TEXT_ALIGN_LEFT, TEXT_ALIGN_CENTER)
  end

  return button
end


local function BuildMenu(fadeIn)
  if IsValid(menuPanel) then
    menuPanel:Remove()
  end

  menuPanel = vgui.Create("DPanel")
  menuPanel:SetSize(ScrW(), ScrH())
  menuPanel:SetPos(0, 0)
  SCPUnity.MenuPanel = menuPanel
  menuPanel:SetMouseInputEnabled(true)
  menuPanel:SetKeyboardInputEnabled(true)
  menuPanel.FadeInStart = fadeIn and CurTime() or nil
  menuPanel.FadeInDuration = 1.0

  menuPanel.View = "main"
  menuPanel.TargetView = "main"
  menuPanel.LastView = "main"
  menuPanel.MainAlpha = 1
  menuPanel.TeamAlpha = 0
  menuPanel.TeamTransitionStart = nil
  menuPanel.TeamTransitionDuration = 0.4
  menuPanel.TeamTransitionFrom = "main"
  menuPanel.TeamTransitionTo = "main"
  menuPanel.EscapeWasDown = false

  menuPanel.MenuButtons = {}
  menuPanel.MenuButtons[1] = CreateMenuButton(menuPanel, "SPECTATE", function()
    StartSpectateTransition()
    if SCPUnity and SCPUnity.CloseMainMenu then
      SCPUnity.CloseMainMenu()
    end
  end)
  menuPanel.MenuButtons[2] = CreateMenuButton(menuPanel, "TEAM SELECT", function()
    if menuPanel.SetView then
      menuPanel:SetView("teams")
    else
      menuPanel.View = "teams"
      menuPanel.TeamTransitionStart = CurTime()
    end
  end)
  menuPanel.MenuButtons[3] = CreateMenuButton(menuPanel, "OPTIONS", function()
    if SCPUnity and SCPUnity.OpenOptionsMenu then
      SCPUnity.OpenOptionsMenu()
    end
  end)
  menuPanel.MenuButtons[4] = CreateMenuButton(menuPanel, "CREDITS")

  menuPanel.CreditsButton = CreateMenuButton(menuPanel, "DISCONNECT", function()
    RunConsoleCommand("disconnect")
  end)

  if SCPUnity and SCPUnity.CreateTeamSelectPanel then
    menuPanel.TeamSelectPanel = SCPUnity.CreateTeamSelectPanel(menuPanel)
  else
    menuPanel.TeamSelectPanel = vgui.Create("DPanel", menuPanel)
    menuPanel.TeamSelectPanel:SetPaintBackground(false)
  end

  function menuPanel:SetView(view)
    if self.TargetView == view then
      return
    end

    self.TeamTransitionFrom = self.View
    self.TeamTransitionTo = view
    self.TargetView = view
    self.TeamTransitionStart = CurTime()
  end

  function menuPanel:PerformLayout(w, h)
    local baseX = w * 0.08
    local baseY = h * 0.38
    local spacing = 66
    local width = 360
    local height = 54

    for index, button in ipairs(self.MenuButtons) do
      button:SetSize(width, height)
      button:SetPos(baseX, baseY + (index - 1) * spacing)
    end

    self.CreditsButton:SetSize(width, height)
    self.CreditsButton:SetPos(baseX, h - height - h * 0.06)

    if IsValid(self.TeamSelectPanel) then
      self.TeamSelectPanel:SetSize(w, h)
      self.TeamSelectPanel:SetPos(0, 0)

      if self.TeamSelectPanel.Note then
        self.TeamSelectPanel.Note:SetPos(w * 0.5 - self.TeamSelectPanel.Note:GetWide() * 0.5, h - self.TeamSelectPanel.Note:GetTall() - h * 0.06)
      end
    end
  end

  function menuPanel:Paint(w, h)
    local fade = 1
    if self.FadeInStart then
      fade = math.Clamp((CurTime() - self.FadeInStart) / self.FadeInDuration, 0, 1)
    end

    local alpha = math.floor(255 * fade)
    local mainAlpha = math.floor(255 * fade * (self.MainAlpha or 1))

    surface.SetMaterial(MENU_BG)
    surface.SetDrawColor(255, 255, 255, alpha)
    surface.DrawTexturedRect(0, 0, w, h)

    draw.SimpleText("SCP", "SCPUnityMenuTitle", w * 0.08, h * 0.11, Color(245, 245, 245, mainAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.SimpleText("CONTAINMENT BREACH", "SCPUnityMenuSubtitle", w * 0.08, h * 0.11 + 130, Color(207, 163, 58, mainAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)

    local width = MENU_LOGO:Width()
    local height = MENU_LOGO:Height()
    local fitScale = math.min(w * 0.6 / width, h * 0.6 / height, 1)
    local sizeW = width * fitScale
    local sizeH = height * fitScale
    local x = w - sizeW + w * 0.12
    local y = h - sizeH + h * 0.12

    surface.SetMaterial(MENU_LOGO)
    surface.SetDrawColor(255, 255, 255, alpha)
    surface.DrawTexturedRect(x, y, sizeW, sizeH)

    local panelWidth = w * 0.34
    local panelHeight = panelWidth * (MENU_DISCORD_PANEL_BG:Height() / MENU_DISCORD_PANEL_BG:Width())
    local panelX = w - panelWidth - w * 0.04
    local panelY = h * 0.03
    local panelPadding = panelWidth * 0.06

    surface.SetMaterial(MENU_DISCORD_PANEL_BG)
    surface.SetDrawColor(255, 255, 255, mainAlpha)
    surface.DrawTexturedRect(panelX, panelY, panelWidth, panelHeight)

    draw.SimpleText("DISCORD COMMUNITY", "SCPUnityMenuPanelTitle", panelX + panelPadding, panelY + panelPadding, Color(255, 255, 255, mainAlpha), TEXT_ALIGN_LEFT, TEXT_ALIGN_TOP)
    draw.DrawText("Join Aerie Servers to\nsupport the server", "SCPUnityMenuPanelText", panelX + panelPadding, panelY + panelPadding + 34, Color(230, 230, 230, mainAlpha), TEXT_ALIGN_LEFT)

    local buttonWidth = panelWidth * 0.2
    local buttonHeight = buttonWidth * (MENU_DISCORD_BUTTON_BG:Height() / MENU_DISCORD_BUTTON_BG:Width())
    local buttonX = panelX + panelPadding * 1.4
    local buttonY = panelY + panelHeight - buttonHeight - panelPadding * 1.6

    surface.SetMaterial(MENU_DISCORD_BUTTON_BG)
    surface.SetDrawColor(255, 255, 255, mainAlpha)
    surface.DrawTexturedRect(buttonX, buttonY, buttonWidth, buttonHeight)

    draw.SimpleText("Join Discord", "SCPUnityMenuPanelButton", buttonX + buttonWidth * 0.5, buttonY + buttonHeight * 0.5, Color(245, 245, 245, mainAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    if fade < 1 then
      surface.SetDrawColor(0, 0, 0, 255 - alpha)
      surface.DrawRect(0, 0, w, h)
    end
  end

  function menuPanel:Think()
    if not self.TeamTransitionStart then
      local escapeDown = input.IsKeyDown(KEY_ESCAPE)
      if escapeDown and not self.EscapeWasDown and (self.View == "teams" or self.TargetView == "teams") then
        self.TeamTransitionFrom = "teams"
        self.TeamTransitionTo = "main"
        self.TargetView = "main"
        self.TeamTransitionStart = CurTime()
        self.View = "teams"
      end
      self.EscapeWasDown = escapeDown
    else
      self.EscapeWasDown = false
    end

    if not self.TeamTransitionStart and self.LastView and self.View ~= self.LastView then
      self.TeamTransitionFrom = self.LastView
      self.TeamTransitionTo = self.View
      self.TargetView = self.View
      self.TeamTransitionStart = CurTime()
      self.LastView = self.View
    end

    local mainAlpha = 1
    local teamAlpha = 0

    if self.TeamTransitionStart then
      local transitionDuration = self.TeamTransitionDuration
      local sequentialExit = self.TeamTransitionFrom == "teams" and self.TeamTransitionTo == "main"
      if sequentialExit then
        transitionDuration = transitionDuration * 2
      end

      local progress = math.Clamp((CurTime() - self.TeamTransitionStart) / transitionDuration, 0, 1)

      if self.TeamTransitionFrom == "main" and self.TeamTransitionTo == "teams" then
        mainAlpha = 1 - progress
        teamAlpha = progress
      elseif sequentialExit then
        if progress < 0.5 then
          local t = progress / 0.5
          teamAlpha = 1 - t
          mainAlpha = 0
        else
          local t = (progress - 0.5) / 0.5
          teamAlpha = 0
          mainAlpha = t
        end
      end

      if progress >= 1 then
        self.View = self.TeamTransitionTo
        self.TargetView = self.View
        self.TeamTransitionFrom = self.View
        self.TeamTransitionStart = nil
        self.LastView = self.View
      end
    else
      if self.View == "teams" then
        mainAlpha = 0
        teamAlpha = 1
      end
    end

    self.MainAlpha = mainAlpha
    self.TeamAlpha = teamAlpha

    for _, button in ipairs(self.MenuButtons) do
      if IsValid(button) then
        button:SetMouseInputEnabled(mainAlpha > 0.05)
      end
    end

    if IsValid(self.CreditsButton) then
      self.CreditsButton:SetMouseInputEnabled(mainAlpha > 0.05)
    end

    if IsValid(self.TeamSelectPanel) then
      self.TeamSelectPanel:SetAlpha(math.floor(255 * teamAlpha))
      self.TeamSelectPanel:SetMouseInputEnabled(teamAlpha > 0.05)
      self.TeamSelectPanel:SetVisible(teamAlpha > 0.01)
    end
  end

  EnableMenuScene()
end

SCPUnity = SCPUnity or {}

function SCPUnity.UpdateMenuMusicVolume(volume)
  UpdateMenuMusicVolume(volume)
end

function SCPUnity.OpenMainMenu(fadeIn, preserveMusic)
  if SCPUnity and SCPUnity.IntroFinished == false then
    return
  end

  BuildMenu(fadeIn)

  if preserveMusic and menuSound then
    UpdateMenuMusicVolume(GetMenuMusicVolume())
  else
    StartMenuSound()
  end

  gui.EnableScreenClicker(true)
  SendMenuState(true)
end

function SCPUnity.CloseMainMenu()
  if IsValid(menuPanel) then
    menuPanel:Remove()
  end

  gui.EnableScreenClicker(false)
  StopMenuSound()
  DisableMenuScene()
  SendMenuState(false)
end

cvars.AddChangeCallback("scp_menu_music", function()
  if IsValid(menuPanel) then
    StartMenuSound()
  end
end, "SCPUnityMenuMusicSelect")

hook.Add("SCPUnityIntroFinished", "SCPUnityOpenMainMenuAfterIntro", function()
  SCPUnity.OpenMainMenu(true)
end)

hook.Add("ShutDown", "SCPUnityStopMainMenuSound", function()
  SCPUnity.CloseMainMenu()
end)