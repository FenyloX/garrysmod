SWEP.PrintName = "My Weapon"
SWEP.Author = "FenyloX"
SWEP.Instructions = "A basic gun"

SWEP.Spawnable = true 
SWEP.AdminOnly = false 

SWEP.Primary.ClipSize = -1  -- -1 = infinite
SWEP.Primary.DefaultClip = -1
SWEP.Primary.Automatic = false 
SWEP.Primary.Ammo = "Pistol"

SWEP.Weight = 5
SWEP.AutoSwitchTo = false 
SWEP.AutoSwitchFrom = false 

SWEP.Slot = 2
SWEP.SlotPos = 2
SWEP.DrawAmmo = true 
SWEP.DrawCrosshair = true 

SWEP.ViewModel = "models/weapons/c_pistol.mdl"
SWEP.WorldModel = "models/weapons/w_pistol.mdl"

SWEP.UseHands = true 

SWEP.Primary.Sound = Sound("fart/fart.mp3")

function SWEP:PrimaryAttack()
    self:SetNextPrimaryFire(CurTime() + 0.1)
    if SERVER then
        local owner = self:GetOwner()
        if not IsValid(owner) then return end

        local forward = owner:GetAimVector()
        local spawnPos = owner:GetShootPos() + forward * 20

        -- Create a physics-based pigeon projectile
        local pigeon = ents.Create("prop_physics")
        if not IsValid(pigeon) then return end

        pigeon:SetModel("models/pigeon.mdl")
        pigeon:SetPos(spawnPos)
        pigeon:SetAngles(owner:EyeAngles())
        pigeon:Spawn()
        pigeon:Activate()
        pigeon:SetCollisionGroup(COLLISION_GROUP_DEBRIS)

        -- Launch it forward
        local phys = pigeon:GetPhysicsObject()
        if IsValid(phys) then
            phys:SetVelocity(forward * 1200)
            phys:AddAngleVelocity(VectorRand() * 100)
        end

        -- Damage on collision
        pigeon:AddCallback("PhysicsCollide", function(ent, data)
            local hitEnt = data.HitEntity
            if IsValid(hitEnt) and hitEnt ~= owner then
                local dmg = DamageInfo()
                dmg:SetDamage(25)
                dmg:SetAttacker(owner)
                dmg:SetInflictor(self)
                dmg:SetDamageType(DMG_CLUB) -- or DMG_SLASH, DMG_GENERIC, etc.
                dmg:SetDamageForce(data.OurOldVelocity:GetNormalized() * 500)
                dmg:SetDamagePosition(data.HitPos)
                hitEnt:TakeDamageInfo(dmg)
            end

            -- Optional: sound and cleanup
            ent:EmitSound("physics/flesh/flesh_squishy_impact_hard1.wav")
            ent:Remove() -- remove pigeon after hit
        end)
    end
    --self:ShootBullet(10, 1, 0,01) -- damage, amount of bullets per shot, bullet spread
    self:EmitSound(self.Primary.Sound)
    
end

function SWEP:SecondaryAttack()

end