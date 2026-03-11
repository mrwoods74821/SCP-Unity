SCPUnity = SCPUnity or {}
SCPUnity.IntroActive = false
SCPUnity.IntroFinished = false

local introState = {
  active = false,
  finished = false,
  startTime = 0,
  fadeIn = 1.0,
  hold = 5.0,
  fadeOut = 1.0,
  gap = 2.0,
  skipDelay = 0.75
}

local logoLarge = Material("scpunity/menus/AERIE-LOGO-CYAN.png", "smooth")
local logoSmall = Material("scpunity/menus/LogosSmall.png", "smooth")

local function StartIntro()
  introState.active = true
  introState.finished = false
  introState.startTime = CurTime()
  SCPUnity.IntroActive = true
  SCPUnity.IntroFinished = false

  if SCPUnity.CloseMainMenu then
    SCPUnity.CloseMainMenu()
  end
end

local function SkipIntro()
  if not introState.active or introState.finished then
    return
  end

  introState.active = false
  introState.finished = true
  SCPUnity.IntroActive = false
  SCPUnity.IntroFinished = true
  hook.Remove("HUDPaint", "SCPUnityIntroHUD")
  hook.Remove("Think", "SCPUnityIntroSkip")
  hook.Run("SCPUnityIntroFinished")
end

local function IsAnyKeyDown()
  local keyFirst = KEY_FIRST or 0
  local keyLast = KEY_LAST or 159

  for key = keyFirst, keyLast do
    if input.IsKeyDown(key) then
      return true
    end
  end

  return false
end

local function EnsureIntroStarted()
  if introState.active or introState.finished then
    return
  end

  StartIntro()
end

hook.Add("InitPostEntity", "SCPUnityIntroStart", function()
  EnsureIntroStarted()
end)

timer.Simple(0, EnsureIntroStarted)

hook.Add("Think", "SCPUnityIntroSkip", function()
  if not introState.active then
    return
  end

  if CurTime() - introState.startTime < introState.skipDelay then
    return
  end

  if IsAnyKeyDown()
    or input.IsMouseDown(MOUSE_LEFT)
    or input.IsMouseDown(MOUSE_RIGHT)
    or input.IsMouseDown(MOUSE_MIDDLE) then
    SkipIntro()
  end
end)

hook.Add("HUDPaint", "SCPUnityIntroHUD", function()
  if not introState.active then
    return
  end

  local now = CurTime()
  local elapsed = now - introState.startTime

  local fadeIn = introState.fadeIn
  local hold = introState.hold
  local fadeOut = introState.fadeOut
  local gap = introState.gap

  local logoDuration = fadeIn + hold + fadeOut
  local secondStart = logoDuration + gap
  local totalDuration = secondStart + logoDuration

  surface.SetDrawColor(0, 0, 0, 255)
  surface.DrawRect(0, 0, ScrW(), ScrH())

  local function DrawLogo(mat, t)
    if t < 0 or t > logoDuration then
      return
    end

    local alpha = 0
    if t <= fadeIn then
      alpha = t / fadeIn
    elseif t <= fadeIn + hold then
      alpha = 1
    elseif t <= logoDuration then
      alpha = 1 - ((t - fadeIn - hold) / fadeOut)
    end

    local scale = 1

    local width = mat:Width()
    local height = mat:Height()
    local fitScale = math.min(ScrW() * 0.7 / width, ScrH() * 0.7 / height, 1)
    local sizeW = width * fitScale * scale
    local sizeH = height * fitScale * scale
    local x = (ScrW() - sizeW) * 0.5
    local y = (ScrH() - sizeH) * 0.5

    surface.SetMaterial(mat)
    surface.SetDrawColor(255, 255, 255, math.floor(alpha * 255))
    surface.DrawTexturedRect(x, y, sizeW, sizeH)
  end

  if elapsed <= logoDuration then
    DrawLogo(logoLarge, elapsed)
  elseif elapsed >= secondStart and elapsed <= totalDuration then
    DrawLogo(logoSmall, elapsed - secondStart)
  end

  if elapsed > totalDuration then
    SkipIntro()
  end
end)
