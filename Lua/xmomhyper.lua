/*
1. Music & Visuals
 - S3&K Doomsday Zone plays as long as Hyper Mode is maintained.
 - A unique color flash or bright aura around Kombi to indicate Hyper status.

2. Custom 1: Instant Hyper Boost
 - Replaces Shoulder Bash/Dash Attack.
 - Works like Sonic's Jump Thok, but even stronger, launching Kombi forward with near-instant top speed.
 - Cancels into Homing Attack if an enemy is targeted.
 - If held, could extend into aerial flight control (similar to SA1 Super Sonic).

3. Passive Hyper Upgrades
 - Homing Attack hits in a small AOE (mini-shockwave on impact).
 - Spinjump auto-parries (like Sonic Frontiers' Cyloop parry).
 - Downthok shockwave damages surrounding enemies upon impact.
 - Wallkick can chain indefinitely.

4. Hyper-Only Trick: Supernova Bash
 - If Custom 1 is tapped after a Downthok impact, Kombi rockets forward with invincible force, piercing enemies & walls like a comet.
 - Leaves a bright shockwave explosion behind that damages enemies.
 
music Sauce: https://www.youtube.com/watch?v=fkDWdkWbVUs
*/

local function defineButtonHint(player, button, hint)
	if not player or not player.valid then return end
	player.kombi.buttonHints = player.kombi.buttonHints or {}
	player.kombi.buttonHints[button] = hint
end

local function FreeSlotAndCaption(...)
    local args = {...}
    for i = 1, #args, 2 do
        local slotName = args[i]
        local caption = args[i + 1]
        if not _G[slotName] then
            local slotID = freeslot(slotName) -- thank GOD this returns the thing we freeslotted
            if caption then
                sfxinfo[slotID].caption = caption
            end
        end
    end
end

local didthing = false

FreeSlotAndCaption(
    "sfx_ssp43", "Skid",
	"sfx_ssp42", "Spin Release"
)

local function K_GetDistanceFromFloor(mo)
    local floor_z = P_FloorzAtPos(mo.x, mo.y, mo.z, mo.height)
    return mo.z - floor_z
end

local function FixedSquare(a)
	return FixedMul(a, a)
end

local function K_ReleaseSkidCharge(player)
	S_StartSound(player.mo, sfx_cdfm62)
	S_StartSound(player.mo, sfx_ssp42)
	local charge_fraction = (26*FRACUNIT + FRACUNIT * player.hyper.zipskidcharge) / TICRATE
	local scaled_charge = FixedSquare(charge_fraction)
	local charge_force = FixedMul(FRACUNIT * 20, scaled_charge)
	P_InstaThrust(player.mo, player.mo.angle, player.speed+charge_force)
	player.hyper.zipskidcharge = 0
	player.hyper.zipskidding = false
end

local HYPER_SKID_SPEED_LIMIT = 5*FRACUNIT
addHook("PlayerThink", function(player)
	if not player.mo then return end

	if player.mo.skin != "kombi" then return end

	if player.mrce then
		player.mrce.canhyper = true
	end

	player.hassupermusic = true

	-- Hyper Abilities Past This Point
	if player.hyper and player.hyper.capable and player.powers[pw_super] then
		-- Varclocks
		defineButtonHint(player, "custom1", "Speed Thok")
		if ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo)) then defineButtonHint(player, "spin", "Turbo Skid") end
		if player.hyper.downthokboostclock then
			player.hyper.downthokboostclock = $-1
		end

		-- Reset boost variable if we're on the ground
		if (player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo) then
			player.hyper.kombiboosted = false
		end

		-- Hyper Ability 1: Speed Thok
		-- Acts mostly like a better version of Sonic's own Speed Thok below 36 FRACUNITs, but adds to current momentum past that.
		-- Overrides Shoulder Bash, and Dash Attack by extension.
		if ((player.cmd.buttons & BT_CUSTOM1) and not (player.lastbuttons & BT_CUSTOM1)) and not player.hyper.kombiboosted then
			S_StartSound(player.mo, sfx_bkpoof)
			player.hyper.kombiboosted = true
			if player.hyper.downthokboostclock
				or K_GetDistanceFromFloor(player.mo) < 120*FRACUNIT -- 120 FRACUNITs should resolve to ~4 tics of buffer, which should resolve to a good amount of buffer by extension
				and not (not (player.mo.eflags & MFE_JUSTHITFLOOR) and K_GetDistanceFromFloor(player.mo) == 0)
			then
				P_NukeEnemies(player.mo, player.mo, 2048*FRACUNIT)
				S_StartSound(player.mo, sfx_cdfm62)
				P_Thrust(player.mo, player.mo.angle, player.speed/4)
				player.hyper.downthokboostclock = 0
			else
				P_NukeEnemies(player.mo, player.mo, 1536*FRACUNIT)
				if player.speed < 36*FRACUNIT then
					P_InstaThrust(player.mo, player.mo.angle, 60*FRACUNIT)
				else
					P_Thrust(player.mo, player.mo.angle, player.speed/16)
				end
			end
		end
		
		-- Hyper Abiliy 2: Turbo Skid
		-- Name pending, acts like X Sonic's Post-Zipdash Skid, albeit grants you a boost the longer you hold the skid button down
		-- Overrides the Spindash.
		if (player.cmd.buttons & BT_SPIN)
			and ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo))
		then
			player.hyper.zipskidding = true
			player.drawangle = R_PointToAngle2(0, 0, player.mo.momx, player.mo.momy)
			if player.speed >= HYPER_SKID_SPEED_LIMIT then
				P_SpawnSkidDust(player, player.realmo.radius, false)
				player.mo.friction = FRACUNIT*63/64
				if (player.hyper.zipskidcharge or 0)%3 == 0 then
					S_StartSound(player.mo, sfx_ssp43)
				end
				player.hyper.zipskidcharge = ($ or 0)+1
				defineButtonHint(player, "spin", "Release")
			else
				K_ReleaseSkidCharge(player)
			end
		elseif not (player.cmd.buttons & BT_SPIN) and player.hyper.zipskidcharge then
			K_ReleaseSkidCharge(player)
		end
	end
end)

addHook("PreThinkFrame", function()
	for player in players.iterate do
		if not player.hyper then continue end
		if player.hyper.zipskidding then
			player.cmd.sidemove = 0
			player.cmd.forwardmove = 0
		end
	end
end)