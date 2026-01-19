local LIGHTSPEED_HOLD_THRESHOLD = 70  -- how long spindash must be held before dash is dashable
local MAX_SPINDASH_HOLD_TIME = 5*TICRATE -- how long you can hold the Spindash before you go back to standing
local LIGHTSPEED_DASH_DURATION = 7	 -- duration of pre-dash thrust phase

rawset(_G, 'L_FixedDecimal', function(str,maxdecimal)
	if str == nil or tostring(str) == nil then
		return '<invalid FixedDecimal>'
	end
	local number = tonumber(str)
	maxdecimal = ($ != nil) and $ or 3
	if tonumber(str) == 0 then return '0' end
	local polarity = abs(number)/number
	local str_polarity = (polarity < 0) and '-' or ''
	local str_whole = tostring(abs(number/FRACUNIT))
	if maxdecimal == 0 then
		return str_polarity..str_whole
	end
	local decimal = number%FRACUNIT
	decimal = FRACUNIT + $
	decimal = FixedMul($,FRACUNIT*10^maxdecimal)
	decimal = $>>FRACBITS
	local str_decimal = string.sub(decimal,2)
	return str_polarity..str_whole..'.'..str_decimal
end)

-- Max Spindash Speed takes ~1/3 of a second (TICRATE/3)
/*
Kombi should switch from 12-80 FRACUNITs in SA1 style to 14-70 FRACUNITs in SRB2 style
*/
local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end

local function defineButtonHint(player, button, hint)
	if not player or not player.valid then return end
	player.kombi.buttonHints = player.kombi.buttonHints or {}
	player.kombi.buttonHints[button] = hint
end

SafeFreeSlot("sfx_sready", "sfx_slspgo", "sfx_salspd", "sfx_lspdst", "sfx_lspdlo","sfx_saspls",
"S_PLAY_KOMBICROUCH","SPR2_CRCH","SPR_KOMBIINSTASHIELD",
"S_PLAY_KOMBILOOKUP1","S_PLAY_KOMBILOOKUP2","SPR2_LUP1","SPR2_LUP2",
"S_PLAY_KOMBIPEELOUT1","S_PLAY_KOMBIPEELOUT2","S_PLAY_KOMBIPEELOUT3",
"MT_KMBIINSTA","S_KMBIINSTA",
"S_PLAY_KOMBILSD", "SPR2_LSPD",
"sfx_wlgrab", "sfx_wlthro")
sfxinfo[sfx_sready].caption = '\x85"READYYY!"\x80'
sfxinfo[sfx_slspgo].caption = '\x85"GO!!"\x80'
sfxinfo[sfx_salspd].caption = 'Lightspeed Dash'
sfxinfo[sfx_lspdst].caption = 'Lightspeed Dash Start!'
sfxinfo[sfx_lspdlo].caption = '/'
sfxinfo[sfx_saspls].caption = 'Splash'
sfxinfo[sfx_wlgrab].caption = 'Grabbing Object'
sfxinfo[sfx_wlthro].caption = 'Throwing Object (Soft)'

mobjinfo[MT_KMBIINSTA] = {
	doomednum = -1,
	dispoffset = 1,
	spawnhealth = 1000,
	spawnstate = S_KMBIINSTA,
	radius = 30*FRACUNIT,
	height = 60*FRACUNIT,
	flags = MF_NOGRAVITY|MF_NOBLOCKMAP|MF_NOCLIPHEIGHT
}

states[S_KMBIINSTA] = {
	sprite = SPR_KOMBIINSTASHIELD,
	frame = A|FF_ANIMATE,
	tics = 8,
	var1 = 8,
	var2 = 1,
	nextstate = S_NULL
}

states[S_PLAY_KOMBILOOKUP1] = {
	sprite = SPR_PLAY,
	frame = SPR2_LUP1,
	tics = 18,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_KOMBILOOKUP2
}
states[S_PLAY_KOMBILOOKUP2] = {
	sprite = SPR_PLAY,
	frame = SPR2_LUP2,
	tics = -1,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_KOMBILOOKUP2
}
states[S_PLAY_KOMBICROUCH] = {
	sprite = SPR_PLAY,
	frame = SPR2_CRCH,
	tics = -1,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_KOMBILOOKUP2
}
states[S_PLAY_KOMBIPEELOUT1] = {
	sprite = SPR_PLAY,
	frame = SPR2_WALK,
	tics = -1,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_KOMBIPEELOUT2
}
states[S_PLAY_KOMBIPEELOUT2] = {
	sprite = SPR_PLAY,
	frame = SPR2_RUN_,
	tics = -1,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_KOMBIPEELOUT3
}
states[S_PLAY_KOMBIPEELOUT3] = {
	sprite = SPR_PLAY,
	frame = SPR2_DASH,
	tics = -1,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_KOMBIPEELOUT3
}

spr2defaults[SPR2_CRCH] = SPR2_LAND

local function ensureTimers(player, forced)
	if not player.kombi.lsdclocks or forced then
		player.kombi.lsdclocks = {
			lsdHoldTimer = 0,	   -- countdown until light speed dash is usable
			spindashHoldTimer = 0,  -- how long spindash has been held
			dashTimer = 0,	   -- pre-dash thrust duration
			dashable = false,	-- whether light-speed dash is available
		}
	end
end

local function stripColorTags(text)
	return text:gsub("[%z\128-\143]", "") -- I HATE YOU
end
/*
CDFM79 = Air Warning
CDFM02 = Jump
CDFM00 = Skid
*/
local shaydeAbilityMap = {
	["S1"] = {
		spindash = false,
		cdfx = false,
		peelout = false,
		instashield = false,
	},
	["S2"] = {
		spindash = true,
		cdfx = false,
		peelout = false,
		instashield = false,
	},
	["CD"] = {
		spindash = true,
		cdfx = true,
		peelout = true,
		instashield = false,
	},
	["S3"] = {
		spindash = true,
		cdfx = false,
		peelout = false,
		instashield = true,
	},
	["NoLimits"] = {
		spindash = true,
		cdfx = false,
		peelout = true,
		instashield = true,
	},
}

local classichudmap = {
	"S1", "S2", "CD", "S3", "S2", "NoLimits", "S2", "S2"
}

local function K_SetCDFXLatch(player, entry)
	local isCD = CV_FindVar("classic_hud") and classichudmap[CV_FindVar("classic_hud").value] == "CD"
	if K_GetSetting(player, "cdStyleFX") == 2 then
		entry["cdfx"] = true
	elseif K_GetSetting(player, "cdStyleFX") == 1 and isCD then
		entry["cdfx"] = true
	elseif K_GetSetting(player, "cdStyleFX") == 0 then
		entry["cdfx"] = false
	end
end

local function K_GetAbils(player, map)
	if mapheaderinfo[map]["shaydeprefabilset"] and shaydeAbilityMap[mapheaderinfo[map]["shaydeprefabilset"]] then
		local abilityEntry = shaydeAbilityMap[mapheaderinfo[map]["shaydeprefabilset"]]
		K_SetCDFXLatch(player, abilityEntry)
		return abilityEntry
	end

	local zoneMappings = {
		CD = {
			"palmtree panic", "collision chaos", "tidal tempest", "quartz quadrant",
			"wacky workbench", "stardust speedway", "metallic madness", "dubious depths",
			"desert dazzle", "final fever", "black core zone 1", "neo palmtree" -- Black Core Zone Act 1 is inherently Sonic CD, Neo Palmtree is just Palmtree Panic
		},
		["S1"] = {
			"green hill", "marble zone", "spring yard", "labyrinth zone",
			"star light", "scrap brain", "final zone", "special stage",
			"temple trek zone" -- Based off of Labyrinth Zone.
		},
		["S2"] = {
			"emerald hill", "chemical plant", "aquatic ruin", "casino night",
			"hill top", "mystic cave", "oil ocean", "metropolis zone",
			"sky chase", "wing fortress"
		},
		["S3"] = {
			"angel island", "hydrocity", "marble garden", "carnival night",
			"icecap", "ice cap", "launch base", "mushroom hill", "flying battery",
			"sandopolis", "lava reef", "hidden palace", "sky sanctuary",
			"death egg", "doomsday", "the doomsday" -- prefer S3K over S2 for more abilities
		}
	}

	local stageName = string.lower(stripColorTags(G_BuildMapTitle(map)))

	for entryKey, zones in pairs(zoneMappings) do
		for _, zone in ipairs(zones) do
			if string.find(stageName, zone) then
				local entry = shaydeAbilityMap[entryKey]
				K_SetCDFXLatch(player, entry)
				return entry
			end
		end
	end

	if CV_FindVar("classic_hud") then
		local entry = shaydeAbilityMap[classichudmap[CV_FindVar("classic_hud").value]]
		return entry
	end

	return shaydeAbilityMap["NoLimits"]
end

addHook("PlayerSpawn", function(player)
	if player.realmo.skin == "kombi" and not srb2p then
		ensureTimers(player, true)
	end
end)

local function SearchForGrabbables(player)
	local closest = nil
	searchBlockmap("objects", function(refmobj, mo)
		local ignorespecial = false

		if mo.health <= 0 then -- Don't be gross.
			return
		end

		if mo == refmobj then -- We shouldn't be grabbing ourselves...
			return
		end

		if not P_CheckSight(player.realmo, mo) then -- Out of sight, so out of mind.
			return
		end

		if (mo.flags & kombi.flagblocklist) then -- Don't try to grab the not-meant-to-be-grabbable. Rolls off the tongue, no?
			return
		end

		if mo.kombi and (mo.kombi.trezflip or mo.kombi.trezgrabbable) then -- Ignore MF_SPECIAL check if we stunned the object
			ignorespecial = true
		end

		if (mo.flags & MF_SPECIAL) and not ignorespecial then -- We're probably trying to grab the portal or somewhere similar
			return
		end

		if closest and P_AproxDistance(P_AproxDistance(player.realmo.x-mo.x, player.realmo.y-mo.y),
			player.realmo.z-mo.z) > P_AproxDistance(P_AproxDistance(player.realmo.x-closest.x,
			player.realmo.y-closest.y), player.realmo.z-closest.z) then
			return
		end

		closest = mo
	end, player.realmo, player.realmo.x-64*FRACUNIT, player.realmo.x+64*FRACUNIT, player.realmo.y-64*FRACUNIT, player.realmo.y+64*FRACUNIT)

	return closest or false
end

-- S_BIONIK_SLIDESTART
if not srb2p then
	addHook("SpinSpecial", function(player)
		local skin = player.realmo.skin
		-- Avaryce slam logic
		if skin == "avaryce" and P_IsObjectOnGround(player.realmo) then
			if not player.punchwait
			   and player.realmo.punchtime <= 0
			   and not player.realmo.punching
			   and not player.realmo.bashdisabled then
				player.drawangle = player.realmo.angle
				player.realmo.punchangle = player.drawangle
				S_StartSound(player.realmo, sfx_wl4sba)
				player.realmo.punchtime = 55
				player.realmo.state = S_PLAY_KOMBISBASH
			end
			return true
		end

		-- Kombi spindash logic
		if skin == "kombi" then
			player.kombi = $ or {}
			player.kombi.modsupport = $ or {}

			-- Facciolo schtuff
			-- TO-DO: https://sonic.fandom.com/wiki/Humming_Top
			if (player.kombi.modsupport.facciolophase) then
				if (player.kombi.mmxdash and player.kombi.mmxdash.clock) or not P_IsObjectOnGround(player.realmo) then return true end
				player.kombi.mmxdash = $ or {}
				player.kombi.mmxdash.clock = TICRATE/3
				player.kombi.mmxdash.parry = TICRATE/5
				player.kombi.mmxdash.angle = player.drawangle
				player.kombi.mmxdash.speed = player.speed + (player.realmo.scale * 15)
				S_StartSound(player.mo, sfx_s3k43)
				S_StartSound(player.mo, sfx_thok)

			else
				local timers = player.kombi.lsdclocks or ensureTimers(player, true)

				-- Cancel spin if already rolling
				if (player.realmo.state == S_PLAY_ROLL or player.realmo.state == S_BIONIK_SLIDESTART)
					and not (player.pflags & PF_STARTDASH)
					and not player.kombi.startedslide
					and P_IsObjectOnGround(player.realmo)
				then
					player.nospindash = true
					player.realmo.state = S_PLAY_STND
					player.pflags = player.pflags & ~PF_SPINNING
					return true
				end

				if player.realmo.headbashing
					and P_IsObjectOnGround(player.realmo)
					and player.realmo.state != S_PLAY_PAIN
					and player.realmo.state != S_PLAY_DEAD
					and player.realmo.state != S_PLAY_DRWN
					and player.realmo.state != S_PLAY_SPINDASH
					and player.realmo.state != S_PLAY_ROLL
					and player.realmo.state != S_BIONIK_SLIDESTART
					and not player.powers[pw_carry]
					and not player.nospindash
					and not (player.hyper and player.hyper.capable and player.powers[pw_super])
				then
					-- Steal Bionik's state (and thus SPR2_)
					player.charability2 = CA2_SPINDASH
					player.realmo.state = S_BIONIK_SLIDESTART
					player.pflags = player.pflags & ~PF_STARTDASH
					player.pflags = $|PF_SPINNING
					player.kombi.startedslide = true
					player.nospindash = true
					S_StopSoundByID(player.realmo, sfx_salspd)
					S_StartSound(player.realmo, sfx_zoom)
					return
				end

				-- if Light‑Speed Dash is available or active, never spindash
				if K_GetSetting(player, "enableLightSpeedDash")
				   and (timers.dashable or (timers.dashTimer and timers.dashTimer > 0)) then
					-- eat the spin input so we stay in LSD
					return true
				end

				-- Start spindash
				if P_IsObjectOnGround(player.realmo)
					and player.realmo.state != S_PLAY_PAIN
					and player.realmo.state != S_PLAY_DEAD
					and player.realmo.state != S_PLAY_DRWN
					and player.realmo.state != S_PLAY_SPINDASH
					and player.realmo.state != S_PLAY_ROLL
					and not player.powers[pw_carry]
					and not player.nospindash
					and not (player.hyper and player.hyper.capable and player.powers[pw_super])
				then
					player.pflags = player.pflags | PF_SPINNING | PF_STARTDASH
					player.charability2 = 0
					player.usingspindash = true
					player.realmo.state = S_PLAY_SPINDASH
					player.drawangle = player.realmo.angle
					S_StartSound(player.realmo, sfx_spndsh)
					if K_GetSetting(player, "enableLightSpeedDash") then
						S_StartSound(player.realmo, sfx_salspd)
					end
					-- initialize both timers separately
					timers.lsdHoldTimer = LIGHTSPEED_HOLD_THRESHOLD
					timers.spindashHoldTimer = 0  -- Start counting from 0
					timers.dashable = false
				end
			end
			return true
		end

		-- Shayde always uses default spin
		if skin == "shayde" then
			return true
		end
	end)
end

rawset(_G, "calculate_dash_value", function(heldtime, mindash, maxdash, speed)
	local FRAC = FRACUNIT
	local function frac(val) return FixedDiv(val, FRAC) end
	local function easelinear(t, a, b)
		return a + FixedMul(b - a, t)
	end

	local t = (heldtime and FixedDiv(min(heldtime, 11) * FRAC, 11 * FRAC)) or nil

	-- 1. Calculate SPEED
	if heldtime and mindash and maxdash and not speed then
		local out = easelinear(t, mindash, maxdash)
		print("Calculated SPEED: "..L_FixedDecimal(out))
		return out

	-- 2. Calculate MAXDASH
	elseif heldtime and mindash and speed and not maxdash then
		local delta = FixedDiv(speed - mindash, t)
		local out = mindash + FixedMul(FRAC, delta)
		print("Calculated MAXDASH: "..L_FixedDecimal(out))
		return out

	-- 3. Calculate MINDASH
	elseif heldtime and maxdash and speed and not mindash then
		local delta = FixedDiv(speed - maxdash, -t)
		local out = maxdash + FixedMul(FRAC, delta)
		print("Calculated MINDASH: "..L_FixedDecimal(out))
		return out

	-- 4. Calculate HELDTIME
	elseif mindash and maxdash and speed and not heldtime then
		local delta = FixedDiv(speed - mindash, maxdash - mindash)
		local heldfrac = FixedMul(delta, 11*FRAC)
		local out = FixedDiv(heldfrac, FRAC)
		print("Calculated HELDTIME: "..L_FixedDecimal(out).." tics")
		return out

	else
		error("Invalid argument combo. Must provide exactly 3 of: heldtime, mindash, maxdash, speed")
	end
end)

addHook("PlayerThink", function(player)
	if not player.mo then return end
	local skin = player.realmo.skin
	if skin != "avaryce" then return end

	local pressed = (player.cmd.buttons & ~(player.kombi.lastbuttons or 0))

	if (pressed & BT_ATTACK) then
		if not player.kombi.trezgrabbing then
			local grabbable = SearchForGrabbables(player)
			if type(grabbable) == "boolean" then return end -- only two potentialities here, so is safe in this context :epicface:
			player.kombi.grabbed = grabbable
			grabbable.kombi = $ or {}
			player.kombi.trezgrabbing = grabbable
			player.kombi.grabthrowdelay = TICRATE/7
			grabbable.kombi.trezgrabbed = true
			grabbable.kombi.grabbedby = player.mo
			grabbable.flags = $|MF_NOGRAVITY|MF_NOCLIPTHING
			S_StartSound(player.mo, sfx_wlgrab)
		else
			P_InstaThrust(player.kombi.trezgrabbing, player.mo.angle, FRACUNIT*10)
			P_SetObjectMomZ(player.kombi.trezgrabbing, FRACUNIT*5, false)
			player.kombi.trezgrabbing.kombi.trezgrabbed = nil
			player.kombi.trezgrabbing.kombi.grabbedby = nil
			player.kombi.trezgrabbing.kombi.missile = TICRATE*2
			player.kombi.trezgrabbing.kombi.trezflip = TICRATE*10
			player.kombi.trezgrabbing.target = player.mo
			player.kombi.trezgrabbing.flags = $&~(MF_NOGRAVITY|MF_NOCLIPTHING)
			player.kombi.trezgrabbing = nil
			S_StartSound(player.mo, sfx_wlthro)
		end
	end

	if (player.cmd.buttons & BT_CUSTOM2) then
		if not (P_IsObjectOnGround(player.realmo) and (pressed & BT_CUSTOM2)) then
			player.mo.state = S_PLAY_SLAM
			player.slamstate = 2
		else
			player.kombi.crouching = true
			player.normalspeed = skins[player.mo.skin].normalspeed/3
			player.kombi.speedcap = true
		end
	end

	if not (player.cmd.buttons & BT_CUSTOM2) and player.kombi.crouching then
		player.kombi.crouching = false
		player.kombi.speedcap = false
	end

	player.kombi.lastbuttons = player.cmd.buttons
end)

addHook("PlayerThink", function(player)
	if not player.mo then return end
	local skin = player.realmo.skin

	if skin != "kombi" then return end

	-- Handle spindash release: prevent default roll if dashable, otherwise apply thrust and roll
	local timers = player.kombi.lsdclocks
	-- printTable(timers)

	-- If not holding SPIN, reset nospindash flag.
	if not (player.cmd.buttons & BT_SPIN) then
		player.nospindash = false
		player.kombi.startedslide = false
	end

	-- Feign the spindashing flag so areas like DSZ2's spindash door work
	if player.isspindashing then
		P_DoSpinDashDust(player)
		if not (player.pflags & PF_STARTDASH) then
			player.pflags = $|PF_STARTDASH
		end
	end

	-- MMX-Style Dash
	if player.kombi and player.kombi.mmxdash and player.kombi.mmxdash.clock then
		P_InstaThrust(player.realmo, player.kombi.mmxdash.angle, player.kombi.mmxdash.speed)
		player.kombi.mmxdash.clock = $-1
	elseif player.kombi.mmxdashangle then
		player.kombi.mmxdashangle = nil
	end

	if ((player.pflags & PF_STARTDASH) or player.isspindashing) and P_IsObjectOnGround(player.mo) and skin == "kombi" and not (player.cmd.buttons & BT_SPIN) then
		if timers.dashable and K_GetSetting(player, "enableLightSpeedDash") then
			return true
		end
		-- perform regular spindash release roll
		player.charability2 = CA2_SPINDASH
		player.realmo.state = S_PLAY_ROLL
		player.pflags = player.pflags & ~PF_STARTDASH
		player.isspindashing = false
		local held = timers.spindashHoldTimer
		local dashSpeed
		player.pflags = $|PF_SPINNING
		local ang = player.drawangle
		if K_GetSetting(player, "spindashBehavior") then
			-- SA1 Spindash
			player.mindash = 5*FRACUNIT -- Prepare properties before we go zooming
			player.maxdash = 87*FRACUNIT/2
			-- Clamp held between 0 and TICRATE/3 for safety
			local duration = TICRATE/3
			local clampedHeld = max(0, min(held, duration))

			-- Get what we should release at based on how much of a "%" we held for
			dashSpeed = ease.linear(clampedHeld * FRACUNIT / duration, player.mindash, player.maxdash)
		else
			-- SRB2 Spindash
			player.mindash = 10*FRACUNIT
			player.maxdash = 72*FRACUNIT
			dashSpeed = min(player.mindash + held * FRACUNIT, player.maxdash)
		end
		P_Thrust(player.realmo, ang, dashSpeed)
		P_MovePlayer(player)
		S_StopSoundByID(player.realmo, sfx_salspd)
		S_StartSound(player.realmo, sfx_zoom)
		-- Reset spindash hold timer after release
		timers.spindashHoldTimer = 0
		return true
	end

	-- Light-speed dash activation
	if timers.dashable and not (player.cmd.buttons & BT_SPIN) then
		-- start actual dash
		S_StartSound(player.realmo, sfx_lspdst)
		S_StartSound(player.realmo, sfx_slspgo)
		timers.dashTimer = LIGHTSPEED_DASH_DURATION
		timers.dashable = false
		-- store desired thrust angle
		player.kmbiwishdir = player.realmo.angle
	end

	-- Countdown lsdHoldTimer if spinning (for Light-Speed Dash)
	-- Increment spindashHoldTimer for spindash power calculation
	if player.isspindashing or (player.pflags & PF_STARTDASH) then
		if timers.lsdHoldTimer > 0 then  -- Changed from: timers.holdTimer > 0
			timers.lsdHoldTimer = timers.lsdHoldTimer - 1  -- Changed from: timers.holdTimer = timers.holdTimer - 1
		elseif K_GetSetting(player, "enableLightSpeedDash") then
			timers.dashable = true
			player.pflags = $&~(PF_STARTDASH|PF_SPINNING)
			player.isspindashing = false
			player.mo.state = S_PLAY_STND
			S_StartSound(player.mo, sfx_sready)
		end
		
		-- Increment spindash hold timer while spindashing
		timers.spindashHoldTimer = timers.spindashHoldTimer + 1

		-- Odd SA1 behavior
		if timers.spindashHoldTimer > MAX_SPINDASH_HOLD_TIME then
			player.pflags = $&~(PF_STARTDASH|PF_SPINNING)
			player.isspindashing = false
			player.nospindash = true
			player.mo.state = S_PLAY_STND
		end
	end

	-- Stupid hack to prevent interference in multiplayer!!
	-- Genuinely idfk how it's happening
	if player != displayplayer then return end

	-- Spindash button hint
	if (player.pflags & PF_STARTDASH) ~= 0 then
		defineButtonHint(player, "spin", "Release")
	else
		if P_IsObjectOnGround(player.realmo) then
			if player.realmo.headbashing then
				defineButtonHint(player, "spin", "Slide")
			else
				defineButtonHint(player, "spin",
					timers.dashable and "Light-Speed Dash" or "Spindash")
			end
		elseif not player.kombi.bouncedelay then
			defineButtonHint(player, "spin", "Downthok")
		else
			defineButtonHint(player, "spin", "---")
		end
	end
end)

local SpindashSFX = {
	sfx_s3kab,
	sfx_s3kab1,
	sfx_s3kab2,
	sfx_s3kab3,
	sfx_s3kab4,
	sfx_s3kab5,
	sfx_s3kab6,
	sfx_s3kab7,
	sfx_s3kab8,
	sfx_s3kab9,
	sfx_s3kaba,
	sfx_s3kabb,
	sfx_s3kabc,
	sfx_s3kabd,
	sfx_s3kabe,
	sfx_s3kabf
}

local function K_GetSpindashSFX(player, revspeed)
	local num_sections = 16

	if revspeed <= 0 then
		return SpindashSFX[1]
	end
	if revspeed > 8*FRACUNIT then
		return SpindashSFX[num_sections] or SpindashSFX[1]
	end
	local section_size = 8*FRACUNIT / num_sections
	local section = FixedCeil(FixedDiv(revspeed,section_size))/FRACUNIT
	return SpindashSFX[min(section, num_sections)] or SpindashSFX[1]
end

rawset(_G, "K_GetShaydeAbilityMap", function(player) -- TODO: Merge with K_GetAbils
	local limitMode = K_GetSetting(player, "shaydeAbilitySet")
	local abilmap
	local tableshipt = {
		"S1",
		"S2",
		"CD",
		"S3"
	}
	if limitMode == 0 then -- Auto
		abilmap = K_GetAbils(player, gamemap) or shaydeAbilityMap["NoLimits"]
	else
		abilmap = shaydeAbilityMap[tableshipt[limitMode]] or shaydeAbilityMap["NoLimits"]
	end
	K_SetCDFXLatch(player, abilmap)
	return abilmap
end)

local CDReplacements = {
	[sfx_jump] = sfx_cdfm02,
	[sfx_skid] = sfx_cdfm00,
	-- [sfx_wtrdng] = sfx_cdfm79 -- Why does SRB2 not have anything to deal with locally-played sounds, again?
}

addHook("PlayerThink", function(player)
	if not player.mo then return end
	if player.mo.skin != "shayde" then return end

	local abilityMap = K_GetShaydeAbilityMap(player)
	local minDash = player.mindash or 8 * FRACUNIT
	local maxDash = player.maxdash or 12 * FRACUNIT

	if abilityMap.cdfx then -- cdfx == everything Sonic CD makes different.
		for originalSfx, replacementSfx in pairs(CDReplacements) do
			if S_SoundPlaying(player.mo, originalSfx) then
				S_StopSoundByID(player.mo, originalSfx)
				S_StartSound(player.mo, replacementSfx)
			end
		end
	end

	if player.kombiclassicspindash then
		if not abilityMap.cdfx then
			-- Genesis Spindash
			player.kombispinrev = max($ - FixedDiv(FixedFloor(FixedDiv(player.kombispinrev, FRACUNIT / 8)), 448 * FRACUNIT / 3), 0)
			player.pflags = $ | PF_JUMPSTASIS
			player.realmo.momx, player.realmo.momy = 0, 0
			local spinrevPercent = FixedDiv(player.kombispinrev, 8 * FRACUNIT)
			local launchSpeed = minDash + FixedMul(spinrevPercent, (maxDash - minDash))
			if not (player.cmd.buttons & BT_SPIN) then
				player.pflags = $ & ~(PF_JUMPSTASIS | PF_STARTDASH)
				player.realmo.state = S_PLAY_ROLL
				player.kombiclassicspindash = nil
				S_StartSound(player.realmo, sfx_zoom)
				P_InstaThrust(player.realmo, player.realmo.angle, launchSpeed)
				player.kombispinrev = 0
			end
			if (player.cmd.buttons & BT_JUMP) and not (player.lastbuttons & BT_JUMP) then
				for spindashsect, spindashsfx in ipairs(SpindashSFX) do
					S_StopSoundByID(player.realmo, spindashsfx)
				end
				S_StartSound(player.realmo, K_GetSpindashSFX(player, player.kombispinrev))
				player.kombispinrev = min($ + 2 * FRACUNIT, 8 * FRACUNIT)
				player.realmo.frame = A -- Emulate Sonic Games' decision to reset spindash frames every time you charge
			end
		else
			-- CD Spindash
			player.pflags = $ | PF_JUMPSTASIS
			if not player.kombicddashclock then
				S_StartSound(player.realmo, sfx_cdfm11)
			end
			player.kombicddashclock = ($ or 0) + 1
			if player.kombicddashclock >= TICRATE * 3 / 8 then
				if player.kombicddashclock%2 then player.realmo.state = S_PLAY_ROLL end -- we shouldn't be alternating checks.
			elseif player.kombicddashclock >= TICRATE * 3 / 4 then -- additional indicator for full charge because it looks nice :)
				player.realmo.state = S_PLAY_ROLL
			end
			if not (player.cmd.buttons & BT_SPIN) then
				player.pflags = $ & ~(PF_JUMPSTASIS | PF_STARTDASH)
				player.kombiclassicspindash = nil
				if player.kombicddashclock >= TICRATE * 3 / 4 then
					S_StartSound(player.realmo, sfx_cdfm01)
					P_InstaThrust(player.realmo, player.realmo.angle, player.maxdash)
					player.kombicddashclock = nil
				end
			end
		end
	elseif player.kombisuperpeelout and abilityMap.peelout then
		-- Super Peel-Out
		player.kombisuperpeelout = $ + 1
		player.realmo.momx, player.realmo.momy = 0, 0
		if player.kombisuperpeelout < TICRATE / 4 then
			if player.kombisuperpeelout % 2 then player.realmo.state = S_PLAY_KOMBIPEELOUT1 end
		elseif player.kombisuperpeelout < TICRATE / 3 then
			player.realmo.state = S_PLAY_KOMBIPEELOUT1
		elseif player.kombisuperpeelout - TICRATE / 3 < TICRATE / 2 then
			player.realmo.state = S_PLAY_KOMBIPEELOUT2
		else
			player.realmo.state = S_PLAY_KOMBIPEELOUT3
		end
		if not (player.cmd.buttons & BT_CUSTOM1) then
			if player.kombisuperpeelout >= TICRATE / 2 then
				S_StartSound(player.realmo, sfx_cdfm01)
				P_Thrust(player.realmo, player.kombi.inputAngle, player.maxdash)
				player.realmo.state = S_PLAY_DASH
			else
				player.realmo.state = S_PLAY_STND
			end
			player.kombisuperpeelout = nil
		end
	end
end)

addHook("PreThinkFrame", function()
	if leveltime == TICRATE*3+1 and isdedicatedserver then
		CONS_Printf(server, "Remember to run k_cmdoptionset to set certain options! Please.")
	end
	for player in players.iterate do
		if not player.mo then continue end
		if player.mo.skin == "kombi" then
			if ((player.pflags & PF_STARTDASH)
			and K_GetSetting(player, "spindashBehavior"))
			or player.isspindashing then
				player.isspindashing = true
				player.pflags = $&~PF_STARTDASH
			else
				player.isspindashing = false
			end
		end
		if player.mo.skin != "shayde" then continue end

		local abilityConfig = K_GetShaydeAbilityMap(player) or shaydeAbilityMap["NoLimits"]

		if ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo)) then
			if player.speed < FixedMul(5*FRACUNIT, player.mo.scale) then
				if (player.cmd.buttons & BT_SPIN) and not player.kombiclassicspindash then
					player.realmo.state = S_PLAY_KOMBICROUCH
					if (player.cmd.buttons & BT_JUMP) and abilityConfig.spindash then
						player.kombiclassicspindash = true
						player.pflags = $ | PF_SPINNING | PF_STARTDASH

						if (K_GetSetting(player, "cdStyleFX") == 2 or (K_GetSetting(player, "cdStyleFX") == 1 and abilityConfig.cdfx)) then
							-- We're setting up CD Spindash, set the player's state and remove the relevant variable!
							player.realmo.state = S_PLAY_ROLL -- Emulate CD's decision to not have spindash frames.
							player.kombicddashclock = nil
						else
							-- We're setting up Genesis Spindash, set the player's state and clear the relevant variable!
							player.realmo.state = S_PLAY_SPINDASH
							player.kombispinrev = 0
						end

						player.cmd.buttons = $ & ~BT_JUMP
					end
				end
			else
				if (player.cmd.buttons & BT_SPIN) and not (player.pflags & PF_SPINNING) then
					player.pflags = $ | PF_SPINNING
					S_StartSound(player.realmo, sfx_spin)
					player.realmo.state = S_PLAY_ROLL
				end
			end
		else
			if (player.cmd.buttons & BT_SPIN) and not (player.pflags & PF_SPINNING) then
				player.pflags = $ | PF_SPINNING
				S_StartSound(player.realmo, sfx_spin)
				player.realmo.state = S_PLAY_ROLL
			end
		end
		if player.realmo.state == S_PLAY_KOMBICROUCH and not (player.cmd.buttons & BT_SPIN) then
			player.realmo.state = S_PLAY_STND
		end
		if (player.panim == PA_IDLE or player.panim == PA_EDGE) and (player.cmd.buttons & BT_CUSTOM1) then
			player.realmo.state = S_PLAY_KOMBILOOKUP1
		end
		if player.mo.state == S_PLAY_KOMBILOOKUP1 or player.mo.state == S_PLAY_KOMBILOOKUP2 then
			if not (player.cmd.buttons & BT_CUSTOM1) then
				player.realmo.state = S_PLAY_STND
				continue
			end
			if (player.cmd.buttons & BT_CUSTOM2) then

			end
			if (player.cmd.buttons & BT_JUMP) and not player.kombisuperpeelout and abilityConfig.peelout then
				player.cmd.buttons = $ & ~BT_JUMP
				player.kombisuperpeelout = 1
				S_StartSound(player.realmo, sfx_cdfm11)
			end
		end
		if player.kombisuperpeelout or player.mo.state == S_PLAY_KOMBILOOKUP1 or player.mo.state == S_PLAY_KOMBILOOKUP2 then
			player.cmd.buttons = $ & ~(BT_SPIN | BT_CUSTOM2 | BT_CUSTOM3)
			if player.kombisuperpeelout then
				player.cmd.buttons = $ & ~BT_JUMP
			end
		end
	end
end)

/*
addHook("PlayerThink", function(player)
	if not player.mo return end
	for spindashsect, spindashsfx in ipairs(SpindashSFX) do
		S_StopSoundByID(player.realmo, spindashsfx)
	end
	S_StartSound(player.realmo, K_GetSpindashSFX(player, player.kombispinrev))
	player.kombispinrev = min($ + 2 * FRACUNIT, 8 * FRACUNIT)
	player.realmo.frame = A -- Emulate Sonic Games' decision to reset spindash frames every time you charge
end)
*/

addHook("AbilitySpecial", function(player)  -- unFORTUNATELY SRB2 needs us to use a CA_ constant to utilize this hook so expect bots to instashield at inappropriate times
	if player.mo.skin == "shayde" and not player.powers[pw_shield] and not (player.pflags & PF_THOKKED) then
		local abilityConfig = K_GetShaydeAbilityMap(player) or shaydeAbilityMap["NoLimits"]

		if not abilityConfig or not abilityConfig.instashield then
			if player.kombismwpowerupstate != "small" then
				return
			end
		end

		S_StartSound(player.mo, sfx_s3k42)
		local instashield = P_SpawnMobjFromMobj(player.mo, 0, 0, 0, MT_KMBIINSTA)
		instashield.target = player.mo
		instashield.scale = FixedMul(player.mo.scale, 6*FRACUNIT/5)
		player.kmbiinstaclock = 8
		player.pflags = $ | PF_THOKKED
		return true
	end
end)

addHook("PlayerHeight", function(player)
	if player.realmo.state == S_PLAY_KOMBICROUCH or (player.mo.skin == "shayde" and player.kombismwpowerupstate == "small") or (player.kombi and player.kombi.crouching) then return player.spinheight end
end)

addHook("PlayerCanEnterSpinGaps", function(player) -- just let us use PlayerHeight and be done with it dude
	if player.realmo.state == S_PLAY_KOMBICROUCH or (player.mo.skin == "shayde" and player.kombismwpowerupstate == "small") or (player.kombi and player.kombi.crouching) then return true end
end)

---@param mobj mobj_t
addHook("MobjThinker", function(mobj)
	P_MoveOrigin(mobj, mobj.target.x, mobj.target.y, mobj.target.z-12*FRACUNIT)
end, MT_KMBIINSTA)

addHook("MobjMoveCollide", function(tmthing, thing)
	if not (tmthing.z-FixedMul(18*FRACUNIT, tmthing.scale) > thing.z+thing.height) and not (thing.z-FixedMul(18*FRACUNIT, tmthing.scale) > tmthing.z+tmthing.height) then
		if (thing.valid and (thing.flags & (MF_ENEMY|MF_BOSS|MF_MONITOR) or (thing.flags & MF_PUSHABLE and thing.flags & MF_SHOOTABLE))) and not (thing.flags2 & MF2_FRET) and (tmthing.target.player.pflags & PF_JUMPED) then
			P_DamageMobj(thing, tmthing, tmthing.target)
			if P_MobjFlip(tmthing.target)*tmthing.target.momz < 0 then
				tmthing.target.momz = -$
			end
			if (thing.info.spawnhealth > 1) then
				tmthing.target.momy = -$
				tmthing.target.momx = -$
			end
		end
	end
end, MT_KMBIINSTA)

-- Debug toggle variables for each check
local toggleDistanceCheck = true
local toggleSightCheck = true
local toggleAngleCheck   = true

-- Debug toggle variables for sorting criteria
local toggleSortByWishAngle = false
local toggleSortByPrevAngle = true
local toggleSortByDistance  = true

-- Toggle for snapping to ring when in range
local toggleSnapToRing = true

-- Configuration variables
local lspdrange    = RING_DIST * 12/8
local lspdspeed    = 60 * FRACUNIT
local lspdskin     = "kombi"
local min_rings    = 3
local horizangle   = 75 * FRACUNIT
local vertangle    = (horizangle * 5) / 8

-- LSD fail reasons
local toggleFailReasons = false
local toggleVerboseReasons = true

-- Leniency: number of tics allowed without finding a ring before ending LSD
local leniencyTics = TICRATE/5

local ANG5 = ANG1*5

local function GetDistance(x1, y1, z1, x2, y2, z2)
    return P_AproxDistance(P_AproxDistance(x1 - x2, y1 - y2), z1 - z2)
end

local function NormalizeAngle(angle)
    local full  = 360 * FRACUNIT
    local half  = 180 * FRACUNIT

    local a = angle + half

    a = a % full
    if a < 0 then
        a = a + full
    end

    return a - half
end

local function GetAngleDifference(angle1, angle2)
    return abs(NormalizeAngle(angle1 - angle2))
end

local function IsRingWithinAngle(player, ring)
    local px, py, pz = player.realmo.x, player.realmo.y, player.realmo.z
    local rx, ry, rz = ring.x, ring.y, ring.z

    local hor_angle = AngleFixed(R_PointToAngle2(px, py, rx, ry))
    local dist2d    = R_PointToDist2(px, py, rx, ry)
    local vert_angle = AngleFixed(R_PointToAngle2(dist2d, pz, 0, rz)) - 180 * FRACUNIT
    local player_angle = AngleFixed(player.drawangle)

    local hor_diff = GetAngleDifference(hor_angle, player_angle)
    local vert_diff = abs(vert_angle)

    return hor_diff <= horizangle and vert_diff <= vertangle, hor_diff, vert_diff
end

---@param player player_t
---@param ring mobj_t
local function CanReachRing(player, ring)
    local px, py, pz = player.realmo.x, player.realmo.y, player.realmo.z
    local rx, ry, rz = ring.x, ring.y, ring.z
    local totalDist = GetDistance(px, py, pz, rx, ry, rz)
    if totalDist == 0 then return true end

    local stepSize = player.realmo.radius
    local steps    = totalDist / stepSize
    local tempProbe = P_SpawnMobjFromMobj(player.realmo, 0,0,0, MT_RAY)
    tempProbe.radius  = player.realmo.radius
    tempProbe.height = player.realmo.height
    for i=1,steps do
        local t = i/steps
        local cx, cy, cz = px + t*(rx-px), py + t*(ry-py), pz + t*(rz-pz)
        tempProbe.z = cz
        if not P_CheckPosition(tempProbe, cx, cy) then P_RemoveMobj(tempProbe); return false end
    end
    P_RemoveMobj(tempProbe)
    return true
end

local function IsValidRing(player, mo)
    local px,py,pz = player.realmo.x, player.realmo.y, player.realmo.z

    if toggleDistanceCheck then
        local d = GetDistance(px,py,pz,mo.x,mo.y,mo.z)
        if d > lspdrange then
            local detail = "dist=" .. (d/FRACUNIT) .. " > range=" .. (lspdrange/FRACUNIT)
            return false, "distance", detail
        end
    end

    if toggleSightCheck and not P_CheckSight(player.realmo, mo) then
        return false, "sight", "no line‑of‑sight"
    end

    if toggleAngleCheck then
        local ok, hdiff, vdiff = IsRingWithinAngle(player, mo)
        if not ok then
            local detail = "hor_diff=" .. (hdiff/FRACUNIT) .. " degrees (max=" .. (horizangle/FRACUNIT) .. " degrees), " ..
                           "vert_diff=" .. (vdiff/FRACUNIT) .. " degrees (max=" .. (vertangle/FRACUNIT) .. " degrees)"
            return false, "angle", detail
        end
    end

    if not CanReachRing(player, mo) then
        return false, "path", "obstacle in path"
    end

    return true, nil, nil
end

local function FindClosestRingRelaxedDistance(player)
    local closest = nil
    local closestDist = (lspdrange * 3) / 2 + FRACUNIT
    local px,py,pz = player.realmo.x, player.realmo.y, player.realmo.z

    searchBlockmap("objects", function(_,mo)
        if not mo.valid or mo.health<=0 or not (mo.type==MT_RING or mo.type==MT_COIN or mo.lightspeeddashable) then return end

        local d = GetDistance(px,py,pz,mo.x,mo.y,mo.z)
        if d <= lspdrange * 2 and d < closestDist then
            closest = mo
            closestDist = d
        end
    end, player.realmo, px-lspdrange*2,px+lspdrange*2,py-lspdrange*2,py+lspdrange*2)

    return closest, closestDist
end

local function CompareRings(a,b,player,px,py,pz)
    local wishdir = AngleFixed(player.kmbiwishdir)
    local wa = GetAngleDifference(a.hor_angle, wishdir)
    local wb = GetAngleDifference(b.hor_angle, wishdir)
    if toggleSortByWishAngle and wa~=wb then return wa<wb end
    if toggleSortByPrevAngle then
        local prev = player.realmo
        local pa = GetAngleDifference(AngleFixed(R_PointToAngle2(prev.x,prev.y,a.mo.x,a.mo.y)), a.hor_angle)
        local pb = GetAngleDifference(AngleFixed(R_PointToAngle2(prev.x,prev.y,b.mo.x,b.mo.y)), b.hor_angle)
        if pa~=pb then return pa<pb end
    end
    if toggleSortByDistance then
        return GetDistance(px,py,pz,a.mo.x,a.mo.y,a.mo.z) < GetDistance(px,py,pz,b.mo.x,b.mo.y,b.mo.z)
    end
    return wa<wb
end

local function FindClosestRing(player)
    local rings = {}
    local fail = { distance = {}, sight = {}, angle = {}, path = {} }
    local px,py,pz = player.realmo.x, player.realmo.y, player.realmo.z

    searchBlockmap("objects", function(_,mo)
        if not mo.valid or mo.health<=0 or not (mo.type==MT_RING or mo.type==MT_COIN or mo.lightspeeddashable) then return end

        local ok, reason, detail = IsValidRing(player, mo)
        if ok then
            table.insert(rings, {
              mo        = mo,
              hor_angle = AngleFixed(R_PointToAngle2(px,py,mo.x,mo.y)),
              hor_angle_t = R_PointToAngle2(px,py,mo.x,mo.y)
            })
        elseif toggleFailReasons then
            if toggleVerboseReasons and detail then
                table.insert(fail[reason], detail)
            else
                fail[reason] = (fail[reason] or 0) + 1
            end
        end
    end, player.realmo, px-lspdrange,px+lspdrange,py-lspdrange,py+lspdrange)

    if #rings == 0 then
        if toggleVerboseReasons then
            for reason, list in pairs(fail) do
                if #list > 0 then
                    print("  Failed " .. reason .. " checks:")
                    for _, msg in ipairs(list) do
                        print("    - " .. msg)
                    end
                end
            end
        else
            for reason, count in pairs(fail) do
                print("  " .. reason .. ": " .. count)
            end
        end
        return nil
    end

    table.sort(rings, function(a,b) return CompareRings(a,b,player,px,py,pz) end)
    return rings[1].mo, rings[1].hor_angle, rings[1].hor_angle_t
end

local function P_LightDash(source)
    local dest = source.tracer if not dest then return end
    local d = GetDistance(source.x,source.y,source.z,dest.x,dest.y,dest.z)
    if d<1 then d=1 end
	local thok = P_SpawnMobjFromMobj(source, source.momx / -3, source.momy / -3, source.momz / -3, MT_THOK)
    thok.color = source.color
	local thok = P_SpawnMobjFromMobj(source, source.momx * 2 / -3, source.momy * 2 / -3, source.momz * 2 / -3, MT_THOK)
    thok.color = source.color
	source.momx = FixedMul(FixedDiv(dest.x-source.x,d), lspdspeed)
    source.momy = FixedMul(FixedDiv(dest.y-source.y,d), lspdspeed)
    source.momz = FixedMul(FixedDiv(dest.z-source.z,d), lspdspeed)
    source.player.drawangle = R_PointToAngle2(0,0,source.momx,source.momy)
	thok = P_SpawnMobjFromMobj(source, 0, 0, 0, MT_THOK)
    thok.color = source.color
end

local function P_LookForRings(player)
    local closest, hor_angle, hor_angle_raw = FindClosestRing(player)
    local px,py,pz = player.realmo.x, player.realmo.y, player.realmo.z
    local timers = player.kombi.lsdclocks

    if closest then
		if player.realmo.tracer ~= closest then
			local dist2d = R_PointToDist2(px,py,closest.x,closest.y)
			local pitch = R_PointToAngle2(dist2d, 0, 0, closest.z - pz)
			local hor_angle_raw = R_PointToAngle2(px,py,closest.x,closest.y)

			player.lastAngle = hor_angle_raw
			player.lastPitch = pitch
		end

        if toggleSnapToRing and GetDistance(px,py,pz,closest.x,closest.y,closest.z) <= closest.radius then
            player.realmo.x,player.realmo.y,player.realmo.z = closest.x,closest.y,closest.z
        end

        player.realmo.tracer = closest
        timers.dashTimer = TICRATE
        player.ringSearchTicsLeft = leniencyTics
        player.usedRelaxedSearch = false -- Reset flag when we find a normal ring
        P_ResetPlayer(player)
        player.realmo.state = S_PLAY_FALL
        P_ResetScore(player)
        P_LightDash(player.realmo)
    else
        -- If no immediate ring found and we haven't used relaxed search yet, try relaxed distance
        if not player.usedRelaxedSearch then
            local relaxedRing, relaxedDist = FindClosestRingRelaxedDistance(player)
            if relaxedRing then
                -- Found a ring in relaxed range, aim towards it
                local dist2d = R_PointToDist2(px,py,relaxedRing.x,relaxedRing.y)
                local pitch = R_PointToAngle2(dist2d, 0, 0, relaxedRing.z - pz)
                local relaxed_hor_angle_raw = R_PointToAngle2(px,py,relaxedRing.x,relaxedRing.y)
                
                player.lastAngle = relaxed_hor_angle_raw
                player.lastPitch = pitch
                player.realmo.tracer = relaxedRing
                player.usedRelaxedSearch = true -- Mark that we've used the relaxed search
                
                -- Continue dash with relaxed target
                timers.dashTimer = TICRATE
                player.ringSearchTicsLeft = leniencyTics
                P_ResetPlayer(player)
                player.realmo.state = S_PLAY_FALL
                P_ResetScore(player)
                P_LightDash(player.realmo)
                return
            end
        end

        -- If we get here, no ring was found (even with relaxed search) or we already used relaxed search
        -- no ring to aim at: keep using the last saved ring-direction.
        -- fall back to the original kmbiwishdir (initial dash) or current angle only if needed.
        local yaw   = player.lastAngle
                        or player.kmbiwishdir
                        or player.realmo.angle
		print(yaw, yaw/FRACUNIT, AngleFixed(yaw)/FRACUNIT)
        local pitch = player.lastPitch
                        or 0

        player.realmo.angle     = yaw
        player.drawangle        = yaw

        -- now shoot off exactly at that yaw/pitch
        local spd = lspdspeed
        player.realmo.momx = FixedMul(cos(yaw), FixedMul(spd, cos(pitch)))
        player.realmo.momy = FixedMul(sin(yaw), FixedMul(spd, cos(pitch)))
        player.realmo.momz = FixedMul(spd, sin(pitch))

        player.ringSearchTicsLeft = (player.ringSearchTicsLeft or leniencyTics) - 1
        if player.ringSearchTicsLeft <=0 then
            local t = player.kombi.lsdclocks
            t.lsdHoldTimer, t.spindashHoldTimer, t.dashTimer = 0, 0, nil
            player.attackdown = false
            player.pflags = player.pflags & ~PF_THOKKED
		player.powers[pw_strong] = $ & ~(STR_ATTACK | STR_ANIM)
            return
        end
    end
end

addHook("PlayerThink", function(player)
    if not player.mo then return end
    local t = player.kombi.lsdclocks

    -- cancel if not Kombi or ineligible
    if player.realmo.skin~=lspdskin or player.exiting or P_PlayerInPain(player) or player.climbing or player.powers[pw_carry] then
        t.dashTimer = nil
        player.usedRelaxedSearch = nil -- Clear flag when dash ends
        return
    end

    -- countdown lsdHoldTimer (for Light-Speed Dash)
    if t.lsdHoldTimer>0 then  -- Changed from: t.holdTimer>0
        if not (player.cmd.buttons & BT_SPIN) then
            if t.lsdHoldTimer == 0 then  -- Changed from: t.holdTimer == 0
                t.dashable = true
                player.pflags = player.pflags & ~PF_STARTDASH
                player.isspindashing = false
                player.realmo.state = S_PLAY_STND
                S_StartSound(player.mo, sfx_sready)
            end
        end
    end

    -- activate light-speed dash
    if t.dashable and not (player.cmd.buttons & BT_SPIN) then
        S_StartSound(player.realmo, sfx_lspdst)
        S_StartSound(player.realmo, sfx_slspgo)
        t.dashTimer = LIGHTSPEED_DASH_DURATION
		player.powers[pw_strong] = $ | STR_ATTACK | STR_ANIM
        t.dashable = false
        player.kmbiwishdir = player.realmo.angle
        -- record aim for initial dash
        player.lastAngle = player.realmo.angle
        player.lastPitch = 0
        player.usedRelaxedSearch = false -- Initialize flag when dash starts
    end

    -- process dash movement
    if t.dashTimer and t.dashTimer>0 then
        t.dashTimer = t.dashTimer -1
        P_LookForRings(player)
		player.powers[pw_strong] = $ | STR_ATTACK | STR_ANIM
        player.powers[pw_flashing] = 1
        if not S_SoundPlaying(player.mo, sfx_lspdst) and not S_SoundPlaying(player.mo, sfx_lspdlo) then
            S_StartSound(player.realmo, sfx_lspdlo)
        end
    end
end)