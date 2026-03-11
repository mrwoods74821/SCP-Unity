SWEP.PrintName = "Keycard?"
SWEP.Author = "Космаззззз"
SWEP.Purpose = ""
SWEP.Category = "ARC Area-74"

SWEP.Slot = 3
SWEP.SlotPos = 1
if CLIENT then
    SWEP.WepSelectIcon     = surface.GetTextureID("myproject/warden/keycard/icon_lvl0")
    SWEP.BounceWeaponIcon = false
end

SWEP.Spawnable = true

SWEP.ViewModel = "models/myproject/warden/keycard/c_keycard74.mdl"
SWEP.WorldModel = "models/myproject/warden/keycard/keycard74.mdl"
SWEP.ViewModelFOV = 44
SWEP.UseHands = true

SWEP.Primary.ClipSize = -1
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false
SWEP.Primary.Ammo = "none"

SWEP.Secondary.ClipSize = -1
SWEP.Secondary.DefaultClip = -1
SWEP.Secondary.Automatic = false
SWEP.Secondary.Ammo = "none"
SWEP.HoldType = 'pistol'

SWEP.DrawAmmo = false

SWEP.BoneAttachment = "ValveBiped.Bip01_R_Hand"
SWEP.WorldModelPositionOffset = Vector( 7, -2, -2.7 )
SWEP.WorldModelAngleOffset = Angle( 190, 90, -15 )

SWEP.ShowSkin = 6

function SWEP:Initialize()
	self:SetHoldType("pistol")
	self:SetSkin(self.ShowSkin)
end

function SWEP:Deploy()
	self:SetHoldType("pistol")
	self:SetSkin(self.ShowSkin)
end

function SWEP:PrimaryAttack()
end

function SWEP:SecondaryAttack()
end

function SWEP:Reload()
	self:SendWeaponAnim(ACT_VM_RELOAD)
	self.Owner:ConCommand('-reload')
end

function SWEP:PreDrawViewModel( vm, wep, ply )
	vm:SetSkin(self.ShowSkin)
end

function SWEP:DrawWorldModel()
	if not IsValid( self.Owner ) then
		self:DrawModel()
	else
		if not IsValid( self.WM ) then
			self.WM = ClientsideModel( self.WorldModel )
			self.WM:SetNoDraw( true )
		end

		local boneid = self.Owner:LookupBone( self.BoneAttachment )
		if not boneid then
			return
		end

		local matrix = self.Owner:GetBoneMatrix( boneid )
		if not matrix then
			return
		end

		local newpos, newang = LocalToWorld( self.WorldModelPositionOffset, self.WorldModelAngleOffset, matrix:GetTranslation(), matrix:GetAngles() )

		self.WM:SetPos( newpos )
		self.WM:SetAngles( newang )
		self.WM:SetupBones()
		self.WM:SetSkin(self.ShowSkin)
		--self.WM:SetModelScale(0.8)
		self.WM:DrawModel()
	end
end
