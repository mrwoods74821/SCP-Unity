local function IsSpectating(ply)
  return SCPUnity.SpectatorState and SCPUnity.SpectatorState[ply]
end

hook.Add("PlayerSpawn", "SCPUnitySpectatorLockSpawn", function(ply)
  if IsSpectating(ply) then
    SCPUnity.SetSpectatorState(ply, true)
    return true
  end
end)

hook.Add("PlayerLoadout", "SCPUnitySpectatorLoadout", function(ply)
  if IsSpectating(ply) then
    return true
  end
end)

hook.Add("PlayerNoClip", "SCPUnitySpectatorForceNoClip", function(ply)
  if IsSpectating(ply) then
    return false
  end
end)

hook.Add("PlayerUse", "SCPUnitySpectatorBlockUse", function(ply)
  if IsSpectating(ply) then
    return false
  end
end)

hook.Add("PlayerSwitchWeapon", "SCPUnitySpectatorBlockWeaponSwitch", function(ply)
  if IsSpectating(ply) then
    return true
  end
end)

hook.Add("PlayerCanPickupWeapon", "SCPUnitySpectatorBlockWeaponPickup", function(ply)
  if IsSpectating(ply) then
    return false
  end
end)

hook.Add("CanPlayerSuicide", "SCPUnitySpectatorBlockSuicide", function(ply)
  if IsSpectating(ply) then
    return false
  end
end)

hook.Add("EntityTakeDamage", "SCPUnitySpectatorNoDamage", function(target)
  if IsValid(target) and target:IsPlayer() and IsSpectating(target) then
    return true
  end
end)