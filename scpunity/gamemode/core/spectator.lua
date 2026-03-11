SCPUnity = SCPUnity or {}
SCPUnity.SpectatorState = SCPUnity.SpectatorState or {}

function SCPUnity.SetSpectatorState(ply, state)
  if not IsValid(ply) then
    return
  end

  SCPUnity.SpectatorState[ply] = state

  if state then
    if SCPUnity.MenuState then
      SCPUnity.MenuState[ply] = false
    end
    if ply:Alive() then
      ply:KillSilent()
    end
    ply:Spawn()
    ply:StripWeapons()
    ply:SetNoDraw(true)
    ply:SetNotSolid(true)
    ply:SetNoTarget(true)
    ply:GodEnable()
    ply:Freeze(false)
    ply:SetMoveType(MOVETYPE_NOCLIP)
    ply:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
    ply:DrawViewModel(false)
    ply:DrawWorldModel(false)
    ply:SetModelScale(0, 0)
    ply:DrawShadow(false)
    ply:Spectate(OBS_MODE_ROAMING)
    ply:SetObserverMode(OBS_MODE_ROAMING)
  else
    ply:SetNoDraw(false)
    ply:SetNotSolid(false)
    ply:SetNoTarget(false)
    ply:GodDisable()
    ply:SetCollisionGroup(COLLISION_GROUP_PLAYER)
    ply:SetMoveType(MOVETYPE_WALK)
    ply:DrawViewModel(true)
    ply:DrawWorldModel(true)
    ply:SetModelScale(1, 0)
    ply:DrawShadow(true)
    ply:UnSpectate()

    if not ply:Alive() then
      ply:Spawn()
    end
  end
end
