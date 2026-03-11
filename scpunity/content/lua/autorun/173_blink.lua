AddCSLuaFile()

if (SERVER) then
	resource.AddFile( "materials/overlays/scpvignette.vmt" )
	resource.AddFile( "materials/blink/blink.vmt" )
	resource.AddFile( "materials/blink/blink_slider.vmt" )
	resource.AddFile( "materials/blink/blink_slider_background.vmt" )
end

local blinktime = CreateConVar("scp173j_blinktime", "8", {FCVAR_ARCHIVE, FCVAR_NOTIFY, FCVAR_REPLICATED})

local class="drg_scp173jimmy"

if SERVER then

	util.AddNetworkString( "SCPJ_173_LOCALSOUND" )
	util.AddNetworkString( "SCPJ_173_BLINKEFFECT" )
	util.AddNetworkString( "SCPJ_173_HUDEFFECT" )
	util.AddNetworkString( "SCPJ_173_SMOOTHBLINK_SLIDE" )

	local function isblind(b)
		if string.find(b,"headcrab") then return true end
	end

	local shouldrefresh

	hook.Add("Think","SCP-173-BLINKFUNC",function()	
		if not DrGBase then return end
		
		local findclass = ents.FindByClass(class)
		if !IsValid(findclass[1]) then shouldrefresh=true return end

			local nextblink= math.max(blinktime:GetFloat(),0)
			
			if plySCP173BlinkTime==nil or shouldrefresh==true then 
				plySCP173BlinkTime = CurTime()+nextblink 
				shouldrefresh=false 
			end
	
			if plySCP173BlinkTime<=CurTime() then 
				timer.Simple(0,function() 
					if plySCP173BlinkTime>CurTime() then return end
					plySCP173BlinkTime = CurTime()+nextblink

					for _,ent in ipairs(player.GetAll()) do
						if !ent:Alive() then continue end
						if !ent:GetNWBool("Spotted173J") then continue end
						net.Start("SCPJ_173_BLINKEFFECT")
						net.Send(ent)
					end
					
				end) 
			end
			
			local function everyoneblinked(ent)
				for k,v in ipairs(ent:GetHostilesInSight()) do
					if ent:SeeCond(v) then ent:LoseEntity(v) continue end

					if v:IsPlayer() then 
						if (plySCP173BlinkTime and plySCP173BlinkTime>CurTime()) then continue end -- blinking hasn't happened yet
					else
						if (v.SCP173BlinkTime and v.SCP173BlinkTime>CurTime()) then continue end
					end		
					return true
				end	
			return false	
			end	
			
			for _,SCP in ipairs(findclass) do
				if everyoneblinked(SCP) then
					local enemy=SCP:GetEnemy()
					if SCP:IsPossessed() then enemy=SCP:GetClosestEnemy() end 
					if !SCP:IsPossessor(enemy) and !SCP:SeeCond(enemy) and IsValid(enemy) then
						hook.Run("SCPJ_173.OnBlink", SCP,enemy )					
					end	
				end
			end	

			for _,ent in ipairs(ents.GetAll()) do
				if !( ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot() ) then continue end
				if ent:GetClass()==class then continue end
				if !ent:GetNWBool("Spotted173J") then continue end
				
				if ent:IsPlayer() then

					net.Start("SCPJ_173_SMOOTHBLINK_SLIDE")
						net.WriteFloat( (plySCP173BlinkTime) )
					net.Send(ent)
					
					ent:SetNWFloat( "BlinkTime173", plySCP173BlinkTime )

				else
				
					local nextblink= math.max(blinktime:GetFloat()+math.random(-1,1),0)

						if ent.SCP173BlinkTime==nil then
							if (ent.IsDrGNextbot==true and ent:IsBlind()) or isblind(ent:GetClass()) then 
								ent.SCP173BlinkTime=0 
							else 
								ent.SCP173BlinkTime = CurTime()+nextblink
							end
						end

					ent:SetNWFloat( "BlinkTime173", ent.SCP173BlinkTime )

					if ent.SCP173BlinkTime<=CurTime() then 
						ent.SCP173BlinkTime = CurTime()+nextblink 
					end

				end
					
			end
			
	end)
	
	hook.Add( "PlayerDeath", "SCP-173-REMOVEHEARTBEAT", function( victim, inflictor, attacker )
		if victim.Heartbeat173!=nil then   
			victim.Heartbeat173:Stop()
			victim.Heartbeat173=nil
		end
	end )
	
	hook.Add("SCPJ_173.OnBlink","DEFAULT_SCP-173_BLINKFUNC",function(self,ent)
		if self:SeeCond(ent) or !self:Visible(ent) then return end
		
		if self:IsLookedAt(false) then return end
		
		local angle = (ent:GetPos() - self:GetPos()):Angle().y
		self.SetAngle = Angle(0,angle,0) 
		
			local speed=GetConVar("drgbase_multiplier_speed"):GetFloat()
			local divfactor=50
			if speed<1 then divfactor=divfactor*speed end
			local lerpamount=(math.Rand(0.65,0.75)+((speed-1)/divfactor))
		
			local newpos = self:GetPos():DistToSqr(ent:GetPos())>300^2 and LerpVector(lerpamount,self:GetPos(),ent:GetPos()) or ent:GetPos()+ent:GetForward()*40
		
			for k,ent in ipairs(ents.FindAlongRay(self:GetPos(),newpos,self:OBBMins(),self:OBBMaxs())) do
				if ent:GetClass()=="prop_door_rotating" then 
					local name = self:GetName()
					ent:Fire("OpenAwayFrom",name) 
				end
				if ent:GetClass()=="func_door" then ent:Fire("Open") end
				--if (ent:IsPlayer() or ent:IsNPC() or ent:IsNextBot()) then self:AttackFunc(ent) end
			end	
		
			if navmesh.IsLoaded() then	
				local navarea = navmesh.GetNearestNavArea( newpos )
				if IsValid(navarea) then
					self:SetPos(  navarea:GetClosestPointOnArea( newpos ) )
				else
					self:SafeSetPos(newpos)
				end
			else
				self:SetPos(newpos)
			end
		
			self:Timer(0,function()
				if !IsValid(ent) then return end
				self:AttackFunc(ent)
			end)
		
			self:Timer(0.1,function()
				if !IsValid(ent) then return end
				if ent:IsPlayer() and ent:Alive() then 
					if self:GetPos():DistToSqr(ent:GetPos())<(150^2) then
					--	if ent.NextScare173 and ent.NextScare173>0 then ent.NextScare173=ent.NextScare173-1 return end
						net.Start("SCPJ_173_LOCALSOUND") 
							net.WriteString("173sounds/173_scare2.wav")
						net.Send(ent)
					--	ent.NextScare173=2
					end
				end
			end)
		
	end)
	
	
end

if CLIENT then

	local hud = CreateClientConVar("scp173j_hud", "1", true)
	local vignette = CreateClientConVar("scp173j_vignette", "1", true)

	hook.Add("Think", "SCP173-SCRAPESOUND", function()
		if not DrGBase then return end
		
		if #ents.FindByClass(class)==0 or (GetConVar("ai_disabled"):GetInt()==1 or GetConVar("ai_ignoreplayers"):GetInt()==1) then
			if LocalPlayer().Heartbeat173!=nil then  
				LocalPlayer().Heartbeat173:Stop()
				LocalPlayer().Heartbeat173=nil
			end
			if LocalPlayer().Scrape173!=nil then   
				LocalPlayer().Scrape173:Stop()
				LocalPlayer().Scrape173=nil -- lets it reload the sound if there is another 173 still valid 
			end
		return 
		end

		local function GetDistanceSelfEntity()
			local closest = ents.FindByClass(class)[1]:GetPos()
			
			for k,v in ipairs(ents.FindByClass(class)) do

				if v:GetPos():DistToSqr(LocalPlayer():GetPos()) <= closest:DistToSqr(LocalPlayer():GetPos()) then
					closest = v:GetPos()
				end
					
			end
			
			return closest:Distance(LocalPlayer():GetPos())
		end
		
		local function ScrapSoundCreate()
			local Sound = CreateSound(LocalPlayer(), Sound("173sounds/173_linger.wav"))
			Sound:SetSoundLevel( 0 )
			Sound:Play()
			Sound:ChangeVolume( 1,0 )
			return Sound
		end
		
		local dist = GetDistanceSelfEntity()
		
		if LocalPlayer().Scrape173==nil then 
			LocalPlayer().Scrape173 = ScrapSoundCreate()
		else
			LocalPlayer().Scrape173:ChangeVolume( math.Clamp(1-(dist/500)^2,0,1),0 ) -- only reason i did this and not setsoundlevel is because the sound would break going outside the soundlevel distance
		end
	end)


----------------------------------------------------------------------------


	net.Receive( "SCPJ_173_SMOOTHBLINK_SLIDE", function()
		local float = net.ReadFloat()
		LocalPlayer().SCPJ_173_CUR_SMOOTHBLINK = float
	end)
	
	
	net.Receive( "SCPJ_173_LOCALSOUND", function()
		local sound = net.ReadString()
		surface.PlaySound(sound)
	end)
	
	net.Receive( "SCPJ_173_HUDEFFECT", function()
		local bool = net.ReadBool()
		if bool then
		
			local function BlinkHud()
				if hud:GetInt()==0 then return end
			
				local sliderscale = 65
				local xoffset = 720
				local yoffset = 950
				local xscale,yscale = ScrW()/1920,ScrH()/1080
				surface.SetDrawColor( 255, 255, 255, 255)
				
				-- blink icon
				
				surface.SetTexture(surface.GetTextureID("blink/blink"))
				surface.DrawTexturedRect(  (xoffset-40)*xscale, yoffset*yscale, 24*xscale, 24*yscale )
				
				-- blink background slider
				
				surface.SetTexture(surface.GetTextureID("blink/blink_slider_background"))
				surface.DrawTexturedRectUV( (xoffset*xscale), (yoffset*yscale), (8*sliderscale*xscale), (20*yscale), 0.5, 0.5, 1, 1 )
				
				-- blink slider
				
				if LocalPlayer().SCPJ_173_CUR_SMOOTHBLINK != nil then
				
					local cur = LocalPlayer().SCPJ_173_CUR_SMOOTHBLINK-CurTime()
				
					surface.SetTexture(surface.GetTextureID("blink/blink_slider"))
					surface.DrawTexturedRectUV( xoffset*xscale, yoffset*yscale, ((cur/blinktime:GetFloat())*8)*sliderscale*xscale, 20*yscale, 0.5, 0.5, 1, 1 )
				end

			end
			hook.Add("HUDPaint", "SCPJ_173_HUDBLINKBAR", BlinkHud )
		
			local function HudEffect()
				if hud:GetInt()==0 then return end
				if vignette:GetInt()==0 then return end
				local xscale,yscale = ScrW()+1,ScrH()+1
				surface.SetDrawColor( 0, 0, 0, 255)
				surface.SetTexture(surface.GetTextureID("overlays/scpvignette"))
				surface.DrawTexturedRect( -1,-1, xscale, yscale )
			end
			
			hook.Add("RenderScreenspaceEffects", "SCPJ_173_HUDEFFECT", HudEffect )
		else
			hook.Remove("RenderScreenspaceEffects", "SCPJ_173_HUDEFFECT" )
			hook.Remove("HUDPaint", "SCPJ_173_HUDBLINKBAR" )
			if LocalPlayer().Heartbeat173!=nil then   
				LocalPlayer().Heartbeat173:Stop()
				LocalPlayer().Heartbeat173=nil
			end
		end
	end)
	
	
	net.Receive( "SCPJ_173_BLINKEFFECT", function()
		local function Blink()
			surface.SetTexture(surface.GetTextureID("models/debug/debugwhite"))
			surface.SetDrawColor( 0, 0, 0, 255)
			local xscale,yscale = ScrW()+1,ScrH()+1
			surface.DrawRect(-1, -1, xscale, yscale)
		end
		hook.Add("PostDrawHUD", "SCPJ_173_BLINKEFFECT", Blink )
		timer.Simple(0.3,function()
			 hook.Remove("PostDrawHUD", "SCPJ_173_BLINKEFFECT" )
		end)
	end)

end

