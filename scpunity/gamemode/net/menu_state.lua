util.AddNetworkString("SCPUnityMenuState")

net.Receive("SCPUnityMenuState", function(_, ply)
  local state = net.ReadBool()
  SCPUnity.SetMenuState(ply, state)
end)