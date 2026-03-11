hook.Add("PlayerBindPress", "SCPUnityBlockEscMenu", function(_, bind, pressed)
  if pressed and bind == "gameui_activate" then
    return true
  end
end)

hook.Add("Think", "SCPUnityHideGameUI", function()
  if gui.IsGameUIVisible() then
    gui.HideGameUI()
  end
end)

hook.Add("OnPauseMenuShow", "SCPUnitySuppressPauseMenu", function()
  if SCPUnity then
    if not SCPUnity.IntroFinished then
      return false
    end

    local menuPanel = SCPUnity.MenuPanel
    if IsValid(menuPanel) then
      if menuPanel.SetView and (menuPanel.View == "teams" or menuPanel.TargetView == "teams") then
        menuPanel:SetView("main")
      end

      return false
    end

    if SCPUnity.OpenMainMenu then
      SCPUnity.OpenMainMenu(false, true)
    end
  end

  return false
end)
