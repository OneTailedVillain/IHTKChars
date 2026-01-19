-- begrudgingly adding support for VSCode because Ninja Kirby exists (more like MIDja Kir
freeslot("S_PLAY_SLAM","S_PLAY_SPINJUMP","S_FLUDDWATER","MT_FLUDDWATER","SPR2_SLAM","SPR2_WAL1",
"SPR2_SLID","S_BIONIK_SLIDESTART","S_BIONIK_SLIDE","sfx_sajum2",
"sfx_swsjmp","sfx_kmspin","sfx_kmwkik","sfx_kwskid",
"sfx_m64unh","sfx_m64doh","sfx_m64oof",
"sfx_kmbip0","sfx_kmbip1",
"sfx_wlslid","sfx_wlroll",
"sfx_sas3k",
"sfx_sakgli", "sfx_sakgls")

local newindexcache = {}


local baseKombi = {
	walljump = false,
	wallkicks = 0,
	collidewall = 0,
	wallkicking = 0,
	mmxdashangle = 0,
	hoverframes = TICRATE,
	hasresultsopen = false,
	dontholdusup = false,
	portalexiting = false,
	modsupport = {
		facciolophase = 0,
	},
	lsdclocks = {
		holdTimer = 0,	    -- countdown until dashable
		dashTimer = 0,	    -- pre-dash thrust duration
		dashable = false,	-- whether light-speed dash is available
	},
	sms = {
		waterVal = 100 * FRACUNIT,
		waterObj = nil,
		rocketCharge = 0,
		FLUDDUnusable = false,
	},
	zelda = {
		inv = {},
		keyItems = {},
		selected = 1,
		parryclock = 0,
		rafting = false,
	},
	buttonHints = {
		spin = "---",
		custom1 = "---",
		jump = "---",
	},
	hudstopwatchpos = {
		x = 0,
		y = 0,
		scale = FRACUNIT,
		onscreen = true
	},
	drowning = {
		underwatertime = 0,
		nextgasp = 0,
		gasps = 0,
	},
	speedcap = false,
	health = 8,
	minihearts = 0,
	maxhealth = 8,
}

local function defineButtonHint(player, button, hint)
	if not player or not player.valid then return end
	player.kombi.buttonHints = player.kombi.buttonHints or {}
	player.kombi.buttonHints[button] = hint
end

mobjinfo[MT_FLUDDWATER] = {
	spawnstate = S_FLUDDWATER,
	spawnhealth = 1000,
	deathstate = S_FLUDDWATER,
	radius = mobjinfo[MT_RING].radius,
	height = mobjinfo[MT_RING].height,
	dispoffset = 4,
	flags = MF_SCENERY|MF_MISSILE|MF_SLIDEME,
}

states[S_FLUDDWATER] = {
	sprite = SPR_RING,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 3,
	var2 = 2,
	nextstate = S_FLUDDWATER,
}

states[S_PLAY_SLAM] = {
	sprite = SPR_PLAY,
	frame = SPR2_SLAM,
	tics = -1,
	nextstate = S_PLAY_SLAM,
}
states[S_BIONIK_SLIDESTART] = {
	sprite = SPR_PLAY,
	frame = FF_ANIMATE|SPR2_SLID,
	tics = -1,
	var1 = 3,
	var2 = 1,
	nextstate = S_BIONIK_SLIDE,
}
states[S_BIONIK_SLIDE] = {
	sprite = SPR_PLAY,
	frame = SPR2_SLID,
	tics = -1,
	nextstate = S_PLAY_SLAM,
}
spr2defaults[SPR2_SLAM] = SPR2_ROLL
spr2defaults[SPR2_SLID] = SPR2_ROLL
states[S_PLAY_SPINJUMP] = {
	sprite = SPR_PLAY,
	frame = SPR2_STND,
	tics = -1,
	nextstate = S_PLAY_SPINJUMP,
}

---@param player player_t
addHook("PlayerSpawn", function(player)
	player.slamstate = 0
	player.spinangle = 0
	player.instad = false
	player.spinjumping = false

	-- player.kombi should ALWAYS exist past this point
	if not player.kombi then
		if kombi.charDefs[player.mo.skin] and player.lives == 3 then
			player.lives = 5
		end
	end
	player.kombi = {}
	setmetatable(player.kombi, {
		__index = baseKombi
	})
	player.kombi.didVoice = false

	local charDef       = kombi.charDefs[player.mo.skin]
	if not charDef then return end

	local initFuncs     = kombi.initHealthFuncs[charDef.gameID]
	local miniHeartInit = initFuncs.minihearts
	local maxHealthInit = initFuncs.maxhealth
	local healthInit    = initFuncs.health
	print(type(miniHeartInit))
	if type(miniHeartInit) == "function" then
		player.kombi.minihearts =  miniHeartInit(player)
	else
		player.kombi.minihearts = miniHeartInit
	end
	player.kombi.maxhealth = type(maxHealthInit) == "function" and maxHealthInit(player) or maxHealthInit
	player.kombi.health = type(healthInit) == "function" and healthInit(player) or healthInit

	player.kombi.portalexiting = false
end)

---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not player.kombi then return end
	if not kombi.charDefs[player.mo.skin] then return end
	if not (kombi.charDefs[player.mo.skin].physFlags & kombi.MSE.SA1JUMPRECOVER) then return end
	
	if not P_IsObjectOnGround(player.mo) and not player.kombi.forceHover and ((player.pflags & PF_JUMPED) and not (player.pflags & PF_STARTJUMP)) then
		player.kombi.hoverframes = 0
		return
	end

	if (player.mo.eflags & MFE_JUSTHITFLOOR) then
		player.kombi.hoverframes = TICRATE
		player.kombi.forceHover = false
	end

	-- If holding jump and you still have hover frames...
	if not P_IsObjectOnGround(player.mo) and ((player.cmd.buttons & BT_JUMP) or player.kombi.forceHover) and player.kombi.hoverframes then
		-- Reduce the pull gravity has on you
		player.mo.momz = $ - P_GetMobjGravity(player.mo)*3/8
		player.kombi.hoverframes = $ - 1
	end
end)

sfxinfo[sfx_swsjmp].caption = 'Spinjump'
sfxinfo[sfx_kmspin].caption = 'Boosted Spinjump'
sfxinfo[sfx_kmwkik].caption = 'Wallkick'
sfxinfo[sfx_m64unh].caption = "Unh!"
sfxinfo[sfx_m64doh].caption = "D'oh!"
sfxinfo[sfx_m64oof].caption = "Oof!"
sfxinfo[sfx_kmbip0].caption = "Eh..!"
sfxinfo[sfx_kmbip1].caption = "Hup!"

---@param player player_t
addHook("AbilitySpecial", function(player)
	if not (player.valid and player.realmo and player.realmo.valid) then return end
	if (player.pflags & PF_THOKKED) then return end

	if player.realmo.skin == "tynker" then
		return true
	end

	if player.realmo.skin == "kombi" and player.charability ~= CA_HOMINGTHOK then
		if player.kombi.collidewall then return true end
		player.pflags = player.pflags | PF_THOKKED
		if not srb2p then
			player.powers[pw_strong] = STR_STOMP|STR_ANIM
		end
		player.spinjumping = true
		player.kombi.spinabil = nil -- reset this
		player.realmo.state = S_PLAY_SPINJUMP

		-- Calculate extra boost based on player's speed
		local speedFactor = FRACUNIT/10
		local extraBoost = FixedMul(player.speed, speedFactor)

		if player.kombi.usedShield or not ((player.powers[pw_shield] & SH_NOSTACK) & SH_ARMAGEDDON == 2) then
			P_SetObjectMomZ(player.realmo, 12*FRACUNIT + extraBoost, player.realmo.momz * P_MobjFlip(player.mo) > 0)
			S_StartSound(player.realmo, sfx_swsjmp)
		else
			P_SetObjectMomZ(player.realmo, 20*FRACUNIT + extraBoost, player.realmo.momz * P_MobjFlip(player.mo) > 0)
			S_StartSound(player.realmo, sfx_kmspin)
		end
		return true
	else
		player.kombi.homingtrick = true
	end

	if player.realmo.skin == "bionik" then
		if not player.kombimm then return end
		player.kombimm.hovering = true
	end

	if player.realmo.skin == "stryke" then
		if player.kombi.antiglideclock > 0 then
			return true
		end
		S_StartSound(player.mo, sfx_sakgls)
		S_StartSound(player.mo, sfx_sakgli)
	end
end)

local maxaerialspin = 2*TICRATE

---@param player player_t
---@return boolean|nil
addHook("SpinSpecial", function(player)
	local mo = player.mo
	if player.realmo.skin == "tynker" and player.kombi.sms.waterVal > 0 and not player.kombidontusefludd then
		player.kombi.sms.waterObj = P_SpawnMobjFromMobj(player.realmo, 0, 0, player.mo.height*2, MT_FLUDDWATER)
		player.kombi.sms.waterObj.fuse = 35  -- speed should ALWAYS be 36*FRACUNIT
		player.kombi.sms.waterVal = $ - (1*FRACUNIT/6)
		player.kombi.sms.waterObj.target = player.mo
		if not player.kombigrounded then
			if player.realmo.momz <= FRACUNIT*2 then
				P_SetObjectMomZ(player.realmo, FRACUNIT*2, player.realmo.momz <= FRACUNIT*2)
			end
			P_SetObjectMomZ(player.kombi.sms.waterObj, -36*FRACUNIT, false)
		elseif player.speed < 5*FRACUNIT then
			player.pflags = $|PF_FULLSTASIS
			player.kombi.sms.rocketCharge = ($ or 0)+1
			if player.kombi.sms.rocketCharge >= TICRATE then
				P_SetObjectMomZ(player.realmo, FRACUNIT*45, false)
				player.kombi.sms.FLUDDUnusable = true
				player.kombi.sms.rocketCharge = nil
			end
		else
			player.kombi.sms.waterObj.momx = cos(player.realmo.angle)*(36*FRACUNIT)
			player.kombi.sms.waterObj.momy = sin(player.realmo.angle)*(36*FRACUNIT)
		end
		return true
	end
	if player.realmo.skin == "stryke" then
		return true -- don't do the thing we specifically told you to do seconds earlier because we're evil actually (pull this stunt to add basic foxBot compat)
	end
	if player.realmo.skin == "bionik" and ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo)) and player.kombimm and not player.kombimm.sliding then
		S_StartSound(player.mo, sfx_s3k98)
		S_StartSound(player.mo, sfx_thok)
		P_Thrust(player.mo, player.mo.angle, 5*FRACUNIT)
		player.pflags = $|PF_SPINNING
		player.mo.state = S_BIONIK_SLIDESTART
		player.kombimm.sliding = true
		return true
	end
	if player.realmo.skin == "kombi" and not ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo)) and not player.kombi.bouncedelay then
		if (player.lastbuttons & BT_SPIN) then return end
		P_SetObjectMomZ(player.realmo, -30*FRACUNIT, false)
		S_StartSound(mo, sfx_thok)
		player.kombi.bouncedelay = INT32_MAX
		player.kombi.spinabil = "rico"
	end
end)

local slideStates = {
	S_BIONIK_SLIDESTART = true,
	S_BIONIK_SLIDE = true,
}
local slideSpeedLimit = FRACUNIT*5
kombi.maxHoverTime = 5*TICRATE

-- Bionik-specific thinker
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if player.mo.skin != "bionik" then return end
	if not player.kombimm then return end
	local mm  = player.kombimm

	local mo = player.mo
	local targetAngle = AngleFixed(mo.angle) -- Player's wishdir
	local velX, velY = mo.momx, mo.momy
	local speed = FixedHypot(velX, velY)

	local onground = ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo))

	-- JUMP ABILITY:
	-- Hover
	-- You can hover for ~5 seconds, if you attempt to hover past that, you overheat and lose altitude.
	if mm.hovering and (player.cmd.buttons & BT_JUMP) and not onground then
		if mm.hovertime == nil then
			mm.hovertime = kombi.maxHoverTime
		end
		mm.hovertime = ($ or 1) - 1
		local potentialmomz
		if mm.hovertime <= 0 then
			potentialmomz = max((player.realmo.momz - (P_GetMobjGravity(player.mo)/6)), -FRACUNIT*8)
			mm.overheated = true
		else
			potentialmomz = (speed < 10 * player.realmo.scale) and (speed - 10 * player.realmo.scale) / 5 or 0
		end

		if potentialmomz ~= nil and P_MobjFlip(player.realmo) * player.realmo.momz < potentialmomz then
			player.realmo.momz = P_MobjFlip(player.realmo) * potentialmomz
		end

		if (player.charflags & SF_DASHMODE) and player.dashmode >= DASHMODE_THRESHOLD then
			mo.state = S_PLAY_DASH
		elseif speed >= skins[player.mo.skin].runspeed then
			mo.state = S_PLAY_FLOAT_RUN
		elseif speed > 0 then
			mo.state = S_PLAY_FLOAT
		end

		player.pflags = $ & ~(PF_SPINNING|PF_JUMPED)
	else
		if mm.hovering then
			mm.hovering = false
			if player.mo.momz > 0 then
				player.mo.state = S_PLAY_SPRING
			else
				player.mo.state = S_PLAY_FALL
			end
		end
		if mm.hovertime == nil then
			mm.hovertime = kombi.maxHoverTime
		end
		if mm.hovertime < kombi.maxHoverTime then
			if not mm.overheated then
				if onground or (leveltime % 2 == 0) then
					mm.hovertime = $ + 1
				end
			else
				if leveltime % 3 == 0 then
					mm.hovertime = $ + 1
				end
			end
		end

		if mm.overheated and mm.hovertime >= kombi.maxHoverTime/4 then
			mm.overheated = false
		end
	end

	if mm.overheated and (leveltime % (8 * (mm.hovertime == 0 and 1 or 2)) == 0) then
		local exp = P_SpawnMobjFromMobj(mo, 0, 0, 0, MT_BOSSEXPLODE)
		S_StartSound(mo, sfx_s1c4)
		exp.dispoffset = 100
	end

	-- Current movement angle
	local movementAngle = AngleFixed(R_PointToAngle2(0, 0, velX, velY))

	-- Angle difference
	local angleDiff = abs(targetAngle - movementAngle)
	if angleDiff > 180*FRACUNIT then
		angleDiff = 360*FRACUNIT - angleDiff
	end

	-- Normalize to 1 - 0.5
	local scale = FRACUNIT - FixedDiv(angleDiff, 360*FRACUNIT)

	-- I don't know how to set specific normalization so, go `my hack`
	scale = max($-(FRACUNIT/8), 0)

	-- Apply the scaling to player speed
	local truespeed = FixedMul(speed, scale)

	-- Sliding state checks
	if player.realmo.state == S_BIONIK_SLIDE or player.realmo.state == S_BIONIK_SLIDESTART then
		if speed <= slideSpeedLimit then
			mo.state = S_PLAY_ROLL
			mm.sliding = false
		end
	else
		if mm.sliding and player.realmo.state == S_PLAY_JUMP then
			P_InstaThrust(mo, mo.angle, truespeed)
			S_StopSoundByID(mo, sfx_jump)
			P_Thrust(mo, mo.angle, 10 * FRACUNIT)
			S_StartSound(mo, sfx_sajum2)
			player.pflags = $ & ~PF_SPINNING
		end
		mm.sliding = false
	end

	if mm.sliding then
		player.powers[pw_strong] = $|STR_SPIKE
		mm.unslide = false
	elseif not mm.unslide then
		player.powers[pw_strong] = $&~STR_SPIKE
		mm.unslide = true
	end
end)

---@param player player_t
addHook("PlayerCanEnterSpinGaps", function(player)
	if player.mo.kombislopetimer and player.mo.kombislopetimer >= 10 then
		return true
	end
end)

---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if player.mo.skin != "stryke" then return end

	player.kombi.antiglideclock = ($ or 1) - 1

	local isFlipped = P_MobjFlip(player.mo) < 1

	if (player.pflags & PF_GLIDING) then
		local minMomZ = FixedMul(-2*FRACUNIT, player.mo.scale)

		if player.mo.momz*P_MobjFlip(player.mo) < minMomZ then
			P_SetObjectMomZ(player.mo, minMomZ)
		end

		if not S_SoundPlaying(player.mo, sfx_sakgli) then
			S_StartSound(player.mo, sfx_sakgli)
		end

		if not (player.cmd.buttons & BT_JUMP)
		then
			player.pflags = $ & ~(PF_GLIDING|PF_THOKKED)
			player.mo.state = S_PLAY_ROLL
			player.kombi.antiglideclock = 25
			S_StopSoundByID(player.mo, sfx_sakgli)
		end

		if ((not isFlipped and player.mo.z == player.mo.floorz)
		or (isFlipped and player.mo.z + player.mo.height == player.mo.ceilingz))
		then
			player.skidtime = 0
			player.pflags = $ & ~(PF_GLIDING|PF_JUMPED|PF_NOJUMPDAMAGE)
			if player.speed == player.runspeed then
				player.mo.state = S_PLAY_RUN
			elseif abs(player.speed) > 0 then
				player.mo.state = S_PLAY_WALK
			else
				player.mo.state = S_PLAY_STND
			end
			S_StopSoundByID(player.mo, sfx_s3k7e)
			S_StopSoundByID(player.mo, sfx_sakgli)
		end
	else
		S_StopSoundByID(player.mo, sfx_sakgli)
	end
end)

---@param thing mobj_t
---@param tmthing mobj_t
local function setsloperoll(thing,tmthing)
	if tmthing.type == MT_PLAYER then
		if tmthing.z + tmthing.height > thing.z and tmthing.z < thing.z + thing.height then -- are we *actually* touching this, or is the game pulling our leg? Please god why does the game have to do this to me
			tmthing.player.kombi.slopespeed = 5*thing.info.damage/6
		end
	end
end

addHook("MobjCollide", setsloperoll, MT_REDHORIZ)
addHook("MobjCollide", setsloperoll, MT_YELLOWHORIZ)
addHook("MobjCollide", setsloperoll, MT_BLUEHORIZ)

local function P_SmokeRing(player, rings, cmomz, spawncenter)
	local kombiburstang = player.realmo.angle
	if not rings then return end-- "You can't do anything, so don't even try." ("Sonic, dead or alive, is m-m-mine.")
	local zoffset = spawncenter and player.mo.height or 0 -- offset by playerheight always brings it to our center
	for i = 1, rings do
		local ringburst = P_SpawnMobjFromMobj(player.realmo, 0, 0, zoffset, MT_ARIDDUST)
		ringburst.angle = kombiburstang
		ringburst.fuse = 1*TICRATE
		ringburst.momx = FixedMul(cos(ringburst.angle),FixedMul(FixedMul(2*FRACUNIT, FRACUNIT + FixedDiv(player.losstime<<FRACBITS, 10*TICRATE<<FRACBITS)), player.mo.scale))
		if not (twodlevel or (player.mo.flags2 & MF2_TWOD)) then
			ringburst.momy = FixedMul(sin(ringburst.angle),FixedMul(FixedMul(2*FRACUNIT, FRACUNIT + FixedDiv(player.losstime<<FRACBITS, 10*TICRATE<<FRACBITS)), player.mo.scale))
		end
		ringburst.momz = cmomz or 0
		kombiburstang = $+FixedAngle(FRACUNIT*360/rings)
	end
end

local function setTwirlStatus(player, hForce, vForce, springAngle)
	local shouldFlip
	if vForce < 0 then
		vForce = $ * -1
		shouldFlip = true
	end
    local pitch       = ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, cos(springAngle)), vForce)
    local roll        = ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, sin(springAngle)), vForce)

    if K_GetSetting(player, "cdTwirl")
    then
        player.kombispringtwirl = true
    else
        player.kombispringtwirl = nil
    end

    if K_GetSetting(player, "sa1SpringBehavior") then
        player.kombi.springpitch = pitch
        player.kombi.springroll  = roll
		player.kombitwirlangle   = springAngle
		if shouldFlip then player.kombi.springpitch = $ + ANGLE_180 end
    end
end

---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not kombi.charDefs[player.mo.skin] then return end
	if player.mo.skin == "tynker" and not (player.cmd.buttons & BT_SPIN) then
		player.kombi.sms.rocketCharge = nil
		player.kombi.sms.FLUDDUnusable = nil
	end
	if player.kombi.forcespring then
		player.kombi.forcespring = not P_IsObjectOnGround(player.mo) and $ - 1 or 0
	end
	if player.kombi.forcespring and (player.mo.state == S_PLAY_FALL or player.mo.state == S_PLAY_JUMP) then
		player.mo.state = S_PLAY_SPRING
	end
	if player.kombi.letsgogolfing and player.mo.state == S_PLAY_ROLL then
		player.pflags = $ & ~PF_THOKKED
		player.mo.state = S_PLAY_SPRING
		setTwirlStatus(player, mobjinfo[MT_GOLF].damage, mobjinfo[MT_GOLF].mass, player.kombi.letsgogolfing.angle)
		player.kombi.letsgogolfing = nil
	end
	if player.kombispringtwirl then
		if player.mo.state != S_PLAY_SPRING then
			player.kombispringtwirl = nil
			player.kombitwirlangle = nil
			player.springangle = nil
			player.mo.pitch = 0
			player.kombi.pitch = 0
		return end
		if player.drawangle != player.kombitwirlangle and player.springangle == nil then -- SPECIFICALLY nil.
			player.springangle = player.drawangle
			player.mo.dashangle = player.springangle
		end
		player.kombitwirlangle = ($ or player.drawangle)+ANG10 -- this looks nicer than what SCD had its twirling look like
		player.drawangle = player.kombitwirlangle
	end
	if player.panim == PA_SPRING then
		player.mo.pitch = player.kombi.springpitch or 0
		player.mo.roll = player.kombi.springroll or 0
	elseif not P_IsObjectOnGround(player.mo) or player.walljump then
		player.mo.pitch = 0
		player.mo.roll = 0
		player.kombi.springpitch = 0
		player.kombi.springroll = 0
	end
end)

local kombigroundhittimer = TICRATE/5

local dontswitch = {
	[S_PLAY_GLIDE] = true,
	[S_PLAY_PAIN] = true,
	[S_PLAY_DEAD] = true,
	[S_PLAY_DRWN] = true,
	[S_PLAY_ROLL] = true,
	[S_PLAY_JUMP] = true,
	[S_BIONIK_SLIDESTART] = true,
	[S_BIONIK_SLIDE] = true,
	[S_PLAY_FLOAT_RUN] = true,
	[S_PLAY_FLOAT] = true,
}

-- Ground and Jump State
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end

	if P_IsObjectOnGround(player.realmo) then
		player.spinjumping = false
		player.instad = false
		player.kombi.grounded = true
	else
		if kombi.charDefs[player.mo.skin] then
			if not (player.pflags & PF_JUMPED) and not player.powers[pw_carry] then
				player.pflags = $|PF_JUMPED
				if not (player.pflags & PF_SPINNING) then
					player.pflags = $|PF_NOJUMPDAMAGE
				end
				if not dontswitch[player.mo.state] then
					if player.mo.momz > 0 then
						player.mo.state = S_PLAY_SPRING
					else
						player.mo.state = S_PLAY_FALL
					end
				end
			end
		end
		player.kombi.grounded = false
	end
end)

-- Run-on-Water Flag Setup
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not kombi.charDefs[player.mo.skin] then return end
	if not (kombi.charDefs[player.realmo.skin].extraFlags & kombi.MSE.RUNONWATER) then return end
	if (FixedHypot(player.rmomx, player.rmomy) >= 40*FRACUNIT) and
		 (FixedDiv(player.mo.momz, player.mo.scale) == 0*FRACUNIT) or
		 (gamemap .. " " .. G_BuildMapTitle(gamemap) == "746 Mindscape Zone") then
		player.charflags = $|SF_RUNONWATER
	elseif not (skins[player.mo.skin].flags & SF_RUNONWATER) then
		player.charflags = $&~SF_RUNONWATER
	end
end)

-- SMW Item Use
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	local xtraflag = kombiSMWItems[player.kombi.smwpowerupstate].allowfirebutton and BT_ATTACK or 0
	if kombi.getGameID(player.mo.skin) == "smw" and (player.cmd.buttons & (BT_CUSTOM2|xtraflag)) and
		 K_GetSetting(player, "enableHealthSystem") and kombiSMWItems[player.kombi.smwpowerupstate].usefunc then
		kombiSMWItems[player.kombi.smwpowerupstate].usefunc(player)
	end
end)

---@param player player_t
local function K_UseShield(player)
	if player.mo.skin != "kombi" then return end
	local curShield = player.powers[pw_shield] & SH_NOSTACK
	if curShield == SH_FLAMEAURA then
		player.kombicustomshieldabil = maxaerialspin
		player.realmo.state = S_PLAY_SPINDASH
		player.drawangle = player.realmo.angle
		player.kombifirespinangle = player.realmo.angle
		player.kombipreuseangle = nil
		player.storemom = FixedHypot(player.mo.momx, player.mo.momy)
		player.mo.momx = 0
		player.mo.momy = 0
		player.mo.momz = 0
		S_StartSound(player.realmo, sfx_spndsh)
	elseif curShield == SH_ATTRACT then
		local myTarget = P_LookForEnemies(player)
		if myTarget then
			player.pflags = $|PF_JUMPED
			player.pflags = $ & ~(PF_NOJUMPDAMAGE)
			P_SetOrigin(player.mo, myTarget.x, myTarget.y, myTarget.z + myTarget.height / 2)
			P_FlashPal(player, 1, 5)
			P_SetObjectMomZ(player.realmo, FRACUNIT*53/5)
		else
			-- SA1's Targetless Homing Attack
			P_InstaThrust(player.mo, player.mo.angle, player.actionspd*2/3)
			S_StartSound(player.mo, sfx_thok)
			player.mo.state = S_PLAY_FALL
			player.pflags = $|PF_NOJUMPDAMAGE
			player.kombi.thoktrailclock = TICRATE/3
			player.mo.momz = $/2
			player.kombi.usedShield = true
		end
	elseif curShield == SH_WHIRLWIND then
		player.storemom = FixedHypot(player.mo.momx, player.mo.momy)
		player.kombicustomshieldabil = TICRATE
	elseif curShield == SH_ELEMENTAL then
		S_StartSound(player.realmo, sfx_thok)
		S_StartSound(player.mo, sfx_s3k43)
		P_InstaThrust(player.realmo, player.realmo.angle, FRACUNIT*106/5)
		P_SetObjectMomZ(player.realmo, -FRACUNIT*106/5)
		player.pflags = $|PF_SPINNING|PF_STARTDASH
		player.kombi.lsdclocks.holdTimer = 999*TICRATE
		player.kombi.usedShield = true
	elseif curShield == SH_ARMAGEDDON then
		-- Vanilla-ish behavior
		A_OldRingExplode(player.mo, MT_SONIC3KBOSSEXPLODE)
		P_BlackOw(player)
		P_SetObjectMomZ(player.mo, 12*FRACUNIT)
		player.kombi.usedShield = true

		-- Pseudo-Jump
		player.kombispringtwirl = true
		player.kombi.forceHover = true
		player.kombi.hoverframes = TICRATE
		player.mo.state = S_PLAY_SPRING
	elseif curShield & SH_FORCE then
		-- Vanilla behavior
		player.mo.momx = 0
		player.mo.momy = 0
		player.mo.momz = 0
		S_StartSound(player.mo, sfx_ngskid)
		-- can't find a way to genuinely get these to behave without
		-- the proper flags, so you'll have to deal with this
		player.pflags = $|PF_SHIELDABILITY
		player.kombi.usedShield = true
	elseif curShield == SH_BUBBLEWRAP then
		-- Vanilla behavior
		player.mo.momx = $/3
		player.mo.momy = $/3
		P_SetObjectMomZ(player.mo, -24*FU)
		S_StartSound(player.mo,sfx_s3k44)
		player.mo.state = S_PLAY_ROLL
		player.kombi.usedShield = true
		player.pflags = $|PF_SHIELDABILITY
		player.pflags = $ & ~PF_NOJUMPDAMAGE
	elseif curShield == SH_THUNDERCOIN then
		-- Vanilla behavior
		-- TO-DO: Make custom behavior for this
		player.mo.state = S_PLAY_ROLL
		P_DoJumpShield(player)
		S_StartSound(player.mo,sfx_s3k45)
		player.kombi.usedShield = true
		player.pflags = $|PF_SHIELDABILITY
		player.pflags = $ & ~PF_NOJUMPDAMAGE
	elseif curShield == SH_PITY or curShield == SH_PINK then
		-- stealing from my own mod. banned for life
		S_StartSound(player.mo, sfx_s3k42)
		local instashield = P_SpawnMobjFromMobj(player.mo, 0, 0, 0, MT_KMBIINSTA)
		instashield.target = player.mo
		instashield.scale = FixedMul(player.mo.scale, 6*FRACUNIT/5)
		player.kmbiinstaclock = 8
		player.kombi.usedShield = true
	else
		if not player.powers[pw_super]
			and not player.powers[pw_invulnerability]
			and not player.powers[pw_tailsfly]
			and (player.pflags & PF_JUMPED)
			and not (player.powers[pw_shield] & SH_NOSTACK)
			and not (maptol & TOL_NIGHTS)
			and All7Emeralds(emeralds)
			and (player.rings >= 50)
		then
			P_DoSuperTransformation(player)
			player.charflags = $|SF_SUPER
			return
		end
	end
	return true
end

---@param mobj mobj_t
addHook("MobjThinker", function(mobj)
	local player = mobj.target and mobj.target.player
	if not player then return end
	-- Make sure to hide when the player uses the Shield Ability
	if player.kmbiinstaclock then
		mobj.flags2 = $ | MF2_DONTDRAW
	else
		mobj.flags2 = $ & ~MF2_DONTDRAW
	end
end, MT_PITY_ORB)

-- Shield Ability Handling
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end

	if player.kombi and player.kombi.thoktrailclock then
		P_SpawnThokMobj(player)
		player.kombi.thoktrailclock = $ - 1
	end

	if player.mo.skin != "kombi" then return end
	if player.kombi.usedShield then return end
	if P_IsObjectOnGround(player.mo) then return end
	if (player.cmd.buttons & BT_CUSTOM2) and not (player.lastbuttons & BT_CUSTOM2) then
		K_UseShield(player)
	end
	if not ((player.kombicustomshieldabil or 0) > 0) then return end
	player.kombicustomshieldabil = $-1

	local curShield = player.powers[pw_shield] & SH_NOSTACK

	if curShield == SH_FLAMEAURA then
		player.mo.momx = 0
		player.mo.momy = 0
		player.mo.momz = 0
		if not (player.cmd.buttons & BT_CUSTOM2) then
			S_StartSound(player.mo, sfx_s3k98)
			S_StartSound(player.mo, sfx_s3k43)
			S_StartSound(player.mo, sfx_zoom)
			local angleDifference = player.kombifirespinangle - player.kombi.inputAngle
			local penaltyFactor = (angleDifference > ANGLE_90 or angleDifference < ANGLE_270) and FRACUNIT*3 or FRACUNIT
			local launchDistance = player.storemom + min(player.mindash + (maxaerialspin - player.kombicustomshieldabil) * (2*FRACUNIT/3), player.maxdash)
			launchDistance = FixedDiv(launchDistance, penaltyFactor)
			player.storemom = nil
			player.kombi.usedShield = true
			P_Thrust(player.realmo, player.kombi.inputAngle, launchDistance)
			player.kombicustomshieldabil = 0
		end

		if player.kombicustomshieldabil == 0 then
			player.mo.state = S_PLAY_ROLL
			if player.storemom ~= nil then
				S_StartSound(player.mo, sfx_kc59)
			end
		end
	elseif curShield == SH_WHIRLWIND then
		player.mo.momx = 0
		player.mo.momy = 0
		player.mo.momz = 0
		if not (player.cmd.buttons & BT_CUSTOM2) then
			S_StartSound(player.mo, sfx_s3k98)
			P_SmokeRing(player, 10, -4*FRACUNIT, true)
			local launchDistance = min((15*FRACUNIT/4) + ((TICRATE - player.kombicustomshieldabil) * FRACUNIT), player.maxdash)
			P_Thrust(player.realmo, player.kombi.inputAngle, player.storemom)
			-- We also use this to disable the Spinjump boost that the Whirlwind shield gives us
			player.kombi.usedShield = true
			P_SetObjectMomZ(player.realmo, launchDistance)
			if (TICRATE - player.kombicustomshieldabil) >= 24 then
				player.pflags = $|PF_NOJUMPDAMAGE
				player.mo.state = S_PLAY_SPRING
				player.kombispringtwirl = true
				P_RemoveShield(player)
			end
			player.kombicustomshieldabil = -1
		end

		if player.kombicustomshieldabil == 0 then
			S_StartSound(player.mo, sfx_s3k98)
			P_SmokeRing(player, 10)
			local launchDistance = min((15*FRACUNIT/4) + ((TICRATE - player.kombicustomshieldabil) * FRACUNIT), player.maxdash)
			P_Thrust(player.realmo, player.kombi.inputAngle, player.storemom)
			player.kombi.usedShield = true
			P_SetObjectMomZ(player.realmo, launchDistance)
			if (TICRATE - player.kombicustomshieldabil) >= 24 then
				player.pflags = $|PF_NOJUMPDAMAGE
				player.mo.state = S_PLAY_SPRING
				player.kombispringtwirl = true
				P_RemoveShield(player)
			end
		end
	end

	if player.kombicustomshieldabil < 0 then
		player.kombicustomshieldabil = 0
	end
end)

-- Slope Sliding & Rolling
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if player.mo.standingslope and player.mo.standingslope.zdelta then
		player.kombi.shouldroll = true
			local slopeang = R_PointToAngle2(0, 0, player.mo.standingslope.normal.x, player.mo.standingslope.normal.y)
			if kombi.getSlideAbility(player.mo.skin) and (player.cmd.buttons & (kombi.getSlideAbility(player.mo.skin) or 0)) then
				if not player.mo.kombislopetimer then
					player.wl2slopeangle = slopeang
					player.mo.kombislopetimer = ($ or 0)+1
					player.powers[pw_strong] = STR_BUST|STR_ATTACK
					player.kombislopepowersdisabled = false
					if not S_SoundPlaying(player.mo, sfx_wlslid) then
						S_StartSound(player.realmo, sfx_wlslid)
					end
				elseif player.mo.kombislopetimer < 10 then
					player.mo.angle = player.wl2slopeangle
					player.mo.kombislopetimer = ($ or 0)+1
					player.kombislopespeed = abs(player.mo.standingslope.zdelta)*80
					P_InstaThrust(player.mo, slopeang, player.kombislopespeed)
					if not S_SoundPlaying(player.mo, sfx_wlslid) then
						S_StartSound(player.realmo, sfx_wlslid)
					end
					player.powers[pw_strong] = STR_BUST|STR_ATTACK
					player.kombislopepowersdisabled = false
				end
			end
	elseif player.mo.kombislopetimer and player.mo.kombislopetimer < 10 then
		player.mo.kombislopetimer = 0
		player.kombishouldroll = false
	end
end)

-- Slope Roll Processing
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if player.mo.kombislopetimer then
		if not (player.cmd.buttons & (kombi.getSlideAbility(player.mo.skin) or 0)) then
			player.mo.kombislopetimer = 0
			player.kombishouldroll = false
			return
		end

		player.drawangle = player.wl2slopeangle

		if player.mo.kombislopetimer >= 10 then
			if player.mo.state == S_PLAY_SPRING then
				player.mo.kombislopetimer = 0
				player.kombishouldroll = false
				player.powers[pw_strong] = 0
				return
			end

			player.mo.angle = player.wl2slopeangle
			local compzdelta = player.mo.standingslope and abs(player.mo.standingslope.zdelta)*80 or -1
			if compzdelta > player.kombi.slopespeed then
				player.kombi.slopespeed = compzdelta
			end
			P_InstaThrust(player.mo, player.mo.angle, player.kombi.slopespeed)
			player.kombirollsfxtimer = ($ or 0)
			if player.kombirollsfxtimer % 8 == 0 then
				S_StartSound(player.realmo, sfx_wlroll)
			end
			player.kombirollsfxtimer = $+1
			if not (player.mo.state == S_PLAY_ROLL) then
				player.mo.state = S_PLAY_ROLL
			end
			player.powers[pw_strong] = STR_BUST|STR_ATTACK
		end
	elseif kombi.getGameID(player.mo.skin) and player.realmo.punchtime and player.realmo.punchtime <= 0 then
		-- player.powers[pw_strong] = 0
	end
end)

-- Underwater and Sunshine Water Control
---@param player player_t
addHook("PlayerThink", function(player)
	if player.realmo.skin == "tynker" and (player.realmo.eflags & MFE_UNDERWATER) and player.kombi.sms.waterVal < 100*FRACUNIT then
		player.kombi.sms.waterVal = $+FRACUNIT
	end
	if player.kombi.sms.waterVal and player.kombi.sms.waterVal > 100*FRACUNIT then
		player.kombi.sms.waterVal = 100*FRACUNIT
	end
end)

-- Slam and Shield Flag Adjustments
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not kombi.charDefs[player.mo.skin] then return end
	player.slamstate = $ or 0

	if player.slamstate then
		if player.mo.skin == "avaryce" then
			if not P_IsObjectOnGround(player.realmo) then
				player.mo.state = S_PLAY_SLAM
				player.powers[pw_strong] = STR_BOUNCE
			else
				player.slamstate = 0
			end
		end
		player.charflags = $|SF_NOSHIELDABILITY
	else
		if player.mo and (player.mo.skin == "avaryce" or not (player.mo.kombislopetimer and player.mo.kombislopetimer < 11)) then
			if kombi.getGameID(player.mo.skin) and not player.kombislopepowersdisabled then
				player.powers[pw_strong] = 0
				player.kombislopepowersdisabled = true
			end
			player.slamstate = 0
		end
	end

	if player.slamstate or player.kombi.collidewall then
		if not player.powers[pw_super] then
			player.charflags = $&~SF_SUPER
		end
		player.charflags = $|SF_NOSHIELDABILITY
	else
		if not (player.charflags & SF_SUPER) and (skins[player.mo.skin].flags & SF_SUPER) then
			player.charflags = $|SF_SUPER
		end
		if (player.charflags & SF_NOSHIELDABILITY) and not (skins[player.mo.skin].flags & SF_NOSHIELDABILITY) then
			player.charflags = $&~SF_NOSHIELDABILITY
		end
	end
end)

local maxZVel = 20 * FRACUNIT
-- Calculate the pre-boost limit so that after the water boost reversal (multiplying by 457/780)
-- the final velocity does not exceed maxZVel.
local maxPreBoost = FixedMul(maxZVel, FixedDiv(780 * FRACUNIT, 457 * FRACUNIT))

-- Pushing and Water Handling
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not kombi.charDefs[player.mo.skin] then return end
	if not player.mo.pushing then
		player.realmo.pushing = 0
	else
		player.realmo.pushing = $ - 1
	end

	if not player.mo.pause then
		player.realmo.pause = -35
	end

	if not player.mo.state == S_PLAY_FALL then
		player.realmo.pushing = 0
	end

	local previousWaterState = player.lastWaterState or 0
	local currentWaterState = player.mo.eflags & MFE_UNDERWATER

	if not player.nospindash and currentWaterState ~= previousWaterState then -- If we're in a no-Spamdash state, it's almost 100% likely we used the Downthok.
		local flip = P_MobjFlip(player.mo)
		if flip * player.mo.momz > 0 then
			-- Here we check the player's current Z velocity (pre-boost).
			local absPreBoostZVel = abs(player.mo.momz)
			-- If it exceeds our calculated maxPreBoost value, then we clamp it.
			if absPreBoostZVel > maxPreBoost then
				player.mo.momz = flip * maxPreBoost
			end
		end
	end

	-- Update for the next tic:
	player.lastWaterState = currentWaterState

	if player.mo.kombislopetimer == nil then
		player.mo.kombislopetimer = 0
	end

	if player.kombi.shouldroll and not (player.mo.kombislopetimer or (player.mo.standingslope and player.mo.standingslope.zdelta)) then
		player.kombi.shouldroll = false
	end
end)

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

local function GetVerticalAngleDifference(mo, target)
    -- Horizontal distance in XY plane
    local dist2d = R_PointToDist2(mo.x, mo.y, target.x, target.y)
    -- Angle from horizontal plane to vertical difference
    local vert_angle = AngleFixed(R_PointToAngle2(dist2d, mo.z, 0, target.z)) - 180 * FRACUNIT
    return abs(vert_angle)
end

kombi.neverHomeIn = {
	[MT_TNTBARREL] = true,
	[MT_EGGMAN_BOX] = true,
}

local function K_ShouldHomeIn(mo)
	local targ = P_LookForEnemies(mo.player, true, false)

    -- ALWAYS allow Kombi to home in on the Silverhorn blob
    if Silverhorn and targ and targ.type == MT_MINDSCAPE_BLOB1 then return true end

	-- SRB2 always considers these priority targets... which we ourselves don't want
	-- Especially since the Homing Attack overwrites the Spinjump whenever targets are around
	if kombi.neverHomeIn[targ.type] or (targ.kombi and targ.kombi.notarget) then return false end

    if targ then
		-- Don't go chasing ghosts.
		if not P_CheckSight(mo, targ) then return false end

        -- Reject if vertical angle difference too great
        local maxVertAngle = 45 * FRACUNIT -- Angle diff returns in fixed, this is generally better anyways
        local vertDiff = GetVerticalAngleDifference(mo, targ)
        if abs(vertDiff) >= maxVertAngle then
            return false -- Deny homing attack
        end

        -- Predict if we are about to hit
        local horizDist = R_PointToDist2(mo.x, mo.y, targ.x, targ.y)
        local vertDist = abs((mo.z + mo.height / 2 + mo.momz) - (targ.z + targ.height / 2))
        local horizSpeed = R_PointToDist2(mo.momx, mo.momy, 0, 0)
        local verticalReach = abs(mo.momz)

        if horizDist > (mo.radius * 2) + targ.radius + horizSpeed
        or vertDist > (mo.height / 2 + targ.height / 2 + verticalReach) then
            return true
        end
    end

    -- If not using Homing Attack, then allow it
    if not mo.player.homing then return true end
end

-- Squash & Stretch Effects, Spin Ability, And Kombi's Dynamic JUMP Ability
---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if player.kombi.silverhornsprung then
		player.kombi.silverhornsprung = false
	end
	if (player.mo.eflags & MFE_JUSTHITFLOOR) and player.playerstate ~= PST_DEAD then
		player.kombisquashclock = kombigroundhittimer
		player.kombi.usedShield = false
		if kombi.getGameID(player.mo.skin) then
			S_StartSound(nil, sfx_kmland, player)
		end
	else
		if player.kombisquashclock then
			player.kombisquashclock = $-1
		else
			player.lastvertmom = player.mo.momz
		end
	end

	if player.mo.momz * P_MobjFlip(player.mo) >= 0 then
		player.kombi.bouncedelay = 0
	end

	if player.superbouncewindow then player.superbouncewindow = $ - 1 end

	if player.kombi.grounded then
		player.kombi.bouncedelay = min(4, ($ or 0))
		if player.kombi.spinabil == "rico" then
			player.powers[pw_strong] = $&~(STR_FLOOR|STR_ANIM)
			if player.hyper and player.hyper.capable and player.powers[pw_super] then
				player.hyper.downthokboostclock = TICRATE / 5
			end
			player.superbouncewindow = TICRATE*3/12
			player.kombi.spinabil = nil
			player.kombi.dtbounces = ($ or 0) + 1
			local reboundMomZ = min(FRACUNIT*14, player.kombi.dtbounces*FRACUNIT*8/3 + 6*FRACUNIT)
			P_SetObjectMomZ(player.realmo, reboundMomZ, false)
			P_SetObjectMomZ(player.realmo, min(60*FRACUNIT, (player.zvel-22*FRACUNIT)/2), true)
			player.mo.state = S_PLAY_ROLL
			player.pflags = $|PF_JUMPED
			player.pflags = $&~PF_SPINNING
			player.pflags = $&~PF_STARTDASH
			player.nospindash = false
			player.kmbistoredvars = nil
			S_StartSound(player.mo, sfx_sas3k)
			S_StartSound(player.mo, sfx_s3k44)
		else
			player.kombi.dtbounces = 0
		end
	elseif kombi.charDefs[player.mo.skin] then
		player.nospindash = true
		player.superbouncespeed = abs(player.mo.momx) + abs(player.mo.momy)
		player.zvel = abs(player.mo.momz)
		player.powers[pw_strong] = $|STR_FLOOR|STR_ANIM
	end

	if not kombi.charDefs[player.mo.skin] then return end

	if kombi.charDefs[player.mo.skin].squashAndStretch then
		if player.kombi.spinabil == "rico" then
			player.realmo.spriteyscale = max(1, FixedDiv(FixedMul(-1*abs(player.mo.momz), (5*FRACUNIT/3)-(2*FRACUNIT)), 30*FRACUNIT) + FRACUNIT)
		elseif player.kombicustomshieldabil and (player.powers[pw_shield] & SH_NOSTACK) == (SH_PITY|SH_PROTECTFIRE) then
			player.realmo.spriteyscale = max(1, FixedDiv(FixedMul((player.kombicustomshieldabil - maxaerialspin)*FRACUNIT, (5*FRACUNIT/3)-(2*FRACUNIT)), 50*FRACUNIT) + FRACUNIT)
		elseif player.kombicustomshieldabil and (player.powers[pw_shield] & SH_NOSTACK) == SH_WHIRLWIND then
			player.realmo.spriteyscale = max(1, FixedDiv(FixedMul((player.kombicustomshieldabil - TICRATE)*FRACUNIT, FRACUNIT - FRACUNIT/2), 50*FRACUNIT) + FRACUNIT)
		else
			if kombi.charDefs[player.mo.skin].squashAndStretch then
				if player.kombisquashclock then
					local progress = FixedDiv(player.kombisquashclock, kombigroundhittimer)
					local squish = FixedDiv(abs(player.lastvertmom or 0), FRACUNIT*5/2)
					player.realmo.spriteyscale = ease.outback(progress, FRACUNIT, FixedDiv(FRACUNIT,((30*FRACUNIT)+squish)/32))
				else
					player.realmo.spriteyscale = max(1, FixedDiv(FixedMul(-abs(player.mo.momz), (5*FRACUNIT/3)-(2*FRACUNIT)), 70*FRACUNIT) + FRACUNIT)
				end
			end
		end
	end

	if kombi.charDefs[player.mo.skin].squashAndStretch then
		player.realmo.spritexscale = max(1, FixedDiv(FRACUNIT, player.realmo.spriteyscale))
	end

	-- Kombi-specific checks
	if player.realmo.skin ~= "kombi" then return end
	if player.kombi.bouncedelay then
		player.kombi.bouncedelay = $-1
	end
	if P_LookForEnemies(player, true) and K_ShouldHomeIn(player.mo) then
		player.charability = CA_HOMINGTHOK
		if player == displayplayer then
			defineButtonHint(player, "jump", "Homing Attack")
		end
	else
		player.charability = CA_DOUBLEJUMP
		if player == displayplayer then
			defineButtonHint(player, "jump", "Spinjump")
		end
	end
	if player.mo.skin == "kombi" then
		if Silverhorn and player.mo.target and player.mo.target.type == MT_MINDSCAPE_BLOB1 then -- Enhance homing attack speed for the Mindscape blobs
			player.actionspd = 120*FRACUNIT
		else
			player.actionspd = 60*FRACUNIT
		end
	end
	if player.realmo.state == S_PLAY_SPINJUMP then
		player.spinangle = ($ or 0) + FixedAngle(60*FRACUNIT)
		player.drawangle = player.spinangle
	end
	if (player.pflags & PF_THOKKED) then
		if player == displayplayer then
			defineButtonHint(player, "jump", "---")
		end
	end
end)

addHook("MobjDamage", function(target,inf,src,dmg,dmgtype)
	if not (target and target.valid) then return end
	if not src then return end
	if not kombi.getGameID(src.skin) then return end
	if not ((target.flags & MF_SHOOTABLE) or (target.flags & (MF_ENEMY|MF_BOSS|MF_MONITOR))) then return end

	if not (src and src.valid) then return end
	if not (src.player and src.player.valid) then return end
	if (src.player.pflags & PF_THOKKED) then
		src.player.pflags = $&~PF_THOKKED
	end
	if src.player.kombi and src.player.kombi.homingtrick then

	end
end)

---@param player player_t
addHook("JumpSpinSpecial", function(player)
	if player.kombi.mode == 1 and player.realmo.skin == "kombi" then
		if not (player.valid and player.realmo and player.realmo.valid) then return true end
			if player.realmo.skin == "kombi" and not player.instad then

				player.instad = true
			end
		return true
	end
end)

local skin = "kombi"
local thebutton = BT_JUMP
local wallkickheight = 18
local wallkickthrust = 15
local sound = sfx_kmwkik

local function Mul_16_8(a, b)
    return (a * b) >> 8
end

local function resetWallJump(player)
	player.kombi.walljump = false
	player.kombi.spinabil = nil
	player.kombi.collidewall = 0
	player.kombi.wallkicking = 0
end

local function intervalsIntersect(aBottom, aTop, bBottom, bTop)
    -- True if they share *any* non‑zero overlap
    return (aTop  > bBottom)
       and (aBottom < bTop)
end

local function ClosestPointOnSegment_t(px, py, x1, y1, x2, y2)
    local dx, dy = x2 - x1, y2 - y1
    local denom = FixedMul(dx,dx) + FixedMul(dy,dy)
    if denom == 0 then
        return x1, y1, 0, true
    end

    -- projection numerator
    local num = FixedMul(px - x1, dx) + FixedMul(py - y1, dy)
    -- unclamped t in fixed [0..FRACUNIT] space
    local tUnc = FixedDiv(num, denom)

    local outside = false
    local t = tUnc
    if tUnc < 0 then
        t, outside = 0, true
    elseif tUnc > FRACUNIT then
        t, outside = FRACUNIT, true
    end

    local cx = x1 + FixedMul(t, dx)
    local cy = y1 + FixedMul(t, dy)
    return cx, cy, t, outside
end

local function handleWallkick(player)
	if player.kombi.wallkicks > 6 then
		P_SetObjectMomZ(player.realmo,
			FixedDiv(wallkickheight * FRACUNIT, max((player.kombi.wallkicks - 6) * FRACUNIT, FRACUNIT)*4))
	else
		P_SetObjectMomZ(player.realmo, wallkickheight * FRACUNIT)
	end

	P_InstaThrust(player.realmo, player.realmo.angle, player.wallhitvel + wallkickheight * FRACUNIT)

	if player.kombi.wallkicks == 0 and (player.pflags & PF_THOKKED) then
		player.pflags = player.pflags & ~PF_THOKKED
	end

	S_StartSound(player.realmo, sound)
	player.kombi.wallkicks = $ + 1
end

---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	local mo = player.mo
	if leveltime == TICRATE * 3 and not (player.kmbiwasreminded or K_GetSetting(player, "disableNotifier")) then
		CONS_Printf(player, "Remember to run the \x82k_menu\x80 command to check out what you can customize!")
		S_StartSound(nil, sfx_cdfm73, player)
		player.kmbiwasreminded = true
	end
	if not K_GetSetting(player, "instantWallKick") then
		if player.kombi.walljump == nil then player.kombi.walljump = false end
		if player.kombi.collidewall == nil then player.kombi.collidewall = 0 end
		if player.kombi.collidewall == nil then
			player.kombi.collidewall = 0
		end
		if player.kombi.collidewall > 0 then
			player.kombi.collidewall = player.kombi.collidewall - 1
		end
		if P_IsObjectOnGround(player.realmo) then
			player.kombi.wallkicks = 0
			resetWallJump(player)
		end

		-- Walljump logic (initial jump)
		if not player.kombimode and player.realmo.skin == skin and (player.cmd.buttons & thebutton) and
			not P_IsObjectOnGround(player.realmo) and player.kombi.collidewall and not player.kombi.walljump
		then
			player.kombi.walljump = true
			player.realmo.state = S_PLAY_CLING
			player.kombi.spinabil = nil
			player.pflags = player.pflags | PF_FULLSTASIS
			P_SpawnSkidDust(player, player.realmo.radius, false)
			S_StartSound(player.realmo, sfx_kwskid)
		end

		-- Walljump logic (ongoing)
		if player.kombi.walljump == true and player.kombi.collidewall then
			player.pflags = player.pflags | PF_FULLSTASIS
			player.kombi.spinabil = nil
			player.pflags = player.pflags & ~PF_GLIDING
			P_SpawnSkidDust(player, player.realmo.radius, false)
			S_StartSound(player.realmo, sfx_kwskid)
			if player.realmo.momz < -2*FRACUNIT then
				P_SetObjectMomZ(player.realmo, -2 * FRACUNIT)
			end
		end

		-- Wallkick logic (release button)
		if player.realmo.skin == skin and not (player.cmd.buttons & thebutton) and not P_IsObjectOnGround(player.realmo) and
			player.kombi.walljump == true and player.kombi.collidewall then
			resetWallJump(player)
			player.realmo.angle = player.realmo.angle + ANGLE_180
			player.drawangle = player.realmo.angle
			handleWallkick(player)
			player.realmo.state = S_PLAY_SPRING
			player.pflags = player.pflags | PF_JUMPED
		end

		-- Wallkick logic (no wall)
		if player.kombi.walljump == true and player.kombi.collidewall == 0 and not (player.cmd.buttons & thebutton) and
			not P_IsObjectOnGround(player.realmo)
		then
			resetWallJump(player)
			player.realmo.state = S_PLAY_FALL
			player.pflags = player.pflags & ~PF_FULLSTASIS
		end
	else
		-- "Instant wallkick"
		if player.kombi.collidewall == nil then
			player.kombi.collidewall = 0
		end
		if player.kombi.collidewall > 0 then
			player.kombi.collidewall = player.kombi.collidewall - 1
		end
		if P_IsObjectOnGround(player.realmo) then
			player.kombi.wallkicks = 0
			resetWallJump(player)
		end

		if player.realmo.skin == skin and (player.cmd.buttons & thebutton) and not P_IsObjectOnGround(player.realmo) and
			player.kombi.collidewall then
			resetWallJump(player)
			player.realmo.angle = $ + ANGLE_180
			player.drawangle = player.realmo.angle
			handleWallkick(player)
			player.realmo.state = S_PLAY_ROLL
			player.pflags = player.pflags | PF_JUMPED
		end
	end
end)

---
-- Analyze a line for “climbable” geometry and return all relevant data in a table.
--
-- @param line        (userdata) the map line to test
-- @param mo          (userdata) the mobj whose position we care about
-- @param opts        (table) options:
--   .onFloorCheck(ff, sideIndex) → bool?
--       Called for each ffloor; return truthy to mark as climbable.
--   .onSideDefCheck(sidedef, sideIndex) → bool?
--       Called for the linedef’s sidedef; return truthy to mark as climbable.
-- @return result     (table)
--   If climbable:
--     .whatline          = line
--     .climbing_is_front = sideIndex
--     .ladderbottom     = bottom height
--     .laddertop        = top height
--   Otherwise: `{}` (empty table)
---
local function getTrueFloorCeil(line, mo, opts)
    -- sanity check
    if not (mo and mo.valid and mo.player and line) then
        return {}
    end

    -- figure out which side we're on
    local sideIndex = P_PointOnLineSide(mo.x, mo.y, line)
    local mysec     = (sideIndex == 0) and line.frontsector or line.backsector
    local oppsec    = (sideIndex == 0) and line.backsector  or line.frontsector
    local sidedef   = (sideIndex == 0) and line.frontside   or line.backside

    -- our “actor” bounds
    local pBot = mo.z
    local pTop = mo.z + mo.height

    -- 1) Check ffloors on both sectors
    for _, sec in ipairs({ mysec, oppsec }) do
        if sec then
            for ff in sec.ffloors() do
                if ff.valid and (ff.flags & FOF_EXISTS) ~= 0 then
                    local fBot, fTop = ff.bottomheight, ff.topheight
                    if intervalsIntersect(fBot, fTop, pBot, pTop)
                       and ((opts
					   and opts.onFloorCheck
					   and opts.onFloorCheck(ff, sideIndex))
					   or true)
                    then
                        return {
                            whatline          = line,
                            climbing_is_front = sideIndex,
                            ladderbottom      = fBot,
                            laddertop         = fTop,
                        }
                    end
                end
            end
        end
    end

    -- 2) Fallback to sidedef
    if sidedef
		and ((opts
		and opts.onSideDefCheck
		and opts.onSideDefCheck(sidedef, sideIndex)) or true)
	then
        -- compute bottom/top based on whether it’s single‑sided
        local bottom, top
        if mysec ~= oppsec then
            bottom = mysec.floorheight
            top    = oppsec.floorheight
        else
            bottom = mysec.floorheight
            top    = mysec.ceilingheight
        end

        return {
            whatline          = line,
            climbing_is_front = sideIndex,
            ladderbottom      = bottom,
            laddertop         = top,
        }
    end

    -- nothing climbable here
    return {}
end

addHook("MobjMoveBlocked", function(mo, mobj, line)
	if mo.skin == skin and not P_IsObjectOnGround(mo) and not (mobj and mobj.valid and mobj.flags & (MF_MONITOR | MF_ENEMY | MF_BOSS)) then
		if (mo.player.cmd.buttons & BT_JUMP) then return end
		if PTR_GlideClimbTraverse(mo, line) and mo.player and mo.player.valid then
			local real, ang = PTR_GlideClimbTraverse(mo, line)
			if line and line.valid then
				if P_IsClimbingValid(mo.player, ang) or (mobj and mobj.valid) then
					if mobj and mobj.valid then
						-- handle valid object collision
					end
					if not mo.player.kombi.collidewall then
						mo.player.wallhitvel = mo.player.speed >> 2
					end
					mo.player.kombi.collidewall = 10
					mo.player.kombi.wallkicking = getTrueFloorCeil(line, mo)
					defineButtonHint(mo.player, "jump", "Wallkick")
				end
			end
		elseif mobj and mobj.valid then
			mo.player.kombi.collidewall = 10
		end
	end
end, MT_PLAYER)

addHook("MobjMoveBlocked", function(mo, mobj, line)
	if not mo.player then return end
	if mo.player.superbouncewindow == nil then return end
	local speed = (mo.player.speed / 2)
	if speed > FRACUNIT and mo.player.superbouncewindow >= TICRATE/12 and mo.pushing <= 0 and abs(mo.player.speed) > 0 then
		P_SetObjectMomZ(mo, speed, true)
		mo.player.superbouncewindow = 0
		mo.state = S_PLAY_SPRING
		mo.player.kombispringtwirl = true
		S_StartSound(mo, sfx_sprong)
	-- TODO: REPEATING CHECKS!!! VERY BAD!!! VERY MID!!!
	elseif speed > FRACUNIT and mo.player.superbouncewindow and mo.player.superbouncewindow < TICRATE/12 and mo.pushing <= 0 and abs(mo.player.speed) > 0 then
		P_SetObjectMomZ(mo, speed / 2, true)
		mo.player.superbouncewindow = 0
		mo.state = S_PLAY_SPRING
		S_StartSound(mo, sfx_s3k7b)
	end
	if mo.skin == skin and not P_IsObjectOnGround(mo) and PTR_GlideClimbTraverse(mo, line) then
		if abs(mo.momx) + abs(mo.momy) >= 20 * FRACUNIT + FRACUNIT / 4 and K_GetSetting(mo.player, "enableBonking") then
			if abs(mo.momx) + abs(mo.momy) >= 32 * FRACUNIT then
				S_StartSound(mo, sfx_m64doh)
				mo.state = S_PLAY_PAIN
			else
				S_StartSound(mo, sfx_m64unh)
				mo.state = S_PLAY_FALL
			end
			P_InstaThrust(mo, mo.angle, -4 * FRACUNIT)
		end
		mo.pushing = $ + 2
	elseif mo.skin == skin and PTR_GlideClimbTraverse(mo, line) then
		if mo.pushing >= 6 then
			if mo.pushing == 6 then
				S_StartSound(mo, P_RandomRange(sfx_kmbip0, sfx_kmbip1))
			end
			mo.state = S_PLAY_FALL
		end
		mo.pushing = $ + 2
	end
end, MT_PLAYER)