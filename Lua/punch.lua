local MID_AIR_SHOULDER_BASH_ENABLED		 = true					-- Allow shoulder bashing in the air for Kombi
local GROUND_AUTOJUMP_THRESHOLD			 = 150 * FRACUNIT		-- Threshold angle (or slope) requirement for dash on ground
local GROUND_AUTOJUMP_GENTLESLOPE_NORMAL = FRACUNIT * 19 / 20	-- What Z Normal should be considered a "gentle slope"
local AUTODASH_THRESHOLD				 = 40*FRACUNIT			-- How fast you need to be going to Dash Attack instead of Shoulder Bash
local PROMPT_SHOULDER_BASH				 = "Shoulder Bash"		-- Button prompt for shoulder bash
local PROMPT_DASH_ATTACK				 = "Dash Attack"		-- Button prompt for dash attack
local BASH_TIMER_DELAY					 = 10					-- Delay for punchwait or bash timer, can be customized

local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end
SafeFreeSlot("sfx_wl4sba", "sfx_wlskid", "sfx_wlsbwa", "sfx_wlatta")
sfxinfo[sfx_wl4sba].caption = PROMPT_SHOULDER_BASH
sfxinfo[sfx_wlskid].caption = 'Skidding'
sfxinfo[sfx_wlsbwa].caption = 'Hit Wall'
sfxinfo[sfx_wlatta].caption = 'Hit Enemy'

sfxinfo[sfx_wlatta] = {
		singular = false,
		priority = 1,
		flags = SF_X4AWAYSOUND
}

sfxinfo[sfx_wlsbwa] = {
		singular = false,
		priority = 1,
		flags = SF_X4AWAYSOUND
}

-- Utility function for freeslot and caption assignments
local function FreeSlotAndCaption(...)
	local args = {...}
	for i = 1, #args, 2 do
		local slotName = args[i]
		local caption = args[i + 1]
		if not _G[slotName] then
			local slotID = freeslot(slotName)
			if caption then
				sfxinfo[slotID].caption = caption
			end
		end
	end
end

local didthing = false

FreeSlotAndCaption(
	"sfx_snowch", '\133Aww; geesh..!\x80',
	"sfx_lspdwa", "bonk.mp3"
)

local function defineButtonHint(player, button, hint)
	if not player or not player.valid then return end
	player.kombi.buttonHints = player.kombi.buttonHints or {}
	player.kombi.buttonHints[button] = hint
end

/// Ability: Punch
// allows you to do a thrusting melee attack

// CUSTOMIZE SECTION START
local skin = "kombi" // your character here
-- Avaryce can do "headbash" too, but he has his own logic.
local thebutton = BT_CUSTOM2 // the button needed to do the punch
local sound = sfx_wl4sba	   // the sound of the punch
local punchlenght = 55		 // the length of the punch
local punchdelay = BASH_TIMER_DELAY  // the punch delay, using our configurable variable
local cooldownhud = false	  // if this is true, the cooldown will be shown in a heads up display
// CUSTOMIZE SECTION END -- PROCEED BELOW IF YOU KNOW WHAT YOU’RE DOING

local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end
SafeFreeSlot("S_PLAY_KOMBISBASH", "SPR2_BASH")

states[S_PLAY_KOMBISBASH] = {
	sprite = SPR_PLAY,
	frame = SPR2_BASH|FF_ANIMATE,
	tics = punchlenght,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_KOMBISBASH
}
spr2defaults[SPR2_BASH] = SPR2_DASH

local function NormalizeAngle(angle)
	return (angle + 180*FRACUNIT) % (360*FRACUNIT) - 180*FRACUNIT
end

---@param player player_t
addHook("PlayerThink", function(player)
	if PSO then return end
	if not player.mo then return end

	if not player.punchwait then
		player.punchwait = 0
	end

	if not player.realmo.headbashing then
		player.realmo.headbashing = 0
	end

	if player.realmo.skin == "avaryce" then
		if (player.cmd.buttons & BT_CUSTOM1) and not player.realmo.punching then
			player.realmo.punching = true
			player.realmo.headbashing = 1
			player.realmo.punchtime = 50
			player.kombi.speedinc = $ or FRACUNIT*12
		end
		if player.realmo.headbashing and (not (player.cmd.buttons & BT_CUSTOM1)
			or player.speed * (((player.realmo.eflags & MFE_UNDERWATER) >> 2) or 1) < 3*player.normalspeed/4) then
			player.realmo.punching = false
			player.realmo.headbashing = 0
			player.realmo.punchtime = 0
			player.kombi.speedinc = 0
			if not srb2p and kombi.getGameID(player.mo.skin) and not player.mo.kombislopetimer then
				player.powers[pw_strong] = 0
			end
		end
	end

	if player.punchwait then
		player.punchwait = $ - 1
	end
	if not player.realmo.punching then
		player.punchspeed = max(skins[player.realmo.skin].normalspeed*4/3,
			player.speed)
	end
	if player.realmo.punching == nil then
		player.realmo.punching = false
	end
	if player.realmo.punchtime == nil then
		player.realmo.punchtime = 0
	end

	if player.realmo.punchtime > 1 then
		player.realmo.punching = true
	if player.kombi.isgrounded then
		if player.realmo.punchtime > 0 then
			player.realmo.punchtime = player.realmo.punchtime - 1
		end
	else
		player.kombi.isgrounded = (player.realmo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.realmo)
	end
		if not player.realmo.headbashing and ((player.realmo.pause or -35) <= 0) then
			player.pflags = player.pflags or 0 | PF_STASIS
			if player.realmo.state ~= S_PLAY_KOMBISBASH then
				player.realmo.state = S_PLAY_KOMBISBASH
			end
			if (player.realmo.eflags & MFE_SPRUNG) then
				player.realmo.punchangle = player.realmo.angle
			else
				player.drawangle = player.realmo.punchangle
			end
			if not player.paused then
				P_InstaThrust(player.realmo, player.realmo.punchangle, 3*player.punchspeed/4)
			end
		elseif player.realmo.headbashing then
			player.kombi.speedinc = $ + FRACUNIT / 36
			player.realmo.friction = 63815
			player.mo.movefactor = FRACUNIT*2/3
			if player.pflags and (player.pflags & PF_STASIS) then
				player.pflags = player.pflags & ~PF_STASIS
			end
			if player.realmo.skin == "kombi" then
				if abs(player.realmo.momx) + abs(player.realmo.momy) * (((player.realmo.eflags & MFE_UNDERWATER) >> 2) or 1) >= 3*player.normalspeed/4 then
					player.realmo.punchtime = 35
				end
			end
			if player.realmo.punchtime == 1 then
				player.realmo.punchtime = 0
				player.realmo.punching = false
				player.realmo.headbashing = 0
				player.kombi.speedinc = 0
				player.realmo.translation = nil
			if not srb2p and kombi.getGameID(player.mo.skin) and not player.mo.kombislopetimer then
					player.powers[pw_strong] = 0
				end
			end
		end
		if not srb2p and not player.mo.kombislopetimer then
			if not player.realmo.headbashing then
				player.powers[pw_strong] = STR_BUST|STR_SPIKE|STR_PUNCH|STR_ANIM
			else
				player.powers[pw_strong] = STR_PUNCH|STR_ANIM
			end
		end
		if player.realmo.headbashing and leveltime % 3 == 0 then
			local punchtrail = P_SpawnGhostMobj(player.realmo)
			punchtrail.flags = $ & ~(MF_ENEMY|MF_BOSS|MF_SHOOTABLE)
			punchtrail.fuse = 9
			punchtrail.blendmode = AST_ADD
			if player.realmo.skin == "kombi" then
				if leveltime % 6 == 0 then
					player.realmo.translation = (not player.realmo.translation) and "DashMode" or nil
				end
			else
				punchtrail.colorized = true
				punchtrail.color = (leveltime / 9 % 79) + 31
			end
		end
	end
	if player.realmo.punchtime == 1 then
		if not srb2p and kombi.getGameID(player.mo.skin) and not player.mo.kombislopetimer then
			player.powers[pw_strong] = 0
		end
		player.realmo.state = S_PLAY_DASH
		player.realmo.punchtime = 0
		player.realmo.punching = false
		player.realmo.headbashing = 0
		player.pflags = player.pflags and (player.pflags & ~PF_FULLSTASIS)
		player.punchwait = punchdelay
		player.kombi.speedinc = 0
		player.realmo.translation = nil
	end

	-- Determine if the player is airborne
	local inAir = not P_IsObjectOnGround(player.realmo)

	if not inAir then
		player.realmo.bashdisabled = nil
	end

	if player.realmo and kombi.getBashAbility(player.realmo.skin) and (player.cmd.buttons & (kombi.getBashAbility(player.realmo.skin) or 0))
	   and not player.powers[pw_carry]
	   and not (player.hyper and player.hyper.capable and player.powers[pw_super])
	   and K_GetSetting(player, "enableShoulderBash") then
		if (player.lastbuttons & (kombi.getBashAbility(player.realmo.skin) or 0)) then return end
		-- For Kombi, allow shoulder bash mid-air if enabled
		if (player.speed < AUTODASH_THRESHOLD or (inAir and player.realmo.skin == "kombi"))
		   and MID_AIR_SHOULDER_BASH_ENABLED
		   and not player.punchwait
		   and player.realmo.punchtime <= 0
		   and not player.realmo.punching
		   and not player.realmo.bashdisabled then
			player.drawangle = player.realmo.angle
			player.realmo.punchangle = player.drawangle
			S_StartSound(player.realmo, sound)
			player.realmo.punchtime = punchlenght
			player.realmo.state = S_PLAY_KOMBISBASH
			player.kombi.isgrounded = (player.realmo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.realmo)
		elseif not inAir then
			-- On-ground: use dash attack if past threshold; adjust according to slope data.
			player.realmo.headbashing = 1
			player.kombi.speedinc = FRACUNIT*24/(2 - K_GetSetting(player, "enableShoulderBash"))
			player.punchwait = 6
			player.realmo.punchtime = 50
			player.realmo.punching = true
			local slopenormal = player.realmo.standingslope and player.realmo.standingslope.normal
			if slopenormal then
				local slope_angle = R_PointToAngle2(0, 0, slopenormal.x, slopenormal.y)
				local player_angle = R_PointToAngle2(0, 0, player.realmo.momx, player.realmo.momy)
				local angle_diff = NormalizeAngle(abs(AngleFixed(slope_angle - player_angle)))
				-- Define a threshold for a "gentle" slope.
				-- If the angle difference is large (i.e. running against the slope) and the slope is steep, dash.
				if angle_diff > GROUND_AUTOJUMP_THRESHOLD and slopenormal.z >= GROUND_AUTOJUMP_GENTLESLOPE_NORMAL then
					player.realmo.state = S_PLAY_DASH
				else
					S_StartSound(player.realmo, sfx_jump)
					player.realmo.state = S_PLAY_JUMP
					P_SetObjectMomZ(player.realmo, FixedMul(player.jumpfactor, FRACUNIT * 6), false)
				end
			else
				S_StartSound(player.realmo, sfx_jump)
				player.realmo.state = S_PLAY_JUMP
				P_SetObjectMomZ(player.realmo, FixedMul(player.jumpfactor, FRACUNIT * 6), false)
			end
		end
	end
end)

---@param player player_t
addHook("PlayerThink", function(player)
	if player != displayplayer then return end
	if PSO then return end
	if not player.mo then return end
	if player.mo.skin ~= "kombi" then return end
	if player.realmo and kombi.getBashAbility(player.realmo.skin) then
		if player.realmo.punching == false
		   and player.realmo.punchtime <= 0
		   and player.powers[pw_carry] ~= CR_GRINDRAIL
		   and not player.punchwait
		   and not (player.hyper and player.hyper.capable and player.powers[pw_super])
		   and K_GetSetting(player, "enableShoulderBash") then
			defineButtonHint(player, "custom1", PROMPT_SHOULDER_BASH)
		elseif player.realmo.skin == "kombi" and
		    ((player.realmo.punchtime < (punchlenght - 5) and not player.realmo.headbashing and player.realmo.punching)
		     or not K_GetSetting(player, "enableShoulderBash"))
		    and player.powers[pw_carry] ~= CR_GRINDRAIL
		    and not player.punchwait then
			defineButtonHint(player, "custom1", PROMPT_DASH_ATTACK)
		else
			defineButtonHint(player, "custom1", "---")
		end
	else
		-- If the skin does not support bash actions, clear or set a default prompt.
		defineButtonHint(player, "custom1", "---")
	end
end)

addHook("MobjDamage", function(target, inf, src, dmg, dmgType)
	if inf == nil or inf.player == nil then return end
	if inf.punching and (target.flags & MF_ENEMY) then
		S_StartSound(inf, sfx_wlatta)
	end
end)

local function GetLineFacingAngle(mobj, line)
	if not line then return nil end

	local side = P_PointOnLineSide(mobj.x, mobj.y, line)
	local angle = line.angle

	-- If on front side (side 0), angle is correct.
	-- If on back side (side 1), flip angle 180°
	if side == 0 then
		return angle
	else
		return angle + ANGLE_180
	end
end

addHook("MobjMoveBlocked", function(target, mobj, line)
	-- Allow bash bonking for Kombi in mid-air as well as other conditions.
	if target.transformation == 1 and not target.firedelay then
		if line then
			target.fireangle = GetLineFacingAngle(target, line) - ANGLE_90
		else
			target.fireangle = target.fireangle + ANGLE_180
		end
		if not target.turns then
			target.turns = 1
		else
			target.turns = target.turns + 1
		end
	end
	if line and not mobj and
	   (
		 ((target.punching and (target.skin == "avaryce" or (target.skin == "kombi" and not P_IsObjectOnGround(target) and not target.headbashing)))
		   or (target.kombislopetimer and target.kombislopetimer >= 10))
		 or (target.player and target.player.lightdash)
	   ) then
		if target.headbashing and WallRun then return end
		if target.player and target.player.lightdash then
			target.state = S_PLAY_PAIN
			P_SetObjectMomZ(target, 8*FRACUNIT, false)
			P_InstaThrust(target, target.punchangle, -10*FRACUNIT)
			target.player.lightspeeddashable = 0
			target.player.lightdash = 0
			S_StartSound(nil, sfx_lspdwa, target.player)
			S_StartSound(target, sfx_snowch)
			return
		end
		if target.kombislopetimer then
			target.kombislopetimer = 0
			target.state = S_PLAY_PAIN
			P_SetObjectMomZ(target, 8*FRACUNIT, false)
			P_InstaThrust(target, target.punchangle, -10*FRACUNIT)
		else
			P_SetObjectMomZ(target, 4*FRACUNIT, false)
			P_InstaThrust(target, target.punchangle, -10*FRACUNIT)
		end
		target.state = S_PLAY_FALL
		target.punching = false
		target.headbashing = 0
		target.punchtime = 0
		target.bashdisabled = true
		target.player.kombi.speedinc = 0
		S_StartSound(target, sfx_wlsbwa)
		if not srb2p and kombi.getGameID(target.skin) and not target.kombislopetimer then
			target.player.powers[pw_strong] = 0
		end
	end
end, MT_PLAYER)