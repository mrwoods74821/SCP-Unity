SCPUnity = SCPUnity or {}
SCPUnity.MenuState = SCPUnity.MenuState or {}

function SCPUnity.SetMenuState(ply, state)
  if not IsValid(ply) then
    return
  end

  SCPUnity.MenuState[ply] = state

  if SCPUnity.SpectatorState and SCPUnity.SpectatorState[ply] then
    return
  end

  if state then
    ply:StripWeapons()
    ply:SetNoDraw(true)
    ply:Freeze(true)
    ply:SetMoveType(MOVETYPE_NONE)
    ply:Spectate(OBS_MODE_ROAMING)
  else
    ply:SetNoDraw(false)
    ply:Freeze(false)
    ply:SetMoveType(MOVETYPE_WALK)
    ply:UnSpectate()

    if not ply:Alive() then
      ply:Spawn()
    end
  end
end
