if not DrGBase then return end
ENT.Base = "drgbase_nextbot"

-- Basic Info --
ENT.PrintName = "SCP-173"
ENT.Category = "SCP-173 Unity Nextbot"
ENT.Models = {"models/psycedelicum/scp/scp173/scp173.mdl"}
ENT.ModelScale = 1
ENT.RagdollOnDeath = true
ENT.IsDrGEntity = true
ENT.IsDrGNextbot = true

 --[[ -- Kill Icon 
ENT.Killicon = {
	icon = "effects/killicons/drg_scp173jimmy",
	color = Color(255, 25, 25, 155)
}
--]] --

-- Sounds --
ENT.OnDamageSounds = {}
ENT.OnDeathSounds = {}
ENT.OnIdleSounds = {}

-- Stats --
ENT.SpawnHealth = 80000
ENT.HealthRegen = 1

-- AI --
ENT.Omniscient = false
ENT.RangeAttackRange = -1
ENT.MeleeAttackRange = 40
ENT.ReachEnemyRange = 40
ENT.AvoidEnemyRange = -1

-- Relationships --
ENT.Factions = {"FACTION_SCP173"}

-- Movements/animations --
--ENT.ClimbLedges = true
ENT.Acceleration = 10000
ENT.Deceleration = 3000000
ENT.WalkSpeed = 400
ENT.RunSpeed = 6000
ENT.WalkAnimation = ""
ENT.WalkAnimRate = 1
ENT.RunAnimation = ""
ENT.RunAnimRate = 1
ENT.IdleAnimation = ""
ENT.IdleAnimRate = 1
ENT.JumpAnimation = ""
ENT.JumpAnimRate = 1

-- Detection --
ENT.EyeBone = "head"
ENT.EyeOffset = Vector(2, 0, 35)
ENT.EyeAngle = Angle(0, 0, 0)

-- Possession --
ENT.PossessionPrompt = true
ENT.PossessionEnabled = true 
ENT.PossessionMovement = POSSESSION_MOVE_1DIR

ENT.PossessionViews = {

  {
    offset = Vector(0,30,20),
    distance = 100
  },
  {
    offset = Vector(5,0,5),
    distance = 0,
    eyepos = true
  }
}

if SERVER then
	
	function ENT:PossessionThink()
		if self:IsLookedAt() then self:SetSpeed(0) self:SetAngles(self.SetAngle) return end
		if self.SetAngle!=self:GetAngles() then self.SetAngle=self:GetAngles() end
		self:OnChaseEnemy() 
		
	end
	
end	

ENT.PossessionBinds = {
	[IN_ATTACK] = {{
		coroutine = true,
		onkeydown = function(self)
			if self:IsLookedAt() then return end
			
			local closest = self:GetClosestEnemy()
			if not IsValid(closest) then return end
			if !self:Visible(closest) then return end
			self:AttackFunc(closest)
		end
	}},
	[IN_JUMP] = {{
		coroutine = true,
		onkeydown = function(self)
			if self:IsLookedAt() then return end
			
			self:Jump(100)
		end	
	}}
}


local DoorClasses = {
	["prop_door_rotating"] = true,
	["func_door"] = true,
	["func_door_rotating"] = true
}
local function IsDoor(ent)
	if !IsValid(ent) then return false end
	return DoorClasses[ent:GetClass()] or false
end

if SERVER then

			
	local maplist = {
		["gm_site19"]=true,
		["rp_arcarea74_v1et"]=true
	}
	
	local function ignore(class)
		if string.find(class,"turret") then return true end
		if string.find(class,"camera") then return true end
		if class=="npc_cscanner" then return true end
		if class=="npc_manhack" then return true end
	end
	
	function ENT:SeeCond(ent) -- if true then we don't want to run
		if not IsValid(ent) then return true end
		if self:IsAIDisabled() then return true end
		if self:IsIgnored(ent) then return true end
		if ignore(ent:GetClass()) then self:SetIgnored(ent,true) return true end
		if ( ent:GetModel()==self:GetModel() ) then return true end
		if self:IsAlly(ent) then return true end
		return false
	end

	function ENT:ShouldBroadcast(ent) 
		local class="drg_scp173jimmy"
		
		for k,v in pairs(ents.FindByClass(class)) do
			if self==v then continue end
			if v:HasSpotted(ent) then return false end
		end	
		return true
	end

	function ENT:IsLookedAt(bool)
		if bool==nil then bool=true end
	
		for k,v in ipairs(self:GetHostilesInSight()) do
			if self:SeeCond(v) then continue end

			if v:IsPlayer() then 
				if (plySCP173BlinkTime and plySCP173BlinkTime<=CurTime()) then continue end
			else
				if (v.SCP173BlinkTime and v.SCP173BlinkTime<=CurTime()) then continue end
			end

			local diff = self:EyePos() - v:EyePos()	
			local eyeang=v:EyeAngles():Forward()
			
			if (eyeang:Dot(diff)/diff:Length() >= 0.2 ) then self:SetSpeed(0) return true end

			if !self:IsInSight(v) then self:SetSpeed(0) return true end -- we want this to return true when we are NOT in sight
			
			local tr = util.TraceLine( {start = self:GetPos()+self:OBBCenter(),endpos = v:GetPos()+v:OBBCenter(),filter=self} ).Entity
			if (tr!=v) and bool then self:SetSpeed(0) return true end
			
		end
		
		return false
	end

	function ENT:AttackFunc(ent)
		if !IsValid(ent) or !IsValid(self) then return end
		if self:SeeCond(ent) then return end
		if self:GetPos():DistToSqr(ent:GetPos())>( (self.MeleeAttackRange*1.25)^2) then return end
		
		if self:GetCooldown("NextKill") > 0 then return end
		self:SetCooldown("NextKill", 0.25)
		self:SetSpeed(0)

		local angle = (ent:GetPos() - self:GetPos()):Angle().y
		self.SetAngle = Angle(0,angle,0)
		
		self:PlaySequence("Idle_Revolver",4) -- yup
		ent:EmitSound( "173sounds/173_snap"..math.random(1,3)..".wav" )	
		
		if ent:LookupBone("ValveBiped.Bip01_Head1")!= nil then
			ent:ManipulateBoneAngles( ent:LookupBone("ValveBiped.Bip01_Head1"), Angle(180,180,0) )
			ParticleEffect( "blood_impact_red_01", ent:GetBonePosition(ent:LookupBone("ValveBiped.Bip01_Head1")), Angle( 0, 0, 0 ) )
		end

		self:Timer(0.1,function()
			if !IsValid(ent) then return end
			
			local dmg = DamageInfo() 
			dmg:SetAttacker(self) 
			dmg:SetDamage( 4000 )
			dmg:SetDamageForce(Vector(10,math.random(0,1)==1 and 5000 or -5000,100))
			dmg:SetDamageType( DMG_GENERIC ) 
			dmg:SetReportedPosition(self:GetPos())

			--self:PushEntity(ent, Vector(10,0,100))

			ent:TakeDamageInfo( dmg )
			
			if ent:Health()>0 then return end

			if ent:LookupBone("ValveBiped.Bip01_Head1")!= nil then
				ent:ManipulateBoneAngles( ent:LookupBone("ValveBiped.Bip01_Head1"), Angle(0,0,0) )
			end		

			self:SetSkin( math.random(0,self:SkinCount()-1) )	
					
			if ent:IsPlayer() then
				ent:ViewPunch( Angle(0,-180,0) )
				net.Start("SCPJ_173_LOCALSOUND") 
					net.WriteString("173sounds/173_kill.wav")
				net.Send(ent)
			end
			
		end)
		
	end	
	
	-----------------------------------------------------------------------------  
	-----------------------------------------------------------------------------  
	-----------------------------------------------------------------------------  
	  
  -- Init/Think --
	function ENT:CustomInitialize()
		self:SetDefaultRelationship(D_HT)
		
		self:SetBloodColor(-1)
		self:SetModelRelationship(self:GetModel(), D_LI, 1)

		self:SetSightFOV(360)
		self:SetSightRange(100000)
		self:SetSpotDuration(1.1)

	--	self:SetFOV(self:GetSightFOV())
	--	self:SetMaxVisionRange(self:GetSightRange())

		self.LastPos = self:GetPos()
		self.SetAngle = Angle(0,math.random(0,359),0)
		self.LastUpdate=CurTime()
		
		if GetConVar("drgbase_ai_sight"):GetInt()==0 then GetConVar("drgbase_ai_sight"):SetInt(1) end

	end
	
	function ENT:SpawnedBy(ply) 
		local angle = (ply:GetPos() - self:GetPos()):Angle().y
		self.SetAngle= Angle(0,angle,0)
	end
	
	function ENT:UpdateAI()

		self:UpdateEnemy()	
		self:UpdateHostilesSight()	
	end
	
	function ENT:OnMeleeAttack(enemy)
		self:AttackFunc(enemy)
	end
	
	function ENT:OnIdle()
		self:Wait(math.random(40, 80))
		if !navmesh.IsLoaded() then return end
		if self:HasEnemy() then return end
		if self:IsPossessed() then return end
		if self:IsLookedAt() then return end
		self:SafeSetPos(self:RandomPos(5000))
	end
	
	function ENT:HandleEnemy()
		if self:IsLookedAt() then return end
		local enemy = self:GetEnemy()
		local relationship = self:GetRelationship(enemy)
				
		if !self:IsPossessed() then 
			local angle = (enemy:GetPos() - self:GetPos()):Angle().y
			self.SetAngle = Angle(0,angle,0) 
		end	
		
		if relationship == D_HT then
		  local visible = self:Visible(enemy)
		  if not self:IsInRange(enemy, self.ReachEnemyRange) or not visible then
			if self:OnChaseEnemy(enemy:GetPos()-(enemy:GetForward()*self.ReachEnemyRange)) ~= true then
			  if self:FollowPath(enemy:GetPos()-(enemy:GetForward()*self.ReachEnemyRange)) == "unreachable" then
				self:OnEnemyUnreachable(enemy)
			  end
			end
		  elseif self:OnIdleEnemy(enemy) ~= true then self:FaceTowards(enemy) end
		  if IsValid(enemy) and self:Visible(enemy) then self:AttackEntity(enemy) end
		elseif relationship == D_LI then self:OnAllyEnemy(enemy)
		elseif relationship == D_NU then self:OnNeutralEnemy(enemy) end
	end
	
	function ENT:OnChaseEnemy() 
		for k,ent in ipairs(ents.FindInSphere(self:LocalToWorld(Vector(0,0,25)), 30)) do 	
			if IsDoor(ent) then
				if ent:GetClass()=="prop_door_rotating" then 
					local name = self:GetName()
					ent:Fire("OpenAwayFrom",name) 
				end
				if ent:GetClass()=="func_door" then 
				
				ent:Fire("Open") end
			end
		end
	end
	
	function ENT:CustomThink()

		if !self:IsPossessed() then self:SetAngles(self.SetAngle) end

		if self:GetCooldown("ScrapeSound")<=0 and self:IsMoving() then
			self:EmitSound( "173sounds/173_scrape"..math.random(1,6)..".wav" )	
			self:SetCooldown("ScrapeSound", 0.4)
		end	
	
	end
	
end


function ENT:OnSpotted(ent) 
if !( ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() ) then return end

	if SERVER then 
		if self:IsPossessor(ent) then return end
		if ent:IsPlayer() and ent:GetNWBool("Spotted173J")==false then	
		
			net.Start("SCPJ_173_LOCALSOUND") 
			net.WriteString("173sounds/173_scare1.wav")
			net.Send(ent)
			
			if self:ShouldBroadcast(ent) then		
				net.Start("SCPJ_173_HUDEFFECT") 
				net.WriteBool(true) 
				net.Send(ent)	
			end
			
		end
		
		ent:SetNWBool("Spotted173J",true)
	end	
	if CLIENT then
		if self:IsPossessedByLocalPlayer() then return end
	
		local function HeartbeatCreate(t)
			local Sound = CreateSound(ent, Sound("173sounds/173_heartbeat.wav"))
			Sound:SetSoundLevel( 0 )
			Sound:Play()
			Sound:ChangeVolume( 0,0 )
			self:Timer(t,function()
				if Sound==nil then return end
				Sound:ChangeVolume( 1,0 )
			end)
			return Sound
		end

		if ent.Heartbeat173==nil then
			ent.Heartbeat173 = HeartbeatCreate(2.8)
		end	
		
	end
end

function ENT:OnLost(ent)
	if !IsValid(ent) then return end
	
	if SERVER then
		if (self:IsPossessor(ent) or self:SeeCond(ent)) then
			if ent:IsPlayer() then
				net.Start("SCPJ_173_HUDEFFECT") 
				net.WriteBool(false) 
				net.Send(ent)
			end	
				
			ent:SetNWBool("Spotted173J",false)
		return end
	end

	self:Timer(14,function()
		if !IsValid(ent) then return end
		if self:LastTimeSpotted(ent)+14>=CurTime() then return end

		if SERVER then 
		
			if ent:IsPlayer() then				
				if !self:IsPossessor(ent) and !self:SeeCond(ent) then
					net.Start("SCPJ_173_LOCALSOUND") 
					net.WriteString("173sounds/blinkend.wav")
					net.Send(ent)
				end
			end
				
			if self:ShouldBroadcast(ent) or (self:IsPossessor(ent) or self:SeeCond(ent)) then	
				if ent:IsPlayer() then		
					net.Start("SCPJ_173_HUDEFFECT") 
					net.WriteBool(false) 
					net.Send(ent)		
				end	
				ent:SetNWBool("Spotted173J",false)
			end
				
		end	
		
	end)	
end

function ENT:OnRemove()
	if SERVER then
	
		for k,ent in ipairs(ents.GetAll()) do
			if !( ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() ) then continue end
			
			if ent:GetNWBool("Spotted173J")==true then
				if self:ShouldBroadcast(ent) or self:SeeCond(ent) then
					ent:SetNWBool("Spotted173J",false)
				end
			end
			
			if !ent:IsPlayer() then continue end
			
			if self:ShouldBroadcast(ent) then		
				net.Start("SCPJ_173_HUDEFFECT") 
					net.WriteBool(false) 
				net.Send(ent)
			end	
			
		end	
		
	end
end

function ENT:OnPossessed()
	self:Timer(0,function() -- hack	
		local ply=self:GetPossessor()
		if !ply:IsPlayer() then return end
	
		if CLIENT then
			if ply.Heartbeat173!=nil then   
				ply.Heartbeat173:Stop()
				ply.Heartbeat173=nil
			end
		end
		if SERVER then
			self:LoseEntity(ply)
		end
	
	end)
end

function ENT:PossessionHalos() 
if !CLIENT then return end
local t={}

for k,ent in ipairs(player.GetAll()) do
	if ent:GetNWBool("Spotted173J")==true then
		table.insert(t,ent)
	end
end
for k,ent in ipairs(ents.FindByClass("npc_*")) do
	if ent:GetNWBool("Spotted173J")==true then
		table.insert(t,ent)
	end
end

halo.Add( t, Color( 255, 0, 0 ), 1, 1, 1, true, true )
end

function ENT:PossessionRender()
	if !CLIENT then return end

	local tab = {
		[ "$pp_colour_addr" ] = 0,
		[ "$pp_colour_addg" ] = 0,
		[ "$pp_colour_addb" ] = 0,
		[ "$pp_colour_brightness" ] = 0,
		[ "$pp_colour_contrast" ] = 1,
		[ "$pp_colour_colour" ] = 0.2,
		[ "$pp_colour_mulr" ] = 0,
		[ "$pp_colour_mulg" ] = 0,
		[ "$pp_colour_mulb" ] = 0
		}

	DrawColorModify( tab )	
	
	
	for k,ent in ipairs(player.GetAll()) do
	
		if !IsValid(ent) or !ent:Alive() then continue end
		if self:IsPossessor(ent) then continue end
		if !ent:GetNWBool("Spotted173J") then continue end
		
		if ent:GetNWFloat("BlinkTime173",0)==0 then continue end
		if (ent:GetNWFloat("BlinkTime173")-CurTime())<0 then continue end

		local point = ent:GetPos() + ent:OBBCenter() + Vector(0,0,ent:OBBMaxs().z)
		local place2d = point:ToScreen() 
		if ( not place2d.visible ) then continue end

		draw.DrawText( "Next Blink: "..tostring(math.Round(ent:GetNWFloat("BlinkTime173")-CurTime(),2)), "TargetID", place2d.x, place2d.y, color_white, TEXT_ALIGN_CENTER )

	end
	
	
	for k,ent in ipairs(ents.FindByClass("npc_*")) do
	
		if !IsValid(ent) or ent:Health()<=0 then continue end
		if !ent:GetNWBool("Spotted173J") then continue end
		
		if ent:GetNWFloat("BlinkTime173",0)==0 then continue end
		if (ent:GetNWFloat("BlinkTime173")-CurTime())<0 then continue end

		local point = ent:GetPos() + ent:OBBCenter() + Vector(0,0,ent:OBBMaxs().z)
		local place2d = point:ToScreen() 
		if ( not place2d.visible ) then continue end

		draw.DrawText( "Next Blink: "..tostring(math.Round(ent:GetNWFloat("BlinkTime173")-CurTime(),2)), "TargetID", place2d.x, place2d.y, color_white, TEXT_ALIGN_CENTER )

	end
	
end

---- i have to modify these functions in order for the sight detection to work properly with omniscience

if SERVER then

	function ENT:HasSpotted(ent, absolute)
		if not IsValid(ent) then return false end
		if ent == self then return true end
		
		return self._DrGBaseSpotted[ent] or false
	end
		
	function ENT:HasLost(ent, absolute)
		if not IsValid(ent) then return false end
		if ent == self then return false end
		
		return self._DrGBaseSpotted[ent] == false
	end

else

	function ENT:HasSpottedLocalPlayer()
		return self._DrGBaseLocalPlayerAwareness == 1
	end
		
	function ENT:HasLostLocalPlayer()
		return self._DrGBaseLocalPlayerAwareness == 0
	end

end


--[[
function ENT:PossessionRender()
	if !CLIENT then return end

	local xscale,yscale = ScrW()/1920,ScrH()/1080
	
	-- this required way too fucking much to do. I originally planned there to be a bar above npcs/players displaying their next blink time. 
	for _, ent in ipairs(player.GetAll()) do

		if ent:DrG_IsPossessing() then continue end
		if self:GetPos():DistToSqr(ent:GetPos())>650^2 then return end
	
		local min, max = ent:GetCollisionBounds()
		local point = ent:GetPos() + ent:OBBCenter() +Vector(0,0,((min.z+max.z)/2)+10)
		local data2D = point:ToScreen() 

		if ( not data2D.visible ) then continue end

		if (ent.SCPJ_173_CUR_SMOOTHBLINK != nil and ent:GetNWBool("Spotted173J")==true) then
			surface.SetDrawColor( 255, 255, 255, 255)
			surface.SetTexture(surface.GetTextureID("blink/blink_slider_background"))
			surface.DrawTexturedRectUV( data2D.x-(8*15), data2D.y, (8*30*xscale), (15*yscale), 0.5, 0.5, 1, 1 )
			
			surface.SetTexture(surface.GetTextureID("blink/blink_slider"))
			surface.DrawTexturedRectUV( data2D.x-(8*15), data2D.y, (ent.SCPJ_173_CUR_SMOOTHBLINK*30*xscale), (15*yscale), 0.5, 0.5, 1, 1 )
		end		

	end
	
	for _, ent in ipairs(ents.FindByClass("npc_*")) do

		if self:GetPos():DistToSqr(ent:GetPos())>650^2 then return end
	
		local min, max = ent:GetCollisionBounds()
		local point = ent:GetPos() + ent:OBBCenter() +Vector(0,0,((min.z+max.z)/2)+10)
		local data2D = point:ToScreen()
		
		if ( not data2D.visible ) then continue end
	
		if (ent:GetNWFloat("SCPJ_173_NPC_BLINKTIME") != nil and ent:GetNWFloat("SCPJ_173_NPC_BLINKTIME") != 0 and ent:GetNWBool("Spotted173J")==true) then
			surface.SetDrawColor( 255, 255, 255, 255)
			surface.SetTexture(surface.GetTextureID("blink/blink_slider_background"))
			surface.DrawTexturedRectUV( data2D.x-(8*15), data2D.y, (8*30*xscale), (15*yscale), 0.5, 0.5, 1, 1 )
			
			surface.SetTexture(surface.GetTextureID("blink/blink_slider"))
			surface.DrawTexturedRectUV( data2D.x-(8*15), data2D.y, (ent:GetNWFloat("SCPJ_173_NPC_BLINKTIME")*30*xscale), (15*yscale), 0.5, 0.5, 1, 1 )
		end		

	end
	
end
--]]


-- DO NOT TOUCH --
AddCSLuaFile()
DrGBase.AddNextbot(ENT)