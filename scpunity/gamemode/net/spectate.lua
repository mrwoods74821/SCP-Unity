util.AddNetworkString("SCPUnitySpectate")

net.Receive("SCPUnitySpectate", function(_, ply)
  local state = net.ReadBool()
  SCPUnity.SetSpectatorState(ply, state)
end)