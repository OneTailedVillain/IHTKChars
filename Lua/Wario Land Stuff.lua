local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end
local function SpawnCoins(mo, count)
	if count >= 500
		local coin = P_SpawnMobjFromMobj(mo,0,0,0,MT_WARIOLAND500COIN)
		mo.spawning = $ - 500
	elseif count >= 100
		local coin = P_SpawnMobjFromMobj(mo,0,0,0,MT_WARIOLAND100COIN)
		mo.spawning = $ - 100
	elseif count >= 50
		local coin = P_SpawnMobjFromMobj(mo,0,0,0,MT_WARIOLAND50COIN)
		mo.spawning = $ - 50
	elseif count >= 10
		local coin = P_SpawnMobjFromMobj(mo,0,0,0,MT_WARIOLAND10COIN)
		mo.spawning = $ - 10
	end
	if coin
		coin.angle = mo.angle-ANGLE_180
	end
end

rawset(_G, "cv_treasurelifetime", CV_RegisterVar({
	name = "k_treasurelifetime",
	defaultvalue = -1,
	flags = CV_SAVE|CV_SHOWMODIF|CV_NETVAR|CV_FLOAT,
	PossibleValue = {MIN = -1, MAX = 60},
}))

local function K_SummonSMSWater(mo, xoff, yoff, zoff, xvel, yvel, zvel, type)

end

local fireflowermap = {
SKINCOLOR_PLUM,
SKINCOLOR_RED,
SKINCOLOR_KOMBI_FIREFLOWER,
SKINCOLOR_GREEN,
}

if not srb2p
rawset(_G, "coinlist", {
	[MT_BLUECRAWLA] = 20,
	[MT_REDCRAWLA] = 50,
	[MT_GFZFISH] = 20,
	[MT_GOLDBUZZ] = 40,
	[MT_REDBUZZ] = 80,
	[MT_JETTBOMBER] = 100,
	[MT_JETTGUNNER] = 100,
	[MT_CRAWLACOMMANDER] = 300,
	[MT_DETON] = 20,
	[MT_SKIM] = 40,
	[MT_POPUPTURRET] = 40,
	[MT_SPINCUSHION] = 50,
	[MT_CRUSHSTACEAN] = 50,
	[MT_BANPYURA] = 50,
	[MT_JETJAW] = 20,
	[MT_SNAILER] = 50,
	[MT_VULTURE] = 50,
	[MT_SPRINGSHELL] = 30,
	[MT_YELLOWSHELL] = 30,
	[MT_ROBOHOOD] = 50,
	[MT_FACESTABBER] = 300,
	[MT_UNIDUS] = 50,
	[MT_POINTY] = 40,
	[MT_CANARIVORE] = 30,
	[MT_PYREFLY] = 20,
	[MT_DRAGONBOMBER] = 50,
	[MT_EGGMOBILE] = 1000,
	[MT_EGGMOBILE2] = 1000,
	[MT_EGGMOBILE3] = 1000,
	[MT_EGGMOBILE4] = 1000,
	[MT_FANG] = 1000,
	[MT_CYBRAKDEMON] = 1000,
	[MT_METALSONIC_BATTLE] = 1000,
	[MT_GOOMBA] = 20,
	[MT_BLUEGOOMBA] = 20
})

SafeFreeSlot("sfx_wl4dmg","sfx_whurt0","sfx_whurt1","sfx_whurt2","sfx_whurt3","sfx_whurt4","sfx_whurt5","sfx_whurt6","sfx_whurt7","sfx_wltran",
"MT_WLHEALTHDISP","S_WARIDISP","sfx_wmhart","sfx_saring","sfx_saflik","SPR_WLHP","sfx_wllowh",
"S_WARIOLAND10COIN","MT_WARIOLAND10COIN","SPR_WLC1","sfx_wlcoi1",
"S_WARIOLAND50COIN","MT_WARIOLAND50COIN","SPR_WLC2","sfx_wlcoi2",
"S_WARIOLAND100COIN","MT_WARIOLAND100COIN","SPR_WLC3","sfx_wlcoi3",
"S_WARIOLAND500COIN","MT_WARIOLAND500COIN","SPR_WLC4","sfx_wlcoi4",
"MT_KMM_SMALLWEAPON","MT_KMM_BIGWEAPON","MT_KMM_SMALLHEALTH","MT_KMM_BIGHEALTH",
"S_KMM_SMALLWEAPON","S_KMM_BIGWEAPON","S_KMM_SMALLHEALTH","S_KMM_BIGHEALTH",
"SPR_KMMPICKUP",
"S_KEYZERASLEEP","S_KEYZERAWAKE","MT_KEYZER","SPR_WLKI","sfx_keyzer","MT_KEYZERFOLLOW","S_KOMBIHIDE",
"sfx_saexpl",
"sfx_sgood1","sfx_sgood2","sfx_sgood3","sfx_sgood4","sfx_sgood5","sfx_sgood6",
"sfx_shurt1","sfx_shurt2","sfx_shurt3","sfx_shurt4","sfx_kmmdmg",
"S_PLAY_REALLYCOOLANDING","sfx_kfstoo",
"MT_KOMBI_ENEMYSTUN")

sfxinfo[sfx_saexpl].caption = "Pop"
sfxinfo[sfx_wl4dmg].caption = "Damage"
sfxinfo[sfx_whurt0].caption = "No, no..."
sfxinfo[sfx_whurt1].caption = "No no..."
sfxinfo[sfx_whurt2].caption = "Oh boy..."
sfxinfo[sfx_whurt3].caption = "Oh boy..."
sfxinfo[sfx_whurt4].caption = "Grr..! no, no..."
sfxinfo[sfx_whurt5].caption = "Hee hee hee hee hee hee!"
sfxinfo[sfx_whurt6].caption = "Yeah!"
sfxinfo[sfx_whurt7].caption = "Hey!"
sfxinfo[sfx_wmhart].caption = "Mini-Heart"
sfxinfo[sfx_saring].caption = "Sparkle"
sfxinfo[sfx_saflik].caption = "Animal Escaping"
sfxinfo[sfx_wlcoi1].caption = "Small Coin"
sfxinfo[sfx_wlcoi2].caption = "Bronze Coin"
sfxinfo[sfx_wlcoi3].caption = "Silver Coin"
sfxinfo[sfx_shurt1].caption = "Grunt"
sfxinfo[sfx_shurt2].caption = "No way..- way..!"
sfxinfo[sfx_shurt3].caption = "H-Hey!"
sfxinfo[sfx_shurt4].caption = "H-Ha, ha ha ha!"
sfxinfo[sfx_sgood1].caption = "Grunt"
sfxinfo[sfx_sgood2].caption = "Ye-Yes!"
sfxinfo[sfx_sgood3].caption = "A-Alright!"
sfxinfo[sfx_sgood4].caption = "C'mon!"
sfxinfo[sfx_sgood5].caption = "Leave-Leave it to me!"
sfxinfo[sfx_sgood6].caption = "Too easy!"
sfxinfo[sfx_wllowh].caption = "/"
sfxinfo[sfx_keyzer].caption = "/"
sfxinfo[sfx_wltran].caption = "/"

states[S_PLAY_REALLYCOOLANDING] = {
	sprite = SPR_PLAY,
	frame = A|SPR2_LAND|FF_ANIMATE,
	tics = -1,
	nextstate = S_PLAY_REALLYCOOLANDING
}

mobjinfo[MT_WARIOLAND500COIN] = {
spawnstate = S_WARIOLAND500COIN,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_WARIOLAND500COIN] = {
	sprite = SPR_WLC4,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 6,
	var2 = 2,
	nextstate = S_WARIOLAND500COIN,
}

mobjinfo[MT_WARIOLAND100COIN] = {
spawnstate = S_WARIOLAND100COIN,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_WARIOLAND100COIN] = {
	sprite = SPR_WLC3,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 5,
	var2 = 2,
	nextstate = S_WARIOLAND100COIN,
}

mobjinfo[MT_WARIOLAND50COIN] = {
spawnstate = S_WARIOLAND50COIN,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_WARIOLAND50COIN] = {
	sprite = SPR_WLC2,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 5,
	var2 = 2,
	nextstate = S_WARIOLAND50COIN,
}

mobjinfo[MT_WARIOLAND10COIN] = {
spawnstate = S_WARIOLAND10COIN,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_WARIOLAND10COIN] = {
	sprite = SPR_WLC1,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 3,
	var2 = 2,
	nextstate = S_WARIOLAND10COIN,
}

mobjinfo[MT_KMM_SMALLWEAPON] = {
spawnstate = S_KMM_SMALLWEAPON,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_KMM_SMALLWEAPON] = {
	sprite = SPR_KMMPICKUP,
	frame = FF_ANIMATE|E,
	tics = -1,
	var1 = 1,
	var2 = 6,
	nextstate = S_KMM_SMALLWEAPON,
}

mobjinfo[MT_KMM_BIGWEAPON] = {
spawnstate = S_KMM_BIGWEAPON,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_KMM_BIGWEAPON] = {
	sprite = SPR_KMMPICKUP,
	frame = FF_ANIMATE|G,
	tics = -1,
	var1 = 1,
	var2 = 6,
	nextstate = S_KMM_BIGWEAPON,
}

mobjinfo[MT_KMM_SMALLHEALTH] = {
spawnstate = S_KMM_SMALLHEALTH,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_KMM_SMALLHEALTH] = {
	sprite = SPR_KMMPICKUP,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 1,
	var2 = 6,
	nextstate = S_KMM_SMALLHEALTH,
}

mobjinfo[MT_KMM_BIGHEALTH] = {
spawnstate = S_KMM_BIGHEALTH,
spawnhealth = 1000,
radius = 16*FRACUNIT,
height = 12*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_SPECIAL,
}

states[S_KMM_BIGHEALTH] = {
	sprite = SPR_KMMPICKUP,
	frame = FF_ANIMATE|C,
	tics = -1,
	var1 = 1,
	var2 = 6,
	nextstate = S_KMM_BIGHEALTH,
}

mobjinfo[MT_KEYZER] = {
spawnstate = S_KEYZERASLEEP,
spawnhealth = 1000,
radius = 4*FRACUNIT,
height = 8*FRACUNIT,
dispoffset = 0,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_SPECIAL,
}

states[S_KEYZERASLEEP] = {
	sprite = SPR_WLKI,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 7,
	var2 = 6,
	nextstate = S_KEYZERASLEEP,
}

states[S_KEYZERAWAKE] = {
	sprite = SPR_WLKI,
	frame = FF_ANIMATE|I,
	tics = -1,
	var1 = 3,
	var2 = 6,
	nextstate = S_KEYZERAWAKE,
}

mobjinfo[MT_KEYZERFOLLOW] = {
spawnstate = S_KOMBIHIDE,
spawnhealth = 1000,
radius = 4*FRACUNIT,
height = 8*FRACUNIT,
dispoffset = 0,
flags = MF_SCENERY|MF_SPECIAL|MF_NOGRAVITY|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING,
}

states[S_KOMBIHIDE] = {
	sprite = SPR_NULL,
	frame = A,
	tics = -1,
	var1 = 0,
	var2 = 0,
	nextstate = S_KOMBIHIDE,
}

mobjinfo[MT_WLHEALTHDISP] = {
spawnstate = S_WARIDISP,
spawnhealth = 4,
radius = mobjinfo[MT_PLAYER].radius/2,
height = mobjinfo[MT_PLAYER].radius/2,
dispoffset = 72,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING,
}

states[S_WARIDISP] = {
	sprite = SPR_WLHP,
	tics = -1,
	var1 = 0,
	var2 = 0,
	nextstate = S_WARIDISP,
}
end

rawset(_G, "cv_kombiwl4spawnhp", CV_RegisterVar({
	name = "k_wl4spawnhealth",
	defaultvalue = 0,
	flags = CV_SAVE|CV_SHOWMODIF|CV_NETVAR,
	PossibleValue = {MIN = 0, MAX = 64},
}))

rawset(_G, "cv_kombiwlsihearts", CV_RegisterVar({
	name = "k_wlsimaxhearts",
	defaultvalue = 5,
	flags = CV_SAVE|CV_SHOWMODIF|CV_NETVAR,
	PossibleValue = {MIN = 1, MAX = 10},
}))

rawset(_G, "kombiglobalhint", "")

local skin = "kombi"
local shieldtake = true
local hitsound = sfx_wl4dmg
local healthbar = 1
addHook("PlayerSpawn", function(player)
	player.kombimode = 0
	player.keyzerfollow = P_SpawnMobjFromMobj(player.realmo,0,0,0,MT_KEYZERFOLLOW)
	player.keyzerfollow.target = player.realmo
	player.kombismwpowerupstate = "small"
	player.kombi = $ or {}
	K_ResetWLTransformation(player.realmo)
end)

addHook("PlayerThink", function(player)
	if not player.mo return end
	if player.powers[pw_invulnerability] > 1
		local index = (((invulntics-player.powers[pw_invulnerability])/3)%#fireflowermap)+1
		player.mo.color = fireflowermap[index]
	elseif player.powers[pw_invulnerability] == 1
		player.mo.color = kombiSMWItems[player.kombismwpowerupstate].prefcolor or player.skincolor
	end
	if kombiwhogetswl4stuff[player.mo.skin] == "smw"
		if player.kombismwpowerupstate == "small" and K_GetSetting(player, "enableHealthSystem") then
			player.charflags = $|SF_NOJUMPSPIN
			player.charflags = $|SF_NOJUMPDAMAGE
			player.mo.eflags = $&~MFE_FORCESUPER
		else
			if not (skins[player.mo.skin].flags & SF_NOJUMPSPIN)
				player.charflags = $&~SF_NOJUMPSPIN
			end
			if not (skins[player.mo.skin].flags & SF_NOJUMPDAMAGE)
				player.charflags = $&~SF_NOJUMPDAMAGE
			end
			player.mo.eflags = $|MFE_FORCESUPER
		end
	end
	if player.kombi.minihearts == nil player.kombi.minihearts = 0 end
	if not player.wl4score player.wl4score = 0 end
	if player.rblxouchclock
		player.rblxouchclock = $-1
	end
	if player.smswater == nil player.smswater = 100*FRACUNIT end
	if player.kombi.health == nil and kombiwhogetswl4stuff[player.realmo.skin]
		if ultimatemode
			player.kombi.minihearts = 0
			player.kombi.health = 1
		else
			if kombiwhogetswl4stuff[player.realmo.skin] == "wlsi"
				player.kombi.health = cv_kombiwlsihearts.value*2
				player.kombi.minihearts = -32768
			elseif kombiwhogetswl4stuff[player.realmo.skin] == "sms"
				player.kombi.health = 8
				player.kombi.minihearts = -32768
			elseif kombiwhogetswl4stuff[player.realmo.skin] == "lbn"
				player.kombi.health = kombilbninjagostats[kombiunitmapping[player.mo.skin][1]][kombiunitmapping[player.mo.skin][2]][1]
				player.kombi.minihearts = -32768
			elseif kombiwhogetswl4stuff[player.realmo.skin] == "wl4"
				if (mapheaderinfo[gamemap].bonustype == 1)
					player.kombi.health = K_GetSetting(player, "maxHealthWL4")
					player.kombi.minihearts = -32768
				else
					player.kombi.minihearts = 0
					player.kombi.health = (K_GetSetting(player, "spawnHealthWL4") or K_GetSetting(player, "maxHealthWL4")/2) or 1
				end
			end
		end
		if player.kombi.minihearts == nil player.kombi.minihearts = -32768 end
	end
	if player.rblxmaxhp == nil player.rblxmaxhp = 100 return end
	if player.rblxhp == nil or (player.rblxhp <= 0 and ((player.playerstate & PST_LIVE) or (player.playerstate & PST_REBORN)))
		player.rblxhp = player.rblxmaxhp*FRACUNIT
	end
	if not player.keyzerfollow
		player.keyzerfollow = P_SpawnMobjFromMobj(player.realmo,0,0,0,MT_KEYZERFOLLOW)
		player.keyzerfollow.target = player.realmo
	end
	if player.realmo and not kombiwhogetswl4stuff[player.realmo.skin] == "wlsi"
	and player.kombi.health > K_GetSetting(player, "maxHealthWL4")
		player.kombi.health = K_GetSetting(player, "maxHealthWL4")
	end
	if player.realmo and kombiwhogetswl4stuff[player.realmo.skin]
	and player.kombi.minihearts
	and player.kombi.minihearts > 7
	and player.kombi.health
	and player.kombi.health < K_GetSetting(player, "maxHealthWL4")
		player.kombi.health = $ + 1
		player.kombi.minihearts = $ - 8
	end
	if player.kombi.minihearts and player.kombi.minihearts > 8
		player.kombi.minihearts = 8
	end
	if (maptol & TOL_NIGHTS)
		player.kombi.health = 8
	end
end)

local actualhealth
local xpos
local ypos
local minrings = 2

function A_HLExplode(actor, range)
	if not (actor and actor.valid) then return end -- Ensure the actor exists

	local function DamageNearby(refmobj, foundmobj)
		if not foundmobj or foundmobj == refmobj then return end -- Skip if no object or self
		if not P_CheckSight(refmobj, foundmobj) then return end -- Skip if we don't have a clear view
		if foundmobj.type == MT_SPIKE then P_KillMobj(foundmobj, refmobj, refmobj, DMG_NUKE) return end
		if not (foundmobj.flags & MF_SHOOTABLE) then return end -- Don't attempt to hurt things that shouldn't be hurt in the first place

		local dist = HL_GetDistance(refmobj, foundmobj)
		if dist > range then return end -- Only affect objects within range

		-- Calculate and apply damage
		P_DamageMobj(refmobj, foundmobj, 1, DMG_NUKE)
	end

	-- Process nearby objects for damage and boosting
	searchBlockmap("objects", DamageNearby, actor, actor.x - range, actor.x + range, actor.y - range, actor.y + range)
end

local kombiCustomHitBuffer = flashingtics

addHook("PlayerThink", function(player)
	if not player.mo return end
	/*
	if player.wl4score-req >= 0
		player.kombicrownbonus = 4
	elseif player.wl4score-(req/2) >= 0
		player.kombicrownbonus = 2
	elseif player.wl4score-(req/4) >= 0
		player.kombicrownbonus = 1
	else
		player.kombicrownbonus = 0
	end
	*/
	-- print(player.mo.momz)
	if not player.mo.firedelay and player.mo.turns and player.mo.turns == 4
		player.mo.firedelay = 4*TICRATE
		player.mo.turns = 5
		player.kombi.speedcap = true
		player.normalspeed = skins[player.realmo.skin].normalspeed/10
	end
	if player.mo.turns and player.mo.turns > 4
		if player.mo.firedelay == 0
			player.mo.transformation = 0
			player.mo.turns = 0
			player.mo.color = skins[player.realmo.skin].prefcolor
			COM_BufInsertText(player, "tunes -default")
			player.kombi.speedcap = false
			player.normalspeed = skins[player.realmo.skin].normalspeed
		end
	end
	if player.mo.firedelay player.mo.firedelay = $-1 end
	if not player.realmo.transformation
		player.realmo.transformation = 0
	end
	if not player.leveltimeadd
		player.leveltimeadd = 0
	end
	if player.mo.transformation == TR_FIRE and player.mo.turns and player.mo.turns <= 4
		if ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo)) and not player.mo.state == S_PLAY_RUN player.mo.state = S_PLAY_RUN end
		player.drawangle = player.mo.fireangle
		P_InstaThrust(player.mo,player.mo.fireangle,30*FRACUNIT)
	elseif player.mo.transformation == TR_FLAT
		if not ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo))
			player.mo.momz = $ - (P_GetMobjGravity(player.mo)/3)
		end
		if kombi.charDefs[player.mo.skin].squashAndStretch
			player.realmo.spriteyscale = $/4 -- always reset before we run this
			player.realmo.spritexscale = 5*$/3
		else
			player.realmo.spriteyscale = FRACUNIT/4
			player.realmo.spritexscale = 5*FRACUNIT/3
		end
		player.normalspeed = 1*skins[player.realmo.skin].normalspeed/3
		player.kombi.speedcap = true
	end
	if ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo)) and player.mo.transformation == TR_ZOMBIE
		player.mo.transformation = TR_ZOMBIEACTIVE
	end
	if player.mo.transformation == TR_FIRE
		player.mo.color = SKINCOLOR_KOMBIAKAI
	end
	if player.mo.transformation == TR_ZOMBIE or player.mo.transformation == TR_ZOMBIEACTIVE
		if player.mo.transformation == TR_ZOMBIE
			player.mo.momx = 0
			player.mo.momy = 0
		end
		player.kombi.speedcap = true
		player.normalspeed = skins[player.realmo.skin].normalspeed/7
		player.mo.color = SKINCOLOR_GREEN
	end
	if player.mo.transformation == TR_PUFFY
		P_SetObjectMomZ(player.mo, FRACUNIT*4, false)
		player.kombi.speedcap = true
		player.normalspeed = skins[player.realmo.skin].normalspeed/7
		if player.mo.subsector.sector
			local sector = player.mo.subsector.sector
			if P_MobjFlip(player.mo) > 0
				if player.mo.z+player.mo.height >= sector.ceilingheight
					K_ResetWLTransformation(player.mo)
				end
			else

			end
		end
	end
	if (player.realmo.eflags & MFE_UNDERWATER) and player.mo.transformation
		K_ResetWLTransformation(player.mo)
	end
	if player.kmbiinstaclock
		player.kmbiinstaclock = $-1
		if player.kombismwpowerupstate == "small"
			if player.kmbiinstaclock > 0
				player.mo.state = S_PLAY_ROLL
				if not (skins[player.mo.skin].flags & SF_NOJUMPDAMAGE)
					player.charflags = $&~SF_NOJUMPDAMAGE
					player.pflags = $&~PF_NOJUMPDAMAGE
				end
			else
				player.mo.state = S_PLAY_FALL
			end
		end
	end

	if player.footstoolhitlag then
		player.footstoolhitlag = $-1
		player.powers[pw_flashing] = 3
		if not player.footstoolhitlag then
			K_ResumeMomentum(player)
			A_HLExplode(player.mo, 128*FRACUNIT)
			player.mo.state = S_PLAY_SPRING
			player.powers[pw_flashing] = 0
		end
	end
	if player.kombi and player.kombi.hitbuffer then
		player.kombi.hitbuffer = $-1
	end
	if (player.kombi.hitbuffer
		and kombiCustomHitBuffer - player.kombi.hitbuffer >= TICRATE)
		and (not P_IsObjectOnGround(player.mo)
		and (player.cmd.buttons & BT_JUMP))
	then -- TODO: Attrib to character map
		P_DoJump(player, true)
		P_SetObjectMomZ(player.mo, FixedMul(FRACUNIT*9/2, player.jumpfactor*2), false)
		player.kombi.hoverframes = TICRATE
		player.pflags = $|PF_STARTJUMP
		player.powers[pw_flashing] = $ - 1
		player.kombi.hitbuffer = 0
	end
	if player.kombi.trezstompwait then
		player.kombi.trezstompwait = $-1
	end
end)

addHook("ShouldDamage", function(target, inf, source, dmg, dmgType)
	if target.player.powers[pw_carry] then return end
	if dmgType == DMG_CRUSHED then
		if not target.transformation
			S_StartSound(target, P_RandomRange(sfx_whurt0,sfx_whurt7))
			S_StartSound(target, sfx_wltran)
			target.transformation = TR_FLAT
			S_ChangeMusic("wl3fla", true, player)
		end
		return false
	end
	if target.player.kmbiinstaclock
		return false
	end
end, MT_PLAYER)

rawset(_G, "kombisfxbank", { -- voicebanks
	["kombi"] = {
				pain = {sfx_shurt1,sfx_shurt2,sfx_shurt3,sfx_shurt4},
				cheer = {sfx_sgood1,sfx_sgood2,sfx_sgood3,sfx_sgood4,sfx_sgood5,sfx_sgood6},
				},
}) -- Avaryce doesn't need it since we default to WL4 anyway

local function P_AdventureRingBurst(player, rings)
	if not rings then return end -- No rings to burst, exit early

	local is2D = twodlevel or (player.mo.flags2 & MF2_TWOD) ~= 0
	local burstAngle = is2D and (ANGLE_90 + ANGLE_11hh) or player.realmo.angle
	local ringthrow = FRACUNIT + FixedDiv(player.losstime << FRACBITS, 10 * TICRATE << FRACBITS)

	local classicRingAngle = ANGLE_90 + ANGLE_11hh
	local classicRingSpeed = 8 * FRACUNIT
	local baseThrust = FixedMul(FixedMul(2 * FRACUNIT, ringthrow), player.mo.scale)

	for i = 1, rings do
		local ring = P_SpawnMobjFromMobj(player.realmo, 0, 0, player.mo.height, MT_FLINGRING)
		ring.fuse = 8 * TICRATE

		if not is2D then
			-- Adventure-style behavior
			ring.angle = burstAngle
			ring.momx = FixedMul(cos(ring.angle), baseThrust)
			ring.momy = FixedMul(sin(ring.angle), baseThrust)
			ring.momz = 4 * FRACUNIT
			burstAngle = $ + FixedAngle(FRACUNIT * 360 / rings)
		else
			-- Classic-style behavior
			local thrust = FixedMul(classicRingSpeed, ringthrow) * player.mo.scale
			ring.momx = FixedMul(cos(classicRingAngle), thrust)
			ring.momz = FixedMul(sin(classicRingAngle), thrust)

			if (i - 1) % 2 ~= 0 then
				ring.momx = -ring.momx
				classicRingAngle = $ + ANGLE_22h
			end

			if i == 16 then
				classicRingSpeed = classicRingSpeed / 2
				classicRingAngle = ANGLE_90 + ANGLE_11hh
			end
		end
	end

	player.losstime = $ + 10 * TICRATE
end

-- Helper: Play pain sound based on skin's sound bank
local function playPainSound(target)
	if kombisfxbank[target.skin] then
		S_StartSound(target, kombisfxbank[target.skin].pain[P_RandomRange(1, #kombisfxbank[target.skin].pain)])
	else
		S_StartSound(target, P_RandomRange(sfx_whurt0, sfx_whurt7))
	end
end

-- Helper: Award bonus score to the attacker if appropriate
local function maybeAwardScore(inf, dmgType)
	if not (dmgType & DMG_DEATHMASK) and inf and (not inf.type or inf.type ~= MT_EGGMAN_ICON) and inf.player then
		P_AddPlayerScore(inf.player, 50)
	end
end

-- Helper: Calculate damage based on object properties; divisor and default damage are parameters.
local function calculateDamage(inf, divisor, defaultDamage)
	if inf and inf.valid and FixedMul(inf.radius * 2, inf.height) / divisor > 0 then
		return max(1, FixedSqrt(FixedMul(inf.radius * 2, inf.height) / divisor))
	else
		return defaultDamage
	end
end

-- ROBLOX Damage Handler
local function handleRBLX(target, inf, src, dmgType)
	maybeAwardScore(inf, dmgType)
	if target.player.powers[pw_shield] and shieldtake then
		target.player.powers[pw_flashing] = 50
		P_DoPlayerPain(target.player, src, inf)
		P_RemoveShield(target.player)
	else
		target.player.powers[pw_flashing] = 18
		target.player.timeshit = target.player.timeshit + 1
		P_PlayerEmeraldBurst(target.player, false)
		P_PlayerWeaponAmmoBurst(target.player)
		P_PlayerFlagBurst(target.player, false)
		local damage = calculateDamage(inf, 20, 15 * FRACUNIT)
		if damage >= 5 * FRACUNIT then
			target.player.rblxouchclock = 35
		end
		target.player.rblxhp = target.player.rblxhp - damage
		if target.player.rblxhp <= 0 then
			P_KillMobj(target, inf, src)
		elseif target.player.kombi.health == 1 then
			target.player.leveltimeadd = leveltime % 53
		end
	end
end

-- Wario Land: Shake It!! Damage Handler
local function handleWLSI(target, inf, src, dmgType)
	maybeAwardScore(inf, dmgType)
	if target.player.powers[pw_shield] and shieldtake then
		target.player.powers[pw_flashing] = 50
		P_DoPlayerPain(target.player, src, inf)
		S_StartSound(target, hitsound)
		P_RemoveShield(target.player)
	else
		local damage = calculateDamage(inf, 200, 3)
		target.player.kombi.health = target.player.kombi.health - damage
		target.player.powers[pw_flashing] = 50
		P_DoPlayerPain(target.player, src, inf)
		S_StartSound(target, hitsound)
		P_PlayerEmeraldBurst(target.player, false)
		P_PlayerWeaponAmmoBurst(target.player)
		P_PlayerFlagBurst(target.player, false)
		if target.player.kombi.health <= 0 and target.player.kombi.minihearts < 8 then
			P_KillMobj(target, inf, src)
		elseif target.player.kombi.health == 1 then
			target.player.leveltimeadd = leveltime % 53
		end
	end
end

-- Super Mario World Damage Handler
local function handleSMW(target, inf, src, dmgType)
	maybeAwardScore(inf, dmgType)
	local powerdownsfx = kombiSMWItems["small"].pickupsfx or sfx_mwmush
	if target.player.powers[pw_shield] and shieldtake then
		target.player.powers[pw_flashing] = 50
		P_DoPlayerPain(target.player, src, inf)
		S_StartSound(target, powerdownsfx)
		P_RemoveShield(target.player)
	else
		target.player.powers[pw_flashing] = 50
		P_DoPlayerPain(target.player, src, inf)
		P_PlayerEmeraldBurst(target.player, false)
		P_PlayerWeaponAmmoBurst(target.player)
		P_PlayerFlagBurst(target.player, false)
		if target.player.kombismwpowerupstate == "small" then
			if target.player.rings <= minrings then
				P_KillMobj(target, inf, src)
			else
				target.player.rings = target.player.rings / 2
				P_AdventureRingBurst(target.player, min(target.player.rings / 2, 32))
				powerdownsfx = sfx_shldls
			end
		else
			K_SetPowerUp(target, "small")
		end
		S_StartSound(target, powerdownsfx)
	end
end

-- Super Mario Sunshine Damage Handler
local function handleSMS(target, inf, src, dmgType)
	maybeAwardScore(inf, dmgType)
	local damage = calculateDamage(inf, 600, 1)
	target.player.kombi.health = target.player.kombi.health - damage
	if (dmgType & DMG_ELECTRIC) ~= 0 then
		target.player.powers[pw_flashing] = 135
		target.player.pause = 53
	else
		P_DoPlayerPain(target.player, src, inf)
	end
	target.player.timeshit = target.player.timeshit + 1
	S_StartSound(target, hitsound)
	P_PlayerEmeraldBurst(target.player, false)
	P_PlayerWeaponAmmoBurst(target.player)
	P_PlayerFlagBurst(target.player, false)
	if target.player.kombi.health <= 0 then
		P_KillMobj(target, inf, src)
	elseif target.player.kombi.health == 1 then
		target.player.leveltimeadd = leveltime % 53
	end
end

-- Wario Land 4/Default Damage Handler
local function handleDefault(target, inf, src, dmgType)
	maybeAwardScore(inf, dmgType)
	if target.player.powers[pw_shield] and shieldtake then
		target.player.powers[pw_flashing] = 50
		P_DoPlayerPain(target.player, src, inf)
		S_StartSound(target, hitsound)
		P_RemoveShield(target.player)
	else
		target.player.powers[pw_flashing] = 50
		target.player.kombi.health = target.player.kombi.health - 1
		P_DoPlayerPain(target.player, src, inf)
		S_StartSound(target, hitsound)
		P_PlayerEmeraldBurst(target.player, false)
		P_PlayerWeaponAmmoBurst(target.player)
		P_PlayerFlagBurst(target.player, false)
		if target.player.kombi.health == 0 and target.player.kombi.minihearts < 8 then
			P_KillMobj(target, inf, src)
		elseif target.player.kombi.health == 1 then
			target.player.leveltimeadd = leveltime % 53
		end
	end
end

local function HL_GetDamage(inf)
    if not K_MMStats[inf.type] then return end
    local dmgstats = K_MMStats[inf.type]
    local objdamage = dmgstats and dmgstats.damage or {}

    if objdamage.min and objdamage.max then
        local max = objdamage.max
        local min = objdamage.min
        local increment = objdamage.increments
        local divisor = increment or min
        return (P_RandomByte() % (max / divisor) + 1) * divisor
    else
        return objdamage.dmg
    end
end

local function handleMM(target, inf, src, dmg, dmgType)
	if not target.player.kombimm then print("No pips?") return end
    local inf = (K_MMStats[src and src.type] and K_MMStats[src and src.type].damage and K_MMStats[src and src.type].damage.preferaggressor) and inf or src
	if not inf then
		target.player.kombimm.curpips = target.player.kombimm.curpips - 3
		target.player.powers[pw_flashing] = 50
		P_DoPlayerPain(target.player)
		return
	end
    local hookeddamage = kombi.RunHook("DoMMDamage", target, inf, src, dmg, dmgType)

    if not (dmgType & DMG_DEATHMASK) and inf and inf.type ~= MT_EGGMAN_ICON then
        if inf.player then
            P_AddPlayerScore(inf.player, 50)
        end
    end

    if not inf then return end

    local damage = hookeddamage or inf.hl1damage or HL_GetDamage(inf)

    if not K_MMStats[inf.type] then
        K_MMStats[inf.type] = { damage = { dmg = 0 } }
    end

	target.player.powers[pw_flashing] = 50
	P_DoPlayerPain(target.player, src, inf)
    P_PlayerEmeraldBurst(target.player, false)
    P_PlayerWeaponAmmoBurst(target.player)
    P_PlayerFlagBurst(target.player, false)

    target.player.kombimm.curpips = target.player.kombimm.curpips - (damage ~= nil and damage or inf.damage or 3)

	S_StartSound(target, sfx_kmmdmg)

	if target.player.kombimm.curpips <= 0 then P_KillMobj(target, inf, src, dmgType|(target.player.kombimm.curpips < 8 and DMG_NUKE or 0)) end
end

local soundignorelist = {
	rblx = true,
	smw = true
}

-- Main hook for player damage
addHook("MobjDamage", function(target, inf, src, dmg, dmgType)
	-- Early out: Not part of the mod in the first place
	if not kombiwhogetswl4stuff[target.skin] then return end

	-- Early out: NiGHTS mode is active
	if (target.player.powers[pw_carry] == CR_NIGHTSMODE or target.player.powers[pw_carry] == CR_NIGHTSFALL) then return end

	if target.player.kombi and target.player.kombi.hitbuffer then
		-- target.state = S_PLAY_FALL
		return true
	end
	target.player.kombi =  $ or {}
	target.player.kombi.hitbuffer = TICRATE*2

	-- Early out: Spike damage during spinjumping
	if dmgType == DMG_SPIKE and target.player.spinjumping and abs(target.momz) >= 3 * FRACUNIT then
		if target.player.kombispinabil == "rico" then
			P_SetObjectMomZ(target, min(60*FRACUNIT, (abs(target.momz)-22*FRACUNIT)*3), false)
			target.player.footstoolhitlag = TICRATE * 17 / 57
			target.state = S_PLAY_REALLYCOOLANDING
			K_PauseMomentum(target.player)
			S_StartSound(target, sfx_kfstoo)
			target.player.spinjumping = false
			target.player.kombispinabil = "riconobounce"
		else
			S_StartSound(target, sfx_kmwkik)
			P_SetObjectMomZ(target, -3 * target.momz / 4, false)
		end
		return true
	end


	target.punchtime = 0
	target.headbashing = 0

	-- Early out: Ignore fire damage if already transformed to fire
	if target.transformation == TR_FIRE and dmgType == DMG_FIRE then
		return true
	end

	-- WL4 transformation hook - if conditions match, apply transformation and exit
	if kombiwhogetswl4stuff[target.skin] and not (target.player.powers[pw_super] or target.player.powers[pw_flashing]) then
		if K_GetSetting(target.player, "enableTransformations") and inf and kombimobjtransformations[inf.type] then
			if K_SetWLTransformation(target, kombimobjtransformations[inf.type]) then
				playPainSound(target)
			end
			return true
		end
	end

	-- For non-"rblx"/"smw" types, play a pain sound
	if not (kombiwhogetswl4stuff[target.skin] == "rblx" or kombiwhogetswl4stuff[target.skin] == "smw" or kombiwhogetswl4stuff[target.skin] == "mm") then
		playPainSound(target)
	end

	-- Handle WL4 health mechanics, if allowed
	if K_GetSetting(target.player, "enableHealthSystem") and kombiwhogetswl4stuff[target.skin] then
		local skinType = kombiwhogetswl4stuff[target.skin]
		if skinType == "rblx" then
			handleRBLX(target, inf, src, dmgType)
		elseif skinType == "wlsi" then
			handleWLSI(target, inf, src, dmgType)
		elseif skinType == "smw" then
			handleSMW(target, inf, src, dmgType)
		elseif skinType == "sms" then
			handleSMS(target, inf, src, dmgType)
		elseif skinType == "mm" then
			handleMM(target, inf, src, dmg, dmgType)
		elseif skinType == "lbn" then
		else
			handleDefault(target, inf, src, dmgType)
		end
	else
		-- Fallback: ring loss if available, otherwise kill the target
		if target.player.powers[pw_shield] and shieldtake then
			target.player.powers[pw_flashing] = 50
			P_DoPlayerPain(target.player, src, inf)
			S_StartSound(target, hitsound)
			P_RemoveShield(target.player)
		elseif target.player.rings and target.player.rings > 0 then
			P_PlayRinglossSound(target)
			local maxrings = K_GetSetting(target.player, "maxRingDrop")
			maxrings = ($ != nil) and $ or 32
			P_AdventureRingBurst(target.player, min(target.player.rings, maxrings))
			P_DoPlayerPain(target.player, src, inf)
			P_PlayerEmeraldBurst(target.player, false)
			P_PlayerWeaponAmmoBurst(target.player)
			P_PlayerFlagBurst(target.player, false)
			target.player.rings = 0
		else
			P_KillMobj(target, inf, src)
		end
	end

	-- Coin spawning
	local dropValue = target.health > 0 and K_GetSetting(target.player, "treasureDropAmount") or 310000
	target.spawning = min(dropValue, target.player.wl4score)
	target.player.wl4score = target.player.wl4score - target.spawning

	while target.spawning >= 10 do
		SpawnCoins(target, target.spawning)
	end
	target.player.wl4score = target.player.wl4score + target.spawning

	return true
end, MT_PLAYER)

addHook("MobjDeath", function(target, inf, src, dmgType)
	target.player.kombi.health = 0
end, MT_PLAYER)

addHook("MobjThinker", function(mobj)
	A_CapeChase(mobj.target,1,0)
	if mobj.target.player
		local player = mobj.target.player
	end
	mobj.frame = player.kombi.health
	print("Active!",mobj.x)
end, MT_WLHEALTHDISP)
/*
local bionikDropWeights = {
    { item = nil, weight = 20 },                           -- Nothing (19/128) + 1-up (1/128)
    { item = MT_WARIOLAND100COIN, weight = 55 },           -- Bonus Ball (55/128), reduced from 69 for less dominance
    { item = MT_KMM_SMALLWEAPON, weight = 18 },            -- Small Weapon (18/128), slightly increased for more utility
    { item = MT_KMM_SMALLHEALTH, weight = 18 },            -- Small Health (18/128), to match small weapon drops
    { item = MT_KMM_BIGWEAPON, weight = 8 },               -- Large Weapon (8/128), increased from 2 to reward skill
    { item = MT_KMM_BIGHEALTH, weight = 8 },               -- Large Health (8/128), balanced with Big Weapon for consistency
}
*/
local bionikDropWeights = {
    { item = nil, weight = 20 },                           -- Nothing (19/128) + 1-up (1/128)
    { item = MT_KMM_SMALLWEAPON, weight = 18*2+55 },            -- Small Weapon (18/128), slightly increased for more utility
    { item = MT_KMM_BIGWEAPON, weight = 16 },               -- Large Weapon (8/128), increased from 2 to reward skill
}

local totalWeight = 128  -- The sum of all weights is explicitly 128

-- Weighted random selection function
local function getWeightedDrop()
    local roll = P_RandomRange(1, totalWeight)
    for _, drop in ipairs(bionikDropWeights) do
        if roll <= drop.weight then
            return drop.item  -- Can return nil for "Nothing"
        end
        roll = roll - drop.weight
    end
end

local function getChainValue(chain)
	if chain == 1 then
		return 100
	elseif chain == 2 then
		return 200
	elseif chain == 3 then
		return 500
	elseif chain >= 4 and chain <= 14 then
		return 1000
	elseif chain >= 15 then
		return 10000
	end
end

addHook("MobjDeath", function(mo, inf, src)
    -- first bail out if there is no valid source player
    if not src or not src.player then return end

	if GT_FANGSHEISTWL4GBA then
		if gametype != GT_FANGSHEISTWL4GBA then return end
	end

    -- allow any real enemy/boss OR our special stun‑actor
    if mo.type ~= MT_KOMBI_ENEMYSTUN
       and (mo.flags & (MF_ENEMY|MF_BOSS)) == 0
       then return end

	-- don't allow characters with non-WL4 behaviors to reap the rewards of the privileged
    if not kombiwhogetswl4stuff[src.skin] then return end

	local player = src.player
	if player.kombi then
		player.kombi[mo.flags & MF_BOSS and "bosssc" or "enemysc"] = ($ or 0) + getChainValue((player.scoreadd or 0) + (mo.info.spawnhealth) or 1)
	end
	if (mo.flags & MF_BOSS) then return end
	-- Don't check for console command in the above "if" to not scam the player out of health if they decide to enable it again like the cowards they are
	if K_GetSetting(player, "enableHealthSystem") == "On" -- ...But we don't want to keep the auditory information despite this
		S_StartSound(mo, sfx_wmhart)
	end
	if player.kombi.minihearts != nil player.kombi.minihearts = $+1 end
	if player.kombi.minihearts -- do this to make places like the GHZ Armageddon Shield area give you the health it's supposed to
	and player.kombi.minihearts > 7
	and player.kombi.health
	and player.kombi.health < player.kombi.maxhealth
		player.kombi.health = $ + 1
		player.kombi.minihearts = 0
	end
	if mo.type == MT_PLAYER
		mo.spawning = mo.player.wl4score
		mo.player.wl4score = $-mo.spawning
		repeat
			SpawnCoins(mo, mo.spawning)
		until mo.spawning < 10
	else
		mo.spawning = coinlist[mo.type or (mo.kombi and mo.kombi.oldmobj and mo.kombi.oldmobj.type)] or 50
		repeat
			SpawnCoins(mo, mo.spawning)
		until mo.spawning < 10
	end
	local type = mo.type
	if (src) and (player) and (kombiwhogetswl4stuff[src.skin] or (player.bot and kombiwhogetswl4stuff[player.botleader.realmo.skin])) and not ((type > MT_BUGGLE) and (type < MT_SPINBOBERT_FIRE2))
		and not ((type > MT_COIN) and (type <= MT_SHLEEP))
		and not (type == MT_FANG)
		local flickysfx = P_SpawnMobjFromMobj(mo,0,0,0,MT_THOK)
		flickysfx.tics,flickysfx.fuse = 60,60 flickysfx.flags2 = MF2_DONTDRAW flickysfx.spriteyscale = 1
		S_StartSound(flickysfx, sfx_saflik)
		S_StartSound(flickysfx, sfx_saexpl) -- should be available since X-Tra freeslots before we could potentially even do this
		if src.skin == "bionik"
			local drop = getWeightedDrop()
			if drop then
				P_SpawnMobjFromMobj(mo, 0, 0, 0, drop)
			end
		end

		if not mo.spawnedsaexplosion --Makes the mod stackable and modifyable. You can add it to a MobjSpawn hook for example.
		and not mo.player --...duh.

			mo.spawnedsaexplosion = true
			mo.flags2 = $|MF2_DONTDRAW
			mo.spritexscale,mo.spriteyscale = 1,1

			local expl = P_SpawnMobjFromMobj(mo, 0, 0, 0, MT_SAEXPL)
			expl.scale = max(mo.scale, mo.height/32) --A bigger explosion the bigger you are!
			expl.target = mo
		end
	end
end)

local function CoinThinker(mobj)
	if mobj.collectwait
		mobj.collectwait = $ - 1
	end
	mobj.scale = 2*FRACUNIT
end

local function CoinSpawn(mobj)
	if not mobj and not mobj.valid return end
	if not ((mobj.flags2 & MF2_TWOD) or twodlevel)
		mobj.angle = FixedAngle(P_RandomRange(0, 359)*FRACUNIT)
	end
	P_Thrust(mobj, mobj.angle, 6*FRACUNIT)
	P_SetObjectMomZ(mobj, 12*FRACUNIT)
	mobj.collectwait = 13
end

local function WariYahoo(mobj)
	if kombisfxbank[mobj.skin]
		S_StartSound(mobj, kombisfxbank[mobj.skin].cheer[P_RandomRange(1,#kombisfxbank[mobj.skin].cheer)])
	else
		S_StartSound(mobj, P_RandomRange(sfx_waow0,sfx_waow18))
	end
end

addHook("TouchSpecial", function(mobj,toucher) --I swear there's a way to pass custom arguments to these that i just don't know about
	if not kombiwhogetswl4stuff[toucher.skin] or mobj.collectwait return true end
	if not toucher.player.botleader toucher.player.wl4score = $+10 else toucher.player.botleader.wl4score = $+10 end
	S_StartSound(toucher, sfx_wlcoi1)
	mobj.state = S_NULL
end, MT_WARIOLAND10COIN)

addHook("TouchSpecial", function(mobj,toucher)
	if not kombiwhogetswl4stuff[toucher.skin] or mobj.collectwait return true end
	if not toucher.player.botleader toucher.player.wl4score = $+50 else toucher.player.botleader.wl4score = $+50 end
	S_StartSound(toucher, sfx_wlcoi2)
	mobj.state = S_NULL
end, MT_WARIOLAND50COIN)

addHook("TouchSpecial", function(mobj,toucher)
	if not kombiwhogetswl4stuff[toucher.skin] or mobj.collectwait return true end
	if not toucher.player.botleader toucher.player.wl4score = $+100 else toucher.player.botleader.wl4score = $+100 end
	S_StartSound(toucher, sfx_wlcoi3)
	mobj.state = S_NULL
end, MT_WARIOLAND100COIN)

addHook("TouchSpecial", function(mobj,toucher)
	if not kombiwhogetswl4stuff[toucher.skin] or mobj.collectwait return true end
	if not toucher.player.botleader toucher.player.wl4score = $+500 else toucher.player.botleader.wl4score = $+500 end
	S_StartSound(toucher, sfx_wlcoi4)
	mobj.state = S_NULL
end, MT_WARIOLAND500COIN)

addHook("MobjSpawn", CoinSpawn, MT_WARIOLAND10COIN)
addHook("MobjSpawn", CoinSpawn, MT_WARIOLAND50COIN)
addHook("MobjSpawn", CoinSpawn, MT_WARIOLAND100COIN)
addHook("MobjSpawn", CoinSpawn, MT_WARIOLAND500COIN)
addHook("MobjThinker", CoinThinker, MT_WARIOLAND10COIN)
addHook("MobjThinker", CoinThinker, MT_WARIOLAND50COIN)
addHook("MobjThinker", CoinThinker, MT_WARIOLAND100COIN)
addHook("MobjThinker", CoinThinker, MT_WARIOLAND500COIN)

addHook("TouchSpecial", function(mobj,toucher)
	if not toucher.player return true end
	if not toucher.player.kombimm or mobj.collectwait return true end
	if toucher.player.kombimm.curpips >= toucher.player.kombimm.maxpips return true end
	toucher.player.kombimm.curpips = $+2
	mobj.state = S_NULL
end, MT_KMM_SMALLHEALTH)

addHook("TouchSpecial", function(mobj,toucher)
	if not toucher.player return true end
	if not toucher.player.kombimm or mobj.collectwait return true end
	if toucher.player.kombimm.curpips >= toucher.player.kombimm.maxpips return true end
	toucher.player.kombimm.curpips = $+10
	mobj.state = S_NULL
end, MT_KMM_BIGHEALTH)

addHook("TouchSpecial", function(mobj,toucher)
	if not toucher.player return true end
	if not toucher.player.kombimm or mobj.collectwait return true end
	if KMM_WpnStats[toucher.player.kombimm.weapon].energy < 1 return true end
	if toucher.player.kombimm.ammo[toucher.player.kombimm.weapon] >= KMM_WpnStats[toucher.player.kombimm.weapon].energy return true end
	local refill = 2
	refill = FixedMul($, FixedDiv(KMM_WpnStats[toucher.player.kombimm.weapon].energy, 28))
	toucher.player.kombimm.ammo[toucher.player.kombimm.weapon] = $+refill
	mobj.state = S_NULL
end, MT_KMM_SMALLWEAPON)

addHook("TouchSpecial", function(mobj,toucher)
	if not toucher.player return true end
	if not toucher.player.kombimm or mobj.collectwait return true end
	if KMM_WpnStats[toucher.player.kombimm.weapon].energy < 1 return true end
	if toucher.player.kombimm.ammo[toucher.player.kombimm.weapon] >= KMM_WpnStats[toucher.player.kombimm.weapon].energy return true end
	local refill = 10
	refill = FixedMul($, FixedDiv(KMM_WpnStats[toucher.player.kombimm.weapon].energy, 28))
	toucher.player.kombimm.ammo[toucher.player.kombimm.weapon] = $+refill
	mobj.state = S_NULL
end, MT_KMM_BIGWEAPON)

local function MMPickupSpawn(mobj)
	P_SetObjectMomZ(mobj, 12*FRACUNIT)
	mobj.collectwait = 13
end

local function MMPickupThinker(mobj)
	if mobj.collectwait
		mobj.collectwait = $ - 1
	end
	mobj.scale = 2*FRACUNIT
	mobj.color = consoleplayer.realmo and consoleplayer.realmo.color
end

addHook("MobjSpawn", MMPickupSpawn, MT_KMM_SMALLHEALTH)
addHook("MobjSpawn", MMPickupSpawn, MT_KMM_BIGHEALTH)
addHook("MobjSpawn", MMPickupSpawn, MT_KMM_SMALLWEAPON)
addHook("MobjSpawn", MMPickupSpawn, MT_KMM_BIGWEAPON)
addHook("MobjThinker", MMPickupThinker, MT_KMM_SMALLHEALTH)
addHook("MobjThinker", MMPickupThinker, MT_KMM_BIGHEALTH)
addHook("MobjThinker", MMPickupThinker, MT_KMM_SMALLWEAPON)
addHook("MobjThinker", MMPickupThinker, MT_KMM_BIGWEAPON)

-- Hook for the active Keyzer (MT_KEYZER)
addHook("MobjThinker", function(mobj)
    if mobj.target then
        if P_IsObjectOnGround(mobj.target) then
            mobj.__last_valid_ground = { x = mobj.target.x, y = mobj.target.y, z = mobj.target.z }
        end
        -- For Keyzer, check that its target has a target with valid health.
        if not (mobj.target.target and mobj.target.target.health) then
            -- We may have collected Keyzer if we're following something, so get rid of our target.
            if mobj.target then
                token = token - 1
				mobj.target = nil
				mobj.awake = false
				mobj.state = S_KEYZERASLEEP
				if mobj.__last_valid_ground then
					P_SetOrigin(mobj,
						mobj.__last_valid_ground.x,
						mobj.__last_valid_ground.y,
						mobj.__last_valid_ground.z)
				end
            end
            return
        end
    end

    mobj.scale = 2 * FRACUNIT
    if mobj.awake and mobj.target then
        A_HomingChase(mobj,
            R_PointToDist2(mobj.x, mobj.y, mobj.target.x, mobj.target.y) / 3,
            0)
    end
end, MT_KEYZER)

-- Hook for KeyzerFollow (MT_KEYZERFOLLOW)
addHook("MobjThinker", function(mobj)
    if mobj.target then
        if P_IsObjectOnGround(mobj.target) then
            mobj.__last_valid_ground = { x = mobj.target.x, y = mobj.target.y, z = mobj.target.z }
        end
        -- Set our position for Keyzer to reference if we collect them
        P_SetOrigin(mobj,
            mobj.target.x + (cos(mobj.target.player.drawangle) * -36),
            mobj.target.y + (sin(mobj.target.player.drawangle) * -36),
            mobj.target.z + FRACUNIT * 40)
    else
        mobj.state = S_NULL
    end
end, MT_KEYZERFOLLOW)

-- On spawn, ensure Keyzer starts asleep.
addHook("MobjSpawn", function(mobj)
    mobj.awake = false
    mobj._tokenDeducted = false
end, MT_KEYZER)

-- When touching a special, wake up the Keyzer.
addHook("TouchSpecial", function(mobj, toucher)
    mobj.target = toucher.player.keyzerfollow or toucher
    if not mobj.awake then
        mobj.awake = true
        mobj.state = S_KEYZERAWAKE
        -- Add a token to the player and reset the token deduction flag.
        token = token + 1
        mobj._tokenDeducted = false
        S_StartSound(mobj, sfx_keyzer)
        WariYahoo(toucher)
    end
    return true
end, MT_KEYZER)