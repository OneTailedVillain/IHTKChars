local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end
SafeFreeSlot("sfx_sdrown","sfx_sfall","sfx_sgener","sfx_agener","sfx_afall","sfx_adrown","S_PLAY_DROWNANIM","SPR2_DRW2","S_PLAY_DEATHANIM","SPR2_DEA2",
"sfx_wriaa0","sfx_wriaa1","sfx_wriaa2","sfx_wriaa3","sfx_wriaa4",
"SPR_KMMDEATHORB","S_KMM_DEATHORB","MT_KMM_DEATHORB",
"SPR_BIONIKGIBS","S_KMM_DEATHGIB1","S_KMM_DEATHGIB2","S_KMM_DEATHGIB3","S_KMM_DEATHGIB4","S_KMM_DEATHGIBFX","MT_KMM_DEATHGIB","MT_KMM_DEATHGIBFX",
"sfx_kmmkil","sfx_kmmdie","sfx_kmmcdi")
sfxinfo[sfx_sdrown].caption = 'Drowning'
sfxinfo[sfx_sfall].caption = '\x85No!!\x80'
sfxinfo[sfx_sgener].caption = '\x85No!\x80'
sfxinfo[sfx_adrown].caption = 'Drowning'
sfxinfo[sfx_afall].caption = '\x82"Woahhh!"\x80'
sfxinfo[sfx_agener].caption = '\x82"Oh no!"\x80'
sfxinfo[sfx_wriaa0].caption = 'Waahhhh..!'
sfxinfo[sfx_wriaa1].caption = 'Waaaaahh!'
sfxinfo[sfx_wriaa2].caption = 'Wahhhh..!'
sfxinfo[sfx_wriaa3].caption = 'Ereehhhhhh..!'
sfxinfo[sfx_wriaa4].caption = 'Ereeeeehhhh..!'

if not customdeaths then
	rawset(_G, "customdeaths", {})
end

customdeaths["kombi"] = true
customdeaths["tynker"] = true
customdeaths["avaryce"] = true

states[S_PLAY_DROWNANIM] = {
	sprite = SPR_PLAY,
	frame = A|SPR2_DRW2|FF_ANIMATE,
	tics = 4,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_DROWNANIM
}
spr2defaults[SPR2_DRW2] = SPR2_CNT1
states[S_PLAY_DEATHANIM] = {
	sprite = SPR_PLAY,
	frame = A|SPR2_DEA2|FF_ANIMATE,
	tics = 4,
	var1 = 3,
	var2 = 4,
	nextstate = S_PLAY_DEATHANIM
}
spr2defaults[SPR2_DEA2] = SPR2_CNT1
states[S_KMM_DEATHGIB1] = {
	sprite = SPR_BIONIKGIBS,
	frame = A,
	tics = -1,
	nextstate = S_PLAY_DROWNANIM
}
states[S_KMM_DEATHGIB2] = {
	sprite = SPR_BIONIKGIBS,
	frame = B,
	tics = -1,
	nextstate = S_PLAY_DROWNANIM
}
states[S_KMM_DEATHGIB3] = {
	sprite = SPR_BIONIKGIBS,
	frame = C,
	tics = -1,
	nextstate = S_PLAY_DROWNANIM
}
states[S_KMM_DEATHGIB4] = {
	sprite = SPR_BIONIKGIBS,
	frame = D,
	tics = -1,
	nextstate = S_PLAY_DROWNANIM
}
states[S_KMM_DEATHGIBFX] = {
	sprite = SPR_BIONIKGIBS,
	frame = E|FF_ANIMATE,
	tics = 6,
	var1 = 2,
	var2 = 2,
	nextstate = S_NULL
}
mobjinfo[MT_KMM_DEATHGIB] = {
spawnstate = S_KMM_DEATHGIB1,
spawnhealth = 100,
deathstate = S_NULL,
speed = 35*FRACUNIT,
radius = 2*FRACUNIT,
height = 2*FRACUNIT,
dispoffset = 4,
flags = MF_GRENADEBOUNCE|MF_BOUNCE,
}
mobjinfo[MT_KMM_DEATHGIBFX] = {
spawnstate = S_KMM_DEATHGIBFX,
spawnhealth = 100,
deathstate = S_NULL,
speed = 35*FRACUNIT,
radius = 2*FRACUNIT,
height = 2*FRACUNIT,
dispoffset = 4,
flags = MF_NOCLIP|MF_NOCLIPTHING,
}

states[S_KMM_DEATHORB] = {
	sprite = SPR_KMMDEATHORB,
	frame = A|FF_ANIMATE,
	tics = -1,
	var1 = 4,
	var2 = 2,
	nextstate = S_PLAY_DROWNANIM
}
mobjinfo[MT_KMM_DEATHORB] = {
spawnstate = S_KMM_DEATHORB,
spawnhealth = 100,
deathstate = S_NULL,
speed = 35*FRACUNIT,
radius = 2*FRACUNIT,
height = 2*FRACUNIT,
dispoffset = 3,
flags = MF_NOGRAVITY|MF_NOCLIP|MF_NOCLIPHEIGHT,
}

---comment
---@param mobj mobj_t
---@param inflictor mobj_t|nil
---@param source mobj_t|nil
---@param damageType integer
---@return boolean|nil
addHook("MobjDeath", function(mobj, inflictor, source, damageType)
	if mobj.skin == "kombi" then
		mobj.player.diedto = 1
		if damageType == DMG_DEATHPIT then
			mobj.player.diedto = 1
			S_StartSound(mobj,sfx_sfall)
		elseif damageType == DMG_DROWNED or damageType == DMG_SPACEDROWN then
			mobj.player.diedto = 1 << 2
			S_StartSound(mobj,sfx_sdrown)
		else
			mobj.player.diedto = 1 << 1
			S_StartSound(mobj,sfx_sgener)
		end
	end
	if mobj.skin == "tynker" then
		if damageType == DMG_DEATHPIT then
			mobj.player.diedto = 1
			S_StartSound(mobj,sfx_afall)
		elseif damageType == DMG_DROWNED or damageType == DMG_SPACEDROWN then
			mobj.player.diedto = 1 << 2
			S_StartSound(mobj,sfx_adrown)
		else
			mobj.player.diedto = 1 << 1
			S_StartSound(mobj,sfx_2gener)
		end
	end
	if mobj.skin == "avaryce" then
		if damageType == DMG_DEATHPIT then
			mobj.player.diedto = 1
			S_StartSound(mobj, P_RandomRange(sfx_wriaa0,sfx_wriaa4))
		elseif damageType == DMG_DROWNED or damageType == DMG_SPACEDROWN then
			mobj.player.diedto = 1 << 2
		else
			mobj.player.diedto = 1 << 1
		end
	end
	if mobj.skin == "bionik" then
		mobj.player.lives = $ - 1
		mobj.flags2 = $ & ~MF2_DONTDRAW
		mobj.momx, mobj.momy, mobj.momz = 0, 0, 0
		mobj.state = S_PLAY_PAIN
		S_StartSound(mobj, sfx_kmmkil)

		local sourceStats = source and K_MMStats[source.type]
		local prefersAggressor = sourceStats and sourceStats.damage and sourceStats.damage.preferaggressor
		local inf = prefersAggressor and inflictor or source
		local infStats = K_MMStats[inf and inf.type]
		local mmDmgType = infStats and infStats.damage and infStats.damage.dmgtype

		if damageType == DMG_NUKE or damageType == DMG_CRUSHED or mmDmgType == DMG.BLAST or mmDmgType == DMG.GIB then
			mobj.deadtype = 1
		else
			mobj.deadtype = 0 -- Default to non-explosive death
		end

		return true
	end
	if not mobj.player.diedto then return end
	if mobj.player.diedto >= 2 then
		if mobj.player.diedto >= 4 then mobj.state = S_PLAY_DROWNANIM else mobj.state = S_PLAY_DEATHANIM end
	elseif mobj.player.diedto == 1 and P_CheckDeathPitCollide(mobj) then
		mobj.flags = $|MF_NOCLIPHEIGHT&~MF_NOGRAVITY
		mobj.state = S_PLAY_FALL
		mobj.kombixvel = mobj.momx
		mobj.kombiyvel = mobj.momy
		mobj.kombizvel = mobj.momz-- *5/2
	end
	mobj.player.lives = $-1
	if kombi.getGameID(mobj.skin) then return true end
end, MT_PLAYER)

local MMDeathDelay = TICRATE*2/3

local GIB_SPEED = 6 * FRACUNIT
local GIB_Z_SPEED = 12 * FRACUNIT
local GIB_FUSE = 5 * TICRATE
local ORB_SPEED = 5 * FRACUNIT
local ORB_SCALE = FRACUNIT * 5 / 2

local function SpawnGib(mobj, state, speed, zspeed)
	local gib = P_SpawnMobjFromMobj(mobj, 0, 0, mobj.height / 2, MT_KMM_DEATHGIB)
	if state then gib.state = state end
	P_Thrust(gib, FixedAngle(P_RandomRange(0, 360) * FRACUNIT), speed)
	P_SetObjectMomZ(gib, zspeed)

	gib.fuse = GIB_FUSE
end

local function RoboGib(mobj)
	-- Bolts
	for i = 1, 4 do SpawnGib(mobj, nil, GIB_SPEED, GIB_Z_SPEED) end
	-- Screws
	for i = 1, 6 do SpawnGib(mobj, S_KMM_DEATHGIB2, GIB_SPEED, GIB_Z_SPEED) end
	-- Scrap
	for i = 1, 2 do SpawnGib(mobj, S_KMM_DEATHGIB3, GIB_SPEED, GIB_Z_SPEED) end
	-- Core
	SpawnGib(mobj, S_KMM_DEATHGIB4, GIB_SPEED, GIB_Z_SPEED)
end

addHook("MobjThinker", function(mobj)
	if leveltime%2 == 1 then return end
	P_SpawnMobjFromMobj(mobj, 0, 0, mobj.height / 2, MT_KMM_DEATHGIBFX)
end, MT_KMM_DEATHGIB)

local function MMOrbs(mobj, orbs)
	-- The orbs' starting speed
    local speed      = ORB_SPEED * (orbs * 3)
    local slowFactor = FRACUNIT / 3

    -- if MF2_TWOD is set, bump base angle by 90°
    local baseAngle = mobj.angle + ((mobj.flags2 & MF2_TWOD) and ANGLE_90 or 0)
    -- precompute "right" unit‐vector in world X/Y
    local rightX = -sin(baseAngle)
    local rightY =  cos(baseAngle)

    for d = 1, orbs do
        for i = 0, 7 do
            local ang    = i * ANGLE_45
            local cosAng = cos(ang)
            local sinAng = sin(ang)

            -- scale horizontal speed once
            local vx = FixedMul(cosAng, speed)

            local orb = P_SpawnMobjFromMobj(
                mobj, 0, 0, mobj.height/2, MT_KMM_DEATHORB
            )
            orb.momx  = FixedMul(vx,        rightX)
            orb.momy  = FixedMul(vx,        rightY)
            orb.momz  = FixedMul(sinAng,    speed)
            orb.fuse  = GIB_FUSE
            orb.scale = ORB_SCALE
        end

        -- each wave is slower
        speed = FixedMul(speed, slowFactor)
    end
end

local function HandleDeath(player)
	if player.diddeathanim then return end

	if player.mo.deadtype then -- deadtype existing means that we died to something explosive, or got crushed
		S_StartSound(player.mo, sfx_kmmcdi)
		RoboGib(player.mo)
		MMOrbs(player.mo, 1)
	else
		S_StartSound(player.mo, sfx_kmmdie)
		MMOrbs(player.mo, 2)
	end
	player.deadtimer = player.deadtimer - MMDeathDelay
	player.mo.flags2 = $ | MF2_DONTDRAW
	player.diddeathanim = true
end

addHook("ThinkFrame", function()
	for player in players.iterate do
		if player.playerstate == PST_DEAD then
			if player.realmo.skin == "bionik" then
				if player.deadtimer >= MMDeathDelay or player.diddeathanim then
					HandleDeath(player)
				else
					player.mo.flags2 = $ & ~MF2_DONTDRAW
				end
			end

		if kombi.getGameID(player.realmo.skin) then
				if player.diedto and player.diedto >= 2 then
					player.mo.state = (player.diedto >= 4)
						and S_PLAY_DROWNANIM
						or S_PLAY_DEATHANIM

					player.mo.z = $ + player.mo.momz
					player.mo.momz = $ + (P_GetMobjGravity(player.mo) or -1 * FRACUNIT)
				elseif player.diedto == 1 and P_CheckDeathPitCollide(player.mo) then
					player.mo.flags = $ | MF_NOCLIPHEIGHT & ~MF_NOGRAVITY
					player.mo.momx, player.mo.momy = player.mo.kombixvel, player.mo.kombiyvel

					local z = player.mo.z
					local floor = player.mo.subsector.sector.floorheight
					if z < floor + player.mo.height and z >= floor then
						player.mo.z = floor - player.mo.height + player.mo.kombizvel
					end

					player.mo.z = $ + player.mo.kombizvel
					player.mo.kombizvel = $ + (P_GetMobjGravity(player.mo) or -1 * FRACUNIT)
				end
			end
		else
			player.diddeathanim = false
			player.deadtype = nil
		end
	end
end)