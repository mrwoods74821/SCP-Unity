if SERVER then
  include("player_state.lua")
  include("spectator.lua")
  include("../net/menu_state.lua")
  include("../net/spectate.lua")
  include("../hooks/server_player.lua")
  include("../hooks/spectator.lua")
end
