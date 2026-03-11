local TEAM_PORTRAIT_CLASSD = Material("scpunity/player/teams/classd.png", "smooth")
local TEAM_PORTRAIT_RESEARCH = Material("scpunity/player/teams/researcher.png", "smooth")
local TEAM_PORTRAIT_SECURITY = Material("scpunity/player/teams/security.png", "smooth")
local TEAM_PORTRAIT_SCP = Material("scpunity/player/teams/scp.png", "smooth")
local TEAM_PORTRAIT_MTF = Material("scpunity/player/teams/mtf.png", "smooth")

local BUTTON_PRIMARY_DEFAULT = Material("scpunity/menus/2d/MainMenu_Button_Primary_Default.png", "smooth")
local BUTTON_PRIMARY_HOVER = Material("scpunity/menus/2d/MainMenu_Button_Primary_Hover.png", "smooth")
local BUTTON_PRIMARY_PRESS = Material("scpunity/menus/2d/MainMenu_Button_Primary_Press.png", "smooth")

surface.CreateFont("SCPUnityTeamTitle", {
  font = "Open Sans Semibold",
  size = 36,
  weight = 600,
  antialias = true
})

surface.CreateFont("SCPUnityTeamDescription", {
  font = "Open Sans Light",
  size = 24,
  weight = 300,
  antialias = true
})

surface.CreateFont("SCPUnityTeamCount", {
  font = "Open Sans Semibold",
  size = 26,
  weight = 600,
  antialias = true
})

surface.CreateFont("SCPUnityTeamButton", {
  font = "Open Sans Semibold",
  size = 26,
  weight = 600,
  antialias = true
})

surface.CreateFont("SCPUnityTeamNote", {
  font = "Open Sans Italic",
  size = 22,
  weight = 300,
  antialias = true
})

local TEAM_SELECT_DATA = {
  {
    id = "classd",
    title = "Disposable Class",
    description = "Prisoner workforce assigned to testing and maintenance duties.",
    portrait = TEAM_PORTRAIT_CLASSD
  },
  {
    id = "research",
    title = "Scientific Department",
    description = "Research, contain, and support facility operations.",
    portrait = TEAM_PORTRAIT_RESEARCH
  },
  {
    id = "security",
    title = "Security Department",
    description = "Protect staff, contain threats, and secure the facility.",
    portrait = TEAM_PORTRAIT_SECURITY
  },
  {
    id = "anomaly",
    title = "Anomaly",
    description = "Anomalous entities that have breached containment.",
    portrait = TEAM_PORTRAIT_SCP
  },
  {
    id = "mtf",
    title = "Mobile Task Force",
    description = "Elite response unit for rapid deployment.",
    portrait = TEAM_PORTRAIT_MTF,
    note = "Opting into MTF is for spawn waves only, not a starting team."
  }
}

local function CreateTeamCard(parent, data)
  local panel = vgui.Create("DButton", parent)
  panel:SetText("")
  panel.TeamData = data
  panel:SetPaintBackground(false)
  panel:SetDrawBorder(false)

  function panel:Paint(w, h)
    local material = self.TeamData.portrait
    local matW = material:Width()
    local matH = material:Height()
    local scale = math.min(w / matW, h / matH)
    local drawW = matW * scale
    local drawH = matH * scale
    local drawX = (w - drawW) * 0.5
    local drawY = (h - drawH) * 0.5

    surface.SetMaterial(material)
    surface.SetDrawColor(255, 255, 255, 255)
    surface.DrawTexturedRect(drawX, drawY, drawW, drawH)

    local titleY = h * 0.35
    local descriptionY = h * 0.5

    draw.SimpleText(self.TeamData.title, "SCPUnityTeamTitle", w * 0.5, titleY, Color(245, 245, 245, 255), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    draw.DrawText(self.TeamData.description, "SCPUnityTeamDescription", w * 0.5, descriptionY, Color(230, 230, 230, 255), TEXT_ALIGN_CENTER)
  end

  function panel:DoClick()
    -- Hook up team selection here (console command or net message)
  end

  return panel
end

SCPUnity = SCPUnity or {}

function SCPUnity.CreateTeamSelectPanel(parent)
  local panel = vgui.Create("DPanel", parent)
  panel:SetPaintBackground(false)
  panel:SetAlpha(255)
  panel.CurrentIndex = 1
  panel.TargetIndex = 1
  panel.TransitionStart = nil
  panel.TransitionDuration = 0.35
  panel.TransitionDir = 1

  panel.JoinButton = vgui.Create("DButton", panel)
  panel.JoinButton:SetText("")

  function panel.JoinButton:DoClick()
    -- Hook up team selection here (console command or net message)
  end

  function panel.JoinButton:Paint(w, h)
    local parentAlpha = 255
    local parentPanel = self:GetParent()
    if parentPanel then
      parentAlpha = math.Clamp(parentPanel:GetAlpha() or 255, 0, 255)
    end

    local hovered = self:IsHovered()
    local pressed = self:IsDown()
    local material = BUTTON_PRIMARY_DEFAULT
    if pressed then
      material = BUTTON_PRIMARY_PRESS
    elseif hovered then
      material = BUTTON_PRIMARY_HOVER
    end

    surface.SetMaterial(material)
    surface.SetDrawColor(255, 255, 255, parentAlpha)
    surface.DrawTexturedRect(0, 0, w, h)

    draw.SimpleText("JOIN TEAM", "SCPUnityTeamButton", w * 0.5, h * 0.5, Color(245, 245, 245, parentAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
  end

  local function NormalizeIndex(index)
    if index < 1 then
      return #TEAM_SELECT_DATA
    end

    if index > #TEAM_SELECT_DATA then
      return 1
    end

    return index
  end

  function panel:StartTransition(direction)
    if self.TransitionStart then
      return
    end

    self.TransitionDir = direction
    self.TargetIndex = NormalizeIndex(self.CurrentIndex + direction)
    self.TransitionStart = CurTime()
  end

  function panel:OnMouseWheeled(delta)
    if delta > 0 then
      self:StartTransition(-1)
      return true
    end

    if delta < 0 then
      self:StartTransition(1)
      return true
    end
  end

  function panel:PerformLayout(w, h)
    if IsValid(self.JoinButton) then
      local buttonW = w * 0.14
      local buttonH = buttonW * (BUTTON_PRIMARY_DEFAULT:Height() / BUTTON_PRIMARY_DEFAULT:Width())
      self.JoinButton:SetSize(buttonW, buttonH)
      self.JoinButton:SetPos(w * 0.5 - buttonW * 0.5, h * 0.84 - buttonH * 0.5)
    end
  end

  local function DrawShadowedText(text, font, x, y, color, alignX, alignY)
    local shadow = Color(0, 0, 0, math.min(color.a, 200))
    draw.SimpleText(text, font, x + 2, y + 2, shadow, alignX, alignY)
    draw.SimpleText(text, font, x, y, color, alignX, alignY)
  end

  local function DrawShadowedTextBlock(text, font, x, y, color, alignX)
    local shadow = Color(0, 0, 0, math.min(color.a, 200))
    draw.DrawText(text, font, x + 2, y + 2, shadow, alignX)
    draw.DrawText(text, font, x, y, color, alignX)
  end

  local function DrawTeam(data, x, y, w, h, alpha, scaleFactor)
    local scaledW = w * scaleFactor
    local scaledH = h * scaleFactor
    local baseX = x + (w - scaledW) * 0.5
    local baseY = y + (h - scaledH) * 0.5

    local material = data.portrait
    local matW = material:Width()
    local matH = material:Height()
    local scale = math.min(scaledW / matW, scaledH / matH)
    local drawW = matW * scale
    local drawH = matH * scale
    local drawX = baseX + (scaledW - drawW) * 0.5
    local drawY = baseY + (scaledH - drawH) * 0.5

    surface.SetMaterial(material)
    surface.SetDrawColor(255, 255, 255, alpha)
    surface.DrawTexturedRect(drawX, drawY, drawW, drawH)

    local titleY = baseY + scaledH * 0.72
    local descriptionY = baseY + scaledH * 0.74
    local countY = baseY + scaledH * 0.84

    DrawShadowedText(data.title, "SCPUnityTeamTitle", baseX + scaledW * 0.5, titleY, Color(245, 245, 245, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)
    DrawShadowedTextBlock(data.description, "SCPUnityTeamDescription", baseX + scaledW * 0.5, descriptionY, Color(230, 230, 230, alpha), TEXT_ALIGN_CENTER)
    DrawShadowedText("0/10", "SCPUnityTeamCount", baseX + scaledW * 0.5, countY, Color(245, 245, 245, alpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

  end

  function panel:Paint(w, h)
    local panelAlpha = math.Clamp(self:GetAlpha() or 255, 0, 255)
    local cardW = w * 0.8
    local cardH = h * 0.6
    local baseX = (w - cardW) * 0.5
    local baseY = (h - cardH) * 0.5

    if self.TransitionStart then
      local progress = math.Clamp((CurTime() - self.TransitionStart) / self.TransitionDuration, 0, 1)
      local eased = math.ease.InOutQuad(progress)
      local slideDistance = w * 0.6
      local offset = slideDistance * eased * self.TransitionDir
      local alpha = math.floor(panelAlpha * (1 - eased))
      local nextAlpha = math.floor(panelAlpha * eased)
      local scaleOut = 1 - eased * 0.08
      local scaleIn = 0.92 + eased * 0.08

      DrawTeam(TEAM_SELECT_DATA[self.CurrentIndex], baseX - offset, baseY, cardW, cardH, alpha, scaleOut)
      DrawTeam(TEAM_SELECT_DATA[self.TargetIndex], baseX + (slideDistance * self.TransitionDir - offset), baseY, cardW, cardH, nextAlpha, scaleIn)

      if progress >= 1 then
        self.CurrentIndex = self.TargetIndex
        self.TransitionStart = nil
      end
    else
      DrawTeam(TEAM_SELECT_DATA[self.CurrentIndex], baseX, baseY, cardW, cardH, panelAlpha, 1)
    end

    local baseNoteY = h * 0.94
    DrawShadowedText("Team selection applies to the next round, not the current one.", "SCPUnityTeamNote", w * 0.5, baseNoteY, Color(220, 220, 220, panelAlpha), TEXT_ALIGN_CENTER, TEXT_ALIGN_CENTER)

    local teamNote = TEAM_SELECT_DATA[self.CurrentIndex].note
    if teamNote then
      DrawShadowedTextBlock(teamNote, "SCPUnityTeamNote", w * 0.5, baseNoteY + 28, Color(220, 220, 220, panelAlpha), TEXT_ALIGN_CENTER)
    end
  end

  return panel
end
