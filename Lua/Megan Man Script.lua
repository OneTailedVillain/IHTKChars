local SECUNIT = 1000 -- alternate version of FRACUNIT to better deal with 0.4

-- Helper function: converts a numeric string into a fixed-point integer.
-- It always checks for a decimal point. If none is found, the value is treated as whole.
local function parseFixed(numstr)
    if string.find(numstr, "%.") then
        -- Split into integer and fractional parts
        local intPart = tonumber(string.match(numstr, "^(.-)%.")) or 0
        local fracPartStr = string.match(numstr, "%.(.*)$") or "0"
        local fracPart = tonumber(fracPartStr) or 0
        local divisor = 10 ^ (#fracPartStr)
        return intPart * SECUNIT + (fracPart * SECUNIT) / divisor
    else
        return tonumber(numstr) * SECUNIT
    end
end

-- Main function: converts a time string (formats like "1.5", "2:30", "9:59:59.99", etc.)
-- into a tic count based on TICRATE.
local function timeToTics(timeStr)
    local totalFixedSeconds = 0
    local parts = {}

    -- Split the string on ':' (supports H:M:S, M:S, or just seconds)
    for part in string.gmatch(timeStr, "[^:]+") do
        table.insert(parts, part)
    end

    if #parts > 1 then
        -- Process seconds (always using parseFixed to check for decimals)
        local secondsFixed = parseFixed(parts[#parts])
        totalFixedSeconds = totalFixedSeconds + secondsFixed

        if #parts >= 2 then
            -- Process minutes: if a dot is found, handle it as a fractional minute; otherwise treat as whole.
            local minutesFixed = parseFixed(parts[#parts - 1])
            totalFixedSeconds = totalFixedSeconds + minutesFixed * 60
        end

        if #parts >= 3 then
            -- Process hours similarly.
            local hoursFixed = parseFixed(parts[#parts - 2])
            totalFixedSeconds = totalFixedSeconds + hoursFixed * 3600
        end
    else
        -- If there's no colon, treat the entire string as seconds.
        totalFixedSeconds = parseFixed(timeStr)
    end

    -- Multiply by TICRATE to convert fixed seconds into tics.
    -- Dividing by SECUNIT reverses the fixed-point multiplication.
    return (totalFixedSeconds * TICRATE) / SECUNIT
end

-- Class representing a Megaman player (type documented in init.lua)
local KombiMM = {}
KombiMM.__index = KombiMM

--- Creates a new KombiMM instance.
--- @param startweapon string|nil Starting weapon (defaults to "buster").
--- @param startinv table<string, boolean>|nil Initial inventory.
--- @param startammo table<string, number>|nil Initial ammo counts.
--- @return megaman_t
function KombiMM.new(startweapon, startinv, startammo, startpips)
    local self = setmetatable({}, KombiMM)
	local initpips = startpips or 0
    self.curpips = initpips > 0 and startpips or 28
    self.maxpips = 28
    self.weapon = startweapon or "buster"
    self.inv = startinv or { buster = true, cutman = true, iceman = true, fireman = true, bombman = true, elecman = true, gutsman = true, metalman = true, airman = true, bubbleman = true, quickman = true, crashman = true, flashman = true, heatman = true, woodman = true }
    self.ammo = startammo or { ["buster"] = 0 }
    self.weapondelay = 0
    self.sliding = false
    return self
end

local function warn(str)
    print("\130WARNING: \128" .. str)
end

local skin    = "bionik"
local fire    = BT_ATTACK
local altfire = BT_FIRENORMAL
local theproj, kombilocalplayer

--- Decrements the current weapon's ammo.
--- @param player table The player object.
local function HL1DecrementAmmo(player)
    local wpn = KMM_WpnStats[player.kombimm.weapon or "buster"]
    if wpn and wpn.primary and wpn.primary.shotcost then
        player.kombimm.ammo[player.kombimm.weapon or "buster"] = player.kombimm.ammo[player.kombimm.weapon or "buster"] - wpn.primary.shotcost
    end
end

---Spawns the projectile for a charged weapon.
---@param player table The player object.
---@param fullcharge boolean Whether the charge was held long enough for full effect.
---@param mystats table The current mode's stats.
local function spawnChargedProjectile(player, fullcharge, mystats)
    local weaponID = player.kombimm.weapon
    local wepstats = KMM_WpnStats[weaponID]
    local projectile = mystats.chargefiremobj or MT_KMM_BUSTERBULL
    kombilocalplayer = player  -- used by HL_InitBullet to associate the projectile with its player

    for i = 1, (mystats.pellets or 1) do
        local origAngle, origAiming = player.mo.angle, player.cmd.aiming << 16
        -- Optionally apply spread if needed.
        if (not mystats.refireusesspread or player.charge) then
            player.mo.angle = player.mo.angle + FixedAngle(FixedMul(P_RandomFixed() - (FRACUNIT/2), (mystats.horizspread or 0) * 2))
            player.aiming  = player.aiming + FixedAngle(FixedMul(P_RandomFixed() - (FRACUNIT/2), (mystats.vertspread or 0) * 2))
        end

        local proj = (player.kombimm.target and player.kombimm.target.valid) and P_SpawnMissile(player.mo, player.kombimm.target, projectile) or P_SpawnPlayerMissile(player.mo, projectile)
        player.mo.angle, player.aiming = origAngle, origAiming

        if proj and proj.valid then
			proj.chargestate = fullcharge
            if mystats.carrymomentum then
                proj.momx = proj.momx + player.mo.momx
                proj.momy = proj.momy + player.mo.momy
                proj.momz = proj.momz + player.mo.momz
            end
        end
    end

    player.kombimm.weapondelay = mystats.firedelay
    HL1DecrementAmmo(player)
end

-- Fallback firing for non-chargeable weapons.
local function DefaultFire(player)
    local weaponID = player.kombimm.weapon
    local wepstats = KMM_WpnStats[weaponID]
	local mystats = wepstats["primary"]
    local projectile = wepstats.shootmobj or MT_KMM_BUSTERBULL
    kombilocalplayer = player
    kombilocalplayer.mode = "primary"

    for i = 1, (mystats.pellets or 1) do
        local origAngle, origAiming = player.mo.angle, player.cmd.aiming << 16
        if (not mystats.refireusesspread or player.refire) then
            player.mo.angle = player.mo.angle + FixedAngle(FixedMul(P_RandomFixed() - (FRACUNIT/2), (mystats.horizspread or 0) * 2))
            player.aiming  = player.aiming + FixedAngle(FixedMul(P_RandomFixed() - (FRACUNIT/2), (mystats.vertspread or 0) * 2))
        end
        theproj = (player.kombimm.target and player.kombimm.target.valid) and P_SpawnMissile(player.mo, player.kombimm.target, projectile) or P_SpawnPlayerMissile(player.mo, projectile)
        player.mo.angle, player.aiming = origAngle, origAiming
        if theproj and theproj.valid and mystats.carrymomentum then
            theproj.momx = theproj.momx + player.mo.momx
            theproj.momy = theproj.momy + player.mo.momy
            theproj.momz = theproj.momz + player.mo.momz
        end
    end

    if theproj and theproj.valid then
        local firesound = mystats.firesound
        player.refire = ($ or 0) + 1
        if firesound then
            local sound_offset = (mystats.firesounds and mystats.firesounds > 1)
                and (P_RandomRange(1, mystats.firesounds) - 1)
                or 0
            S_StartSound(player.mo, firesound + sound_offset)
        end
        player.kombimm.weapondelay = mystats.firedelay
        HL1DecrementAmmo(player)
    end
end

-- Called every tick when the fire button is held/released.
local function ProcessWeaponFire(player, mode)
	if player.kombimm.weapondelay then return end
    local weaponID = player.kombimm.weapon
    local wepstats = KMM_WpnStats[weaponID]
    local mystats  = wepstats and wepstats[mode]
    if not mystats then
        error("Invalid mode '" .. mode .. "' in ProcessWeaponFire")
        return
    end

    if not (player.kombimm.inv and player.kombimm.inv[weaponID]) then
        return
    end

    if (wepstats.energy > 0 or mystats.shotcost > 0)
        and (not player.kombimm.ammo[weaponID]
        or player.kombimm.ammo[weaponID] < mystats.shotcost) then
        return
    end

    -- Check if the weapon is chargeable.
    if mystats.chargeable then
        if (player.cmd.buttons & fire) then
            -- While holding fire, start or continue charging.
            player.charge = (player.charge or 0) + 1

			-- If at the start of a charge, fire weapon normally.
			if player.charge == 1 then
				DefaultFire(player, mystats)
			end

            -- Compute effective charge (offset by firedelay + a fixed delay of 2 tics)
            local charge = player.charge - (2 + mystats.firedelay)
            if charge == mystats.chargedelay then
                S_StartSound(player.mo, sfx_kmmbcs)
            end
            if charge >= (2 + mystats.chargetime) then
                if ((charge - (2 + mystats.chargetime)) % (timeToTics("0.266") - 1)) == 0 then
                    S_StartSound(player.mo, sfx_kmmbcl)
                end
            end

            -- Toggle a visual indicator based on the charge level.
            if charge >= mystats.chargetime then
                player.mo.colorized = ((player.charge / 4) % 2) == 1
            else
                player.mo.colorized = ((player.charge / 2) % 2) == 1
            end
            return  -- Do not fire until the button is released.
        else
            -- On release, if there is an ongoing charge, fire the charged projectile.
			local charge = (player.charge or 0) - (2 + mystats.firedelay)
			player.charge = nil
            if charge > 0 then
                S_StartSound(player.mo, sfx_kmmbcf)
                if charge < mystats.chargetime then
                    spawnChargedProjectile(player, false, mystats)
                else
                    spawnChargedProjectile(player, true, mystats)
                end
                player.mo.colorized = false
            end
            return
        end
    end

    -- For non-chargeable weapons, fall back to the default firing behavior.
	if (player.cmd.buttons & fire) then
		DefaultFire(player, mystats)
	end
end

local function ProcessNoChargeFire(player)
    local weaponID = player.kombimm.weapon
    local wepstats = KMM_WpnStats[weaponID]
    local mystats = wepstats["nocharge"]
    if not mystats then
        error("Invalid nocharge mode for weapon: " .. weaponID)
        return
    end

    -- Basic no-fire checks.
    if player.kombimm.weapondelay then
        return
    end
    if not (player.kombimm.inv and player.kombimm.inv[weaponID]) then
        return
    end
    if (wepstats.energy > 0 or mystats.shotcost > 0) and
       (not player.kombimm.ammo[weaponID] or (player.kombimm.ammo[weaponID] or 0) < mystats.shotcost) then
        return
    end

    -- Clear any ongoing charge to avoid interfering with altfire.
    player.charge = nil
    player.mo.colorized = false

    -- Execute the altfire action. Use the defined fire function if available,
    -- otherwise fall back to the default fire routine.
    if mystats.firefunc then
        mystats.firefunc(player, mystats, wepstats)
    else
        DefaultFire(player, mystats)
    end
end

addHook("PlayerThink", function(player)
    if not player.mo or player.mo.skin ~= skin then return end
    if not player.kombimm then
        player.kombimm = KombiMM.new()
        return
    end

    if player.kombimm.weaponaltdelay then
        player.kombimm.weaponaltdelay = player.kombimm.weaponaltdelay - 1
    end
    if player.kombimm.weapondelay then
        player.kombimm.weapondelay = player.kombimm.weapondelay - 1
    end
    player.weapondelay = INT32_MAX

    local wep = player.kombimm.weapon or "buster"
    local wepstats = KMM_WpnStats[wep]

    player.kombimm.target = camera.chase == true and P_LookForEnemies(player, (wep == buster), true) or nil
    if player.kombimm.target and player.kombimm.target.valid then
        P_SpawnLockOn(player, player.kombimm.target, S_LOCKON1)
    end

    -- If altfire is pressed, process nocharge firing.
    if (player.cmd.buttons & altfire) ~= 0 then
        ProcessNoChargeFire(player)
    else
        -- Otherwise, handle primary charging/fire.
        ProcessWeaponFire(player, "primary")
    end

    if player.kombimm.switchdelay then
        player.kombimm.switchdelay = (player.kombimm.switchdelay - 1)
        return
    end
    if (player.cmd.buttons & BT_WEAPONNEXT) ~= 0 then
        K_SwitchWeapon(player, 1)
        player.kombimm.switchdelay = 1
    elseif (player.cmd.buttons & BT_WEAPONPREV) ~= 0 then
        K_SwitchWeapon(player, -1)
        player.kombimm.switchdelay = 1
    end

    if player.kombimm.ammo[wep] == nil then
        player.kombimm.ammo[wep] = KMM_WpnStats[wep].energy
    end

    player.mo.color = KMM_WpnStats[wep].weaponcolor
end)

--- Initializes projectile properties.
--- @param mobj table The projectile mobj.
local function HL_InitBullet(mobj)
    if kombilocalplayer then
		mobj.spritexscale = FRACUNIT*5/3
		mobj.spriteyscale = FRACUNIT*5/3
        local mode = kombilocalplayer.mode
        mobj.target = kombilocalplayer.mo
		mobj.wepdef = KMM_WpnStats[kombilocalplayer.kombimm.weapon]
        mobj.stats = mobj.wepdef[mode]
		mobj.id = mobj.wepdef.megamanid
		if mobj.chargestate == nil then
			mobj.mmdamage = (mobj.stats and mobj.stats.damage) or 0
		elseif not mobj.chargestate then
			mobj.mmdamage = (mobj.stats and mobj.stats.partchargedamage) or 0
		else
			mobj.mmdamage = (mobj.stats and mobj.stats.chargedamage) or 0
		end
		mobj.mmplayerref = kombilocalplayer
        mobj.z = mobj.z + (kombilocalplayer.viewheight / 2)
		if not mobj and not mobj.valid then return end
        mobj.fuse = (mobj.stats and mobj.stats.maxdistance) or (mobj.stats and mobj.stats.fuse) or 512
    end
end

addHook("MobjSpawn", HL_InitBullet, MT_KMM_BUSTERBULL)
addHook("MobjSpawn", HL_InitBullet, MT_KMM_BUSTERBULL2)
addHook("MobjSpawn", HL_InitBullet, MT_KMM_HYPERBOMB)
addHook("MobjSpawn", HL_InitBullet, MT_KMM_ROLLINGCUTTER)
addHook("MobjSpawn", HL_InitBullet, MT_KMM_FIRESTORM)

local function MobjMoveCollideHandler(tmthing, thing)
    if tmthing.z + tmthing.height > thing.z and tmthing.z < thing.z + thing.height then
        if (thing.flags & MF_SHOOTABLE) and tmthing.target ~= thing then
            HL_HurtMobj(tmthing, thing)
			S_StartSound(thing, sfx_kmmdmg)
			if tmthing.type != MT_KMM_ROLLINGCUTTER then
				P_ExplodeMissile(tmthing)
			end
        end
        return false
    end
end

addHook("MobjMoveCollide", MobjMoveCollideHandler, MT_KMM_BUSTERBULL)
addHook("MobjMoveCollide", MobjMoveCollideHandler, MT_KMM_BUSTERBULL2)
addHook("MobjMoveCollide", MobjMoveCollideHandler, MT_KMM_ROLLINGCUTTER)
addHook("MobjMoveCollide", MobjMoveCollideHandler, MT_KMM_FIRESTORM)

function A_CutterReturn(actor, var1, var2)
    local locvar1 = var1
    local dest
    local dist
    local speedmul

    -- Exit if there's no destination or the destination is dead
    if not actor.target or not actor.target.health then
        return
    end

    -- Approximate the distance between the actor and the destination
    dist = P_AproxDistance(P_AproxDistance(actor.target.x - actor.x, actor.target.y - actor.y), actor.target.z - actor.z)

    -- Ensure distance is not zero
    if dist < 1 then
        dist = 1
    end

	-- Return to sender if close enough
	if dist <= 60*FRACUNIT and actor.target.player and actor.target.player.kombimm then
		actor.target.player.kombimm.weapondelay = 0
		P_ExplodeMissile(actor)
		return
	end

    -- Speed multiplier based on the actor's scale
    speedmul = FixedMul(locvar1, actor.scale)

    -- Calculate movement velocities
    actor.momx = FixedMul(FixedDiv(actor.target.x - actor.x, dist), speedmul)
    actor.momy = FixedMul(FixedDiv(actor.target.y - actor.y, dist), speedmul)
    actor.momz = FixedMul(FixedDiv((actor.target.z + actor.mmplayerref.viewheight/2) - actor.z, dist), speedmul)
end

--- Handles raycasting for projectiles.
--- @param mobj table The projectile mobj.
local function HL_TheRaycastingAtHome(mobj)
    if not mobj or not mobj.valid then return end
    local shooter = mobj.target
    if mobj.stats and mobj.stats.israycaster then
        shooter.flags = shooter.flags | MF_NOCLIP
        local didCast = false
        for i = 1, mobj.fuse do
            if not mobj or not mobj.valid then break end
            if P_RailThinker(mobj) then
                didCast = true
                break
            end
        end
        if not didCast then
            P_KillMobj(mobj, nil, nil, DMG_INSTAKILL)
        end
        shooter.flags = shooter.flags & ~MF_NOCLIP
    end
	if mobj.type == MT_KMM_ROLLINGCUTTER then
		mobj.rollingcutterlifetime = ($ or 0) + 1
		if mobj.rollingcutterlifetime % 22 == 1 then
			S_StartSound(mobj, sfx_kmmcut)
		end
		if mobj.rollingcutterlifetime > 24 then
			mobj.mmdamage = 0
			A_CutterReturn(mobj, 22*FRACUNIT, 0)
		end
	end
end

addHook("MobjThinker", HL_TheRaycastingAtHome, MT_KMM_BUSTERBULL)
addHook("MobjThinker", HL_TheRaycastingAtHome, MT_KMM_ROLLINGCUTTER)
addHook("MobjThinker", HL_TheRaycastingAtHome, MT_KMM_FIRESTORM)

addHook("PlayerSpawn", function(player)
    if player.realmo and player.realmo.skin == "bionik" then
        local startammo, startinv, startweapon = kombi.RunHook("InitMMInv", player)
        player.kombimm = KombiMM.new(startweapon, startinv, startammo, player.kombimm and player.kombimm.curpips)
    end
end)