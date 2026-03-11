hook.Add("PlayerInitialSpawn", "SCPUnityMenuInitialState", function(ply)
  SCPUnity.SetMenuState(ply, true)
end)

hook.Add("PlayerSpawn", "SCPUnityMenuPlayerSpawn", function(ply)
  if SCPUnity.MenuState and SCPUnity.MenuState[ply] then
    SCPUnity.SetMenuState(ply, true)
    return true
  end
end)

hook.Add("PlayerLoadout", "SCPUnityMenuPlayerLoadout", function(ply)
  if SCPUnity.MenuState and SCPUnity.MenuState[ply] then
    return true
  end
end)
