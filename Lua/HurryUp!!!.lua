-- 1 WL4 Heart == 50
local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end
SafeFreeSlot(
-- States
"S_WARSPORT","S_WARMPORT","S_WARLPORT","S_HURRYUP","S_COINLOSS",
-- Objects
"MT_WLPORTALSMALL","MT_WLPORTALMEDIUM","MT_WLPORTALLARGE","MT_KOMBIFROGSWITCH","MT_COINLOSSEFFECT","MT_FROGSWITCHANIMATOR","MT_WLPORTALSPAWNER",
-- Sprites
"SPR_WLPS","SPR_WLPM","SPR_WLPL","SPR_KOMBIFROGSWITCH","SPR_WLC2","SPR_WL4STOPWATCH",
-- Wario's Voice (Hurry Up!)
"sfx_hurry0","sfx_hurry1","sfx_hurry2","sfx_hurry3","sfx_hurry4",
-- Kero SFX
"sfx_wlohno","sfx_wlclos")

local keroclockrotation = 0
 
kombi.hurryup = false
kombi.mapclock = 180*TICRATE
kombi.hittime = 0
kombi.outtatimegong = false
kombi.disptime = 0
kombi.timeleft = 0
kombi.frogswitch = 0
kombi.candosa1credits = false
kombi.animationClock = 0

sfxinfo[sfx_hurry0].caption = '"Hurry up!"'
sfxinfo[sfx_hurry1].caption = '"Hurry up!"'
sfxinfo[sfx_hurry2].caption = '"Hurry up!"'
sfxinfo[sfx_hurry3].caption = '"H-H-H-HURRY UP!"'
sfxinfo[sfx_hurry4].caption = '"No, no, no! Grrr... Hurry up!"'
sfxinfo[sfx_wlohno].caption = '/'
sfxinfo[sfx_wlclos].caption = '/'
sfxinfo[sfx_wlohno].singular = true
sfxinfo[sfx_wlclos].singular = true

local inescapable = {
	["hell coaster zone 1"] = true,
	["festung oder so"] = true,
	["spiral hill pizza"] = true,
	["tutorial zone"] = true,
	["pipe towers zone"] = true,
}

kombi.maptimers = { -- Escape Sequence timers
	["greenflower zone 1"] = {time = 110}, -- def == 110
	["greenflower zone 2"] = {time = 110},
	["techno hill zone 1"] = {time = 155},
	["techno hill zone 2"] = {time = 130},
	["deep sea zone 1"] = {time = 180},
	["deep sea zone 2"] = {time = 240},
	["castle eggman zone 1"] = {time = 280},
	["castle eggman zone 2"] = {time = 340},
	["arid canyon zone 1"] = {time = 125},
	["arid canyon zone 2"] = {time = 155},
	["red volcano zone 1"] = {time = 265},
	["egg rock zone 1"] = {time = 180},
	["egg rock zone 2"] = {time = 135},
	["black core zone 1"] = {time = 160},
	["aerial garden zone"] = {time = 240},
	["frozen hillside zone"] = {time = 50},
	["haunted heights zone"] = {time = 120},
	["neo palmtree zone"] = {time = 180},
	["pipe towers zone"] = {time = 240},
	["641 crumbling collab zone"] = {time = 195},
	["alcudia port"] = {time = 140},
	["uptown"] = {time = 165},
	["final demo zone"] = {time = 1820/2, iswar = true},
}

kombi.metalRaceTimers = {
	[25] = {
		["black core zone"] = { time = 3340, preptime = 3*TICRATE },
	},
	[604] = {
		["halloween tech 2"] = { time = 2063, preptime = 3*TICRATE },
	},
	[605] = {
		["gleaming glacier"] = { time = 2501, preptime = 3*TICRATE },
	},
	[606] = {
		["emerald coast zone"] = { time = 2238, preptime = 3*TICRATE },
	},
	[607] = {
		["corrupt shrine zone"] = { time = 3358, preptime = 3*TICRATE },
	},
	[608] = {
		["castle eggman zone 2"] = { time = 3113, preptime = 3*TICRATE },
	},
	[609] = {
		["snow valley zone"] = { time = 2308, preptime = 3*TICRATE },
	},
	[610] = {
		["techno hill zone 1"] = { time = 3218, preptime = 3*TICRATE },
	},
	[611] = {
		["greenflower zone 2"] = { time = 2553, preptime = 3*TICRATE },
	},
	[612] = {
		["techno hill zone 2"] = { time = 3886, preptime = 3*TICRATE },
	},
	[613] = {
		["tainted gorge zone"] = { time = 3533, preptime = 3*TICRATE },
	},
	[614] = {
		["deep sea zone 2"] = { time = 5948, preptime = 3*TICRATE },
	},
	[615] = {
		["techno hill zone 2"] = { time = 2238, preptime = 3*TICRATE },
	},
	[616] = {
		["castle eggman zone 2"] = { time = 7313, preptime = 3*TICRATE },
	},
	[617] = {
		["red volcano zone 1"] = { time = 3813, preptime = 3*TICRATE },
	},
	[618] = {
		["quicksand ruins zone"] = { time = 2817, preptime = 3*TICRATE },
	},
	[619] = {
		["mine maze zone 1"] = { time = 2413, preptime = 3*TICRATE },
	},
	[620] = {
		["arid canyon zone 1"] = { time = 5366, preptime = 3*TICRATE },
	},
	[621] = {
		["aerial garden zone"] = { time = 10554, preptime = 3*TICRATE },
	},
	[622] = {
		["castle eggman zone 2"] = { time = 3812, preptime = 3*TICRATE },
	},
	[623] = {
		["warped woods zone"] = { time = 4977, preptime = 3*TICRATE },
	},
	[624] = {
		["egg rock zone 2"] = { time = 18581, preptime = 3*TICRATE },
	},
}

kombi.noKeyzerMaps = {
	["770 radiant reverie"] = true
}

local function K_MaybeGetHardcodedTimer(gamemap)
	return kombi.metalRaceTimers and kombi.metalRaceTimers[gamemap] and kombi.metalRaceTimers[gamemap][tostring(G_BuildMapTitle(gamemap)):lower()]
end

rawset(_G, "cv_kombimaptitle", CV_RegisterVar({
	name = "k_devmode",
	defaultvalue = "Off",
	flags = CV_SAVE|CV_SHOWMODIF|CV_NETVAR,
	PossibleValue = {On = 1, Off = 0, FrogSwitch = 2},
}))

COM_AddCommand("k_exitlevel", function(player) -- the "I'm not escape sequencing this" command
	if gamestate ~= GS_LEVEL then
		CONS_Printf(player,"You need a level to exit.")
		return
	end
	if kombi.hurryup == false then
		CONS_Printf(player,"Can't do this right now.")
		return
	end
	if multiplayer then
		CONS_Printf(player,"Do not.")
		return
	end
	P_DoPlayerFinish(player)
end)

kombi.currentlyplaying = "none"

kombi.customTrackChars = { -- Characters who get to utilize custom tracks
	["kombi"] = "SA1",
	["avaryce"] = "SA1",
	["shayde"] = "SA2", -- Always prefer SA2 for this character.
}

/*
Casinopolis Tracks:
CO1 = The Dreamy Stage
CO2 = Dilapidated Way
CO3 = Blue Star
CO4 = Message from Nightopia (NiGHTS Pinball)
*/

-- SA1-based Track overrides
kombi.musicReplacements = {
	-- Global track replacements
	["track gfz1"] = "SA1EC1",
	["track gfz2"] = "SA1EC2",
	["track vsboss"] = "SA1VEM",
	["track vsalt"] = "SA1VEM",
	["track thz1"] = "SA1TP1",
	["track thz2"] = "SA1CO2",
	["track dsz1"] = "SA1LW1",
	["track dsz2"] = "SA1LW2",
	["track cez1"] = "SA1CO3",
	["track cez2"] = "SA1CO2",
	["track acz1"] = "SA1HS1",
	["track acz2"] = "SA1HS2",
	["track vsfang"] = "SA1VCH",
	["track rvz1"] = "SA1RM1",
	["track rvz2"] = "SA1RM2",
	["track rvzalt"] = "SA1RM2",
	["track erz1"] = "SA1FE1",
	["track erz2"] = "SA1FE2",
	["track bcz1"] = "SA1SD1",
	["track vsmetl"] = "SA1SD2",
	["track vsbrak"] = "SA1VEV",
	["track disco"] = "SA1TOE",
	["track atz"] = "SA1IC2",
	["track ccz"] = "SA1SH3",
	["track dhz"] = "SA1WV1",
	["track _conti"] = "SA1WYC",

	-- Global mapname replacements
	["level thorndyke mansion"] = "SA1SS0",
	["level infernal cavern zone"] = "SA1RM2",
	["level 940 station x"] = "SA1SS0",
	["level 161 beach coast"] = "SA1EC2",
	["level greenflower city"] = "SA1SS0",
	["level mystic ruins"] = "SA1MR0",
	["level station square"] = "SA1SS0",
	["level timeless village"] = "SA1MR0",

	-- Per-mapnum replacements (in-level override support)
	["station square"] = {
		mapnum = 3,
		ss97 = "SA1SS0",
		mrun = "SA1MR0",
		sqz1 = "SA1SS0",
		sqz2 = "SA1SS0",
		
	},

	["windy valley zone"] = {
		mapnum = 4,
		wind = "SA1WV1",
		toda = "SA1WV2",
		tair = "SA1WV3",
	},

	-- You could extend with other special maps:
	["final demo zone"] = {
		fdemo1 = "SA1EC1",
		fdemo2 = "SA1EC2",
		fdemo3 = "SA1TP1",
		thzalt = "SA1CO2",
		fdemo5 = "SA1CO3",
		fdemo6 = "SA1CO2",
		fdemo7 = "SA1RM2",
		fdemob = "SA1VEM",
	},
}

local function KombiTeleport(player)
	if player and player.mo and player.mo.valid then
		player.powers[pw_carry] = 0
		local floorz = P_FloorzAtPos(kombi.frogswitch.x, kombi.frogswitch.y, kombi.frogswitch.z, player.mo.height)
		P_SetOrigin(player.mo, kombi.frogswitch.x,kombi.frogswitch.y, floorz)
		player.mo.angle = kombi.frogswitch.angle - ANGLE_90
	end
end

addHook("MapLoad", function(mapid)
	kombi.hittime = 0
	kombi.hurryup = false
	kombi.mapclock = kombi.RunHook("KeroTimeLimit", gamemap)
	kombi.animationClock = 0
	kombi.warlogic = false
	kombi.metalTimer = false
	kombi.timeleft = (99*60*TICRATE)+59*TICRATE
	kombi.metalPreTime = 0
	if kombi.mapclock == nil then
		local metalTimer = K_MaybeGetHardcodedTimer(gamemap)
		if metalTimer then
			kombi.metalTimer = true
			kombi.timeleft = metalTimer.time
			kombi.metalPreTime = metalTimer.preptime
			kombi.animationClock = 125 - metalTimer.preptime
		elseif G_BuildMapTitle(gamemap) then
			local lowerTitle = string.lower(G_BuildMapTitle(gamemap))
			local lowerKey = string.lower(gamemap .. " " .. G_BuildMapTitle(gamemap))
			local mapTimeData = kombi.maptimers[lowerKey] or kombi.maptimers[lowerTitle]
			kombi.mapclock = ((type(mapTimeData) == "table" and mapTimeData.time) or
							  (type(mapTimeData) == "number" and mapTimeData) or
							  mapheaderinfo[gamemap].kombikerotimelimit or 90)*TICRATE
			kombi.warlevel = (type(mapTimeData) == "table" and mapTimeData.iswar) or
							 mapheaderinfo[gamemap].kombiwar or false
			kombi.noportal = (type(mapTimeData) == "table" and mapTimeData.noportal) or
							 mapheaderinfo[gamemap].kombiwar
		else
			kombi.mapclock = 90*TICRATE
			kombi.warlevel = false
			kombi.noportal = false
		end
	end
	if cv_kombimaptitle.value then
		local title = G_BuildMapTitle(gamemap)
		if title then
			print("Map is now " + gamemap + " " + string.lower(title) + ".")
		else
			print("Map doesn't seem to have a map title... Maybe verify if you set a level header for " + mapid + "?")
		end

		print("Map escape timer set to " + kombi.mapclock + " tics...")

		local key1 = title and string.lower(gamemap .. " " .. title)
		local key2 = title and string.lower(title)
local hasTimer = (key1 and kombi.maptimers[key1] and kombi.maptimers[key1].time) or
					 (key2 and kombi.maptimers[key2] and kombi.maptimers[key2].time) or
						 (mapheaderinfo[gamemap] and mapheaderinfo[gamemap].kombikerotimelimit)

		if not hasTimer then
			print("...Because there's no global escape timer for this map.")
		end

		print("WAR Status for this level is " + tostring(kombi.warlevel) + ".")
	end
	kombi.outtatimegong = false
	local canfrog = true
	local cankeyzer = true
	for player in players.iterate do
		player.wl4score = 0
		player.wl4kombitime = 0
		if kombi.disptime then -- we probably have the escape sequence track playing if this is active, make sure to: not.
			COM_BufInsertText(player, "tunes -default")
			kombi.disptime = 0
		end
		player.kombitime = 0
		player.kombilaps = 1
		player.wl4exitcutscene = nil
		player.wldestlevel = nil
		player.kombi.enemysc = 0
	end
	if K_GetSetting(nil, "enableFrogSwitch") == 0 then canfrog = false end
	if not (canfrog
	or cankeyzer
	and K_GetSetting(nil, "enableFrogSwitch") == 0) then canfrog = false end
	if not G_BuildMapTitle(gamemap) or (inescapable[string.lower(G_BuildMapTitle(gamemap))]) then canfrog = false end
	if (G_IsSpecialStage(gamemap))
	or (maptol & TOL_NIGHTS)
	or (mapheaderinfo[gamemap].bonustype == 1)
	or (gamemap == titlemap)
	or G_BuildMapTitle(gamemap) == nil then canfrog = false end
	if K_GetSetting(nil, "enableFrogSwitch") == 2 then canfrog = true end
	if kombi.warlevel then canfrog = false end -- override all other statements.
	if kombi.RunHook("SpawnKero", gamemap) then canfrog = false end
	local title = G_BuildMapTitle(gamemap)
	local key1 = title and string.lower(gamemap .. " " .. title)
	local key2 = title and string.lower(title)
	if kombi.noKeyzerMaps[key1] or kombi.noKeyzerMaps[key2] then cankeyzer = false end
	if kombi.RunHook("SpawnKeyzer", gamemap) then cankeyzer = false end

	local hassign = false
	local hasportal = false

	for mthing in mapthings.iterate do
		if canfrog then
			if mthing.type == 1 then
				if not hasportal and not kombi.noportal then
					local smallportal = P_SpawnMobj(mthing.x*FRACUNIT,mthing.y*FRACUNIT,mthing.z*FRACUNIT,MT_WLPORTALSMALL)
					local mediumportal = P_SpawnMobj(mthing.x*FRACUNIT,mthing.y*FRACUNIT,mthing.z*FRACUNIT,MT_WLPORTALMEDIUM)
					local largeportal = P_SpawnMobj(mthing.x*FRACUNIT,mthing.y*FRACUNIT,mthing.z*FRACUNIT,MT_WLPORTALLARGE)
					smallportal.z = smallportal.subsector.sector.floorheight+(128*FRACUNIT)
					mediumportal.z = mediumportal.subsector.sector.floorheight+(128*FRACUNIT)
					largeportal.z = largeportal.subsector.sector.floorheight+(128*FRACUNIT)
					hasportal = true
				end
			end
			if mthing.type == 501 then
				local trig = P_SpawnMobjFromMobj(mthing.mobj,0,0,0,MT_KOMBIFROGSWITCH)
				kombi.frogswitch = trig
				if (mthing.mobj and mthing.mobj.valid) then P_RemoveMobj(mthing.mobj) end
				hassign = true
			end
			if rawget(_G, "MT_OLDSIGN") and mthing.type == 542 then
				local trig = P_SpawnMobjFromMobj(mthing.mobj,0,0,0,MT_KOMBIFROGSWITCH)
				kombi.frogswitch = trig
				if (mthing.mobj and mthing.mobj.valid) then P_RemoveMobj(mthing.mobj) end
				hassign = true
			end
		end
		if cankeyzer then
			if mthing.type == 312 then
				local keyzer = P_SpawnMobjFromMobj(mthing.mobj,0,0,0,MT_KEYZER)
				if (mthing.mobj and mthing.mobj.valid) then P_RemoveMobj(mthing.mobj) end
			end
		end
		if mthing.type == 207 then
			kombi.metalsonic = mthing
			if (mthing.mobj and mthing.mobj.valid) and kombi.recordDemo then P_RemoveMobj(mthing.mobj) end
		end
	end

	local SSF_REALEXIT = 1<<7
	if hassign and canfrog then
		for sec in sectors.iterate do
			if (sec.specialflags & SSF_REALEXIT)
			or (GetSecSpecial(sec.special, 4) == 2) then
				sec.specialflags = $ &~SSF_REALEXIT
			end
		end
	end
end)

addHook("MobjThinker", function(mobj)
	if kombi.hurryup then
		P_RemoveMobj(mobj) -- There is no such thing as a Metal Sonic.
	end
end, MT_METALSONIC_RACE)

mobjinfo[MT_WLPORTALSMALL] = {
spawnstate = S_WARSPORT,
spawnhealth = 1000,
deathstate = S_WARSPORT,
radius = 24*FRACUNIT,
height = 48*FRACUNIT,
dispoffset = 5,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIPHEIGHT,
}

mobjinfo[MT_WLPORTALMEDIUM] = {
spawnstate = S_WARMPORT,
spawnhealth = 1000,
deathstate = S_WARMPORT,
radius = 24*FRACUNIT,
height = 48*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIPHEIGHT,
}

mobjinfo[MT_WLPORTALLARGE] = {
spawnstate = S_WARLPORT,
spawnhealth = 1000,
deathstate = S_WARLPORT,
radius = 24*FRACUNIT,
height = 48*FRACUNIT,
dispoffset = 3,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIPHEIGHT|MF_SPECIAL,
}

mobjinfo[MT_WLPORTALSPAWNER] = {
--$Title Frog Switch Portal
--$Sprite WLPLA0
--$Category Wario Land 4 Objects
--$ParameterText Custom Level ID
--$Arg0 "Custom Level ID"
--$Arg0Type 0
--$Arg0Default 0
--$Arg0ToolTip "If greater than 0, this value overrides the map header's destination level and binary's Parameter field.\nThis automatically skips the results screen."
--$NotAngled
doomednum = 2049,
spawnstate = S_WARLPORT,
spawnhealth = 1000,
deathstate = S_WARLPORT,
radius = 24*FRACUNIT,
height = 48*FRACUNIT,
dispoffset = 3,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIPHEIGHT|MF_SPECIAL,
}

mobjinfo[MT_KOMBIFROGSWITCH] = {
--$Title Frog Switch
--$Sprite KEROA0
--$Category Wario Land 4 Objects
--$Flags1Text "No Escape Sequence"
--$Flags4Text "Use WAR mode"
--$Arg0 "Escape Mode"
--$Arg0Type 11
--$Arg0Enum { 0="Normal"; 1="WAR"; 2="None"; }
--$Arg0Default 0
--$Arg0ToolTip "Select escape mode: Normal uses header/default timer. WAR carries timer between checkpoints, None disables escape.\nThis overrides binary's Parameter field."
--$Arg1 "Custom Timer (sec)"
--$Arg1Type 0
--$Arg1Default 0
--$Arg1ToolTip "Enter a custom timer value in seconds (non-zero overrides header/default).\nThis overrides binary's Parameter field, if you've managed to set that."
--$Angled
doomednum = 2048,
spawnstate = S_HURRYUP,
spawnhealth = 1000,
deathstate = S_HURRYUP,
radius = 12*FRACUNIT,
height = 36*FRACUNIT,
dispoffset = 3,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIPHEIGHT|MF_SOLID,
}
--$GZDB_SKIP
mobjinfo[MT_FROGSWITCHANIMATOR] = {
spawnstate = S_HURRYUP,
spawnhealth = 1000,
deathstate = S_HURRYUP,
radius = 12*FRACUNIT,
height = 36*FRACUNIT,
dispoffset = 3,
flags = MF_SCENERY|MF_NOGRAVITY|MF_NOCLIPHEIGHT,
}

mobjinfo[MT_COINLOSSEFFECT] = {
spawnstate = S_COINLOSS,
spawnhealth = 1000,
deathstate = S_COINLOSS,
radius = 16*FRACUNIT,
height = 48*FRACUNIT,
dispoffset = 4,
flags = MF_SCENERY|MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING, -- i actually don't know if we need NOCLIPTHING
}

states[S_WARSPORT] = {
	sprite = SPR_WLPS,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 32,
	var2 = 10,
	nextstate = S_WARSPORT,
}

states[S_WARMPORT] = {
	sprite = SPR_WLPM,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 32,
	var2 = 10,
	nextstate = S_WARMPORT,
}

states[S_COINLOSS] = {
	sprite = SPR_WLC2,
	frame = FF_ANIMATE|A,
	tics = 36,
	var1 = 5,
	var2 = 2,
	nextstate = S_NULL,
}

states[S_WARLPORT] = {
	sprite = SPR_WLPL,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 32,
	var2 = 10,
	nextstate = S_WARLPORT,
}

states[S_HURRYUP] = {
	sprite = SPR_KOMBIFROGSWITCH,
	frame = A,
	tics = -1,
	var1 = 0,
	var2 = 0,
	nextstate = S_HURRYUP,
}

---@param player player_t
addHook("PlayerSpawn", function(player)
	kombi.timeleft = 20965
	if player.wl4kombitime and player.wl4kombitime >= 3*TICRATE then
		kombi.disptime = (kombi.timeleft-(player.wl4kombitime-3*TICRATE))
	else
		kombi.disptime = kombi.timeleft
	end
	kombi.timeleftmins = kombi.disptime/(TICRATE*60)
	kombi.timeleftsecs =  (kombi.disptime/TICRATE)%60
	kombi.timeleftcents = (((kombi.disptime*100)%3500)/35)
	kombi.outtatimegong = false
	player.wl4kombitime = 0
end)

local function K_PunchFrogSwitch(prepassedtime, escapetype, activeportal)
	if kombi.hurryup then return end -- no point in trying to hurry faster.
	kombi.warlogic = escapetype == 1
	local falsealarm = escapetype == 2
	kombi.falsealarm = falsealarm
	if not falsealarm then
		S_ChangeMusic("hurryu", true)
		for player in players.iterate do
			local sound = kombi.RunHook("PreKeroHit", player, escapetype) or P_RandomRange(sfx_hurry0,sfx_hurry4)
			S_StartSound(nil, sound, player)
		end
	end
	if prepassedtime then
		player.wl4kombitime = prepassedtime
	end
	kombi.hurryup = true
	if kombi.warlogic then
		kombi.hittime = 0
	else
		kombi.hittime = leveltime
	end
	kombi.activeportal = activeportal or 0
	K_SwapKeroBlocks()
	if multiplayer then
		for player in players.iterate do
			KombiTeleport(player)
		end
	end
end

---@param player player_t
addHook("PlayerThink", function(player)
	if not player.kombi.didVoice and (wartimer and wartimer.isused and not wartimer.justloaded) then
		print(wartimer.isused)
		local sound = P_RandomRange(sfx_hurry0,sfx_hurry4)
		S_StartSound(nil, sound, player)
		player.kombi.didVoice = true
	end


    -- Ensure valid player object
    if not player.mo then return end

    -- Initialize core variables with defaults
    kombi.timeleft       = $ or 0
    kombi.hittime        = $ or 0
    kombi.wl4kombitime   = $ or 0

    -- Determine base time left
    local timeleft = kombi.timeleft
    if kombi.hurryup and kombi.mapclock then
        timeleft = kombi.mapclock - kombi.wl4kombitime
    end

    -- Calculate display time: subtract player-specific offset
    local offset = player.wl4kombitime or 0
    local disptime = (timeleft - offset)

    -- If before metal "countdown" or negative, clamp to timeleft or zero
	if kombi.metalPreTime then
		if offset < kombi.metalPreTime then
			disptime = timeleft
		else
			disptime = $ + kombi.metalPreTime
		end
	end
    disptime = max(disptime, 0)
    kombi.disptime = disptime

    -- Play "almost out" sound at 11 seconds
    if disptime == 11 * TICRATE and (kombi.hurryup or kombi.metalTimer) then
        S_StartSound(nil, sfx_wlohno)
    end

    -- Update real-time field for replay or warlevel logic
    if kombi.warlevel and not kombi.warlogic then
        player.realtime = 0
    elseif kombi.hurryup and gametype == 0 and not kombi.warlogic then
        player.realtime = kombi.hittime
    end

    -- Handle hurry-up state and out-of-time behaviors
    if kombi.hurryup and disptime == 0 then
        -- Trigger first-time out-of-time hooks and sounds
        if not kombi.outtatimegong then
            kombi.RunHook("KeroTimeUp")
            S_ChangeMusic("wlclos", true)
            S_StartSound(nil, sfx_wlclos)
            kombi.outtatimegong = true
        end

        -- Spawn coin-loss effect every 6 tics
        if (player.wl4kombitime - kombi.hittime) % 6 == 0 then
            local coin = P_SpawnMobjFromMobj(player.realmo, 0, 0, mobjinfo[MT_PLAYER].height, MT_COINLOSSEFFECT)
            coin.angle = player.drawangle
            P_InstaThrust(coin, coin.angle, -4 * FRACUNIT)
            P_SetObjectMomZ(coin, 10 * FRACUNIT, false)
        end

        -- Deduct score every 4 tics if still alive and playing
        if disptime % 4 == 0 and player.wl4score > 0 and not (player.pflags & PF_FINISHED) then
            local loss = kombi.RunHook("KeroCoinLossTick", player) or 10
            player.wl4score = player.wl4score - loss
        end

        -- Kill player if out of coins
        if player.wl4score <= 0 and player.realmo.health > 0 then
            P_KillMobj(player.realmo, nil, nil, DMG_SPACEDROWN)
        end
    end

    -- Increment player timer counter if active
    if not player.exiting and (kombi.hurryup or kombi.metalTimer) and not kombi.falsealarm then
        player.wl4kombitime = player.wl4kombitime + 1
    end

    -- Update displayed minute/second/centisecond values
    kombi.timeleftmins  = G_TicsToMinutes(disptime, true)
    kombi.timeleftsecs  = G_TicsToSeconds(disptime)
    kombi.timeleftcents = G_TicsToCentiseconds(disptime)
end)

addHook("IntermissionThinker", function(failed)
	kombi.hurryup = false
end)

local function clamp(n, low, high)
  return min(max(n, low), high)
end

local pressanimframes = TICRATE/3
local pause = TICRATE
local unpressanimframes = TICRATE
local pauseby = 8 -- real game pauses after 14@60FPS.
local letgoby = 125 -- TODO: What kinda fraction am i expected to just. GUESS to make 125.41666666667 with TICRATE = 35?? Use the raw form for now (which WILL break if someone raises TICRATE for whatever reason)
local presstotalmovement = FRACUNIT*12
local unpresstotalmovement = FRACUNIT*16
local clockspin = FixedAngle(L_DecimalFixed("13.125"))
local hurryuptimermoveoffset = 24

-- takes 6@60FPS for the timer to move up and out of the way
-- Clock moves up at 4px/f
-- takes 14@60FPS for the coin counter to move in
-- Treasure moves left at 4px/f
-- Clock takes 12@60FPS to get up to its "proper" position

local coinLossTreasureWaitTics = 5

if not srb2p then
	local clocktype = CV_FindVar("timerres") -- Get the ConVar
	local offset = 8
	local center = 160 - offset
	local wltimeclr = SKINCOLOR_WHITE

	-- Function to determine timer color
	local function getTimeColor(ourtime)
		if ourtime <= 11 * TICRATE then
			return SKINCOLOR_RED
		elseif ourtime <= 31 * TICRATE then
			return SKINCOLOR_YELLOW
		else
			return SKINCOLOR_WHITE
		end
	end

	local function getClockSize(time)
		local internalScale
		if time < letgoby - hurryuptimermoveoffset then
			local freq = 10 * FRACUNIT
			local angle = FixedAngle(time * freq)
			local scaleOsc = abs(FixedMul(sin(angle), FRACUNIT/2))
			internalScale = FRACUNIT/2 + scaleOsc
			internalScale = min(internalScale, FRACUNIT)
		else
			internalScale = FRACUNIT
		end
		return internalScale
	end

	-- Draw Treasure Digit
	local function drawCoinDigit(v, xpos, ypos, scale, digit, flags, color)
		local patch = v.cachePatch("WLCOIN" .. digit)
		if patch then
			v.drawScaled(xpos, ypos, scale, patch, flags | V_SNAPTOTOP | V_PERPLAYER, v.getColormap(nil, color))
		end
	end

	-- Function to draw a digit at a given position
	-- Preferably, you SHOULDN'T use this! Use drawTimerDigits instead.
	local function drawDigit(v, xpos, ypos, scale, digit, color, flags, translation, forcescale)
		local patch = v.cachePatch("WLTIME" .. digit)
		if not patch then return 0 end

		local internalScale = forcescale or getClockSize(kombi.animationClock)

		local trueScale = FixedMul(scale * FRACUNIT, internalScale)

		v.drawScaled(xpos, ypos, trueScale, patch, flags, v.getColormap(nil, color, translation))

		local patchWidth = patch.width or 8 -- fallback if width isn't defined
		local offset = FixedMul(patchWidth*FRACUNIT, trueScale)
		return offset, internalScale
	end

	-- Function to draw the escape clock digits
	local function drawTimerDigits(v, xpos, ypos, timeValue, color, size, flags, translation, forcescale)
		local xpos = xpos < FRACUNIT and xpos * FRACUNIT or xpos
		local ypos = ypos < FRACUNIT and ypos * FRACUNIT or ypos
		local timeStr = tostring(timeValue)
		local curFlags = flags or (V_SNAPTOTOP|V_PERPLAYER)
		local offset
		local finalSize
		for i = 1, #timeStr do
			local char = timeStr:sub(i, i)
			offset, finalSize = drawDigit(v, xpos, ypos, size, char, color, curFlags, translation, forcescale)
			xpos = $ + offset
		end
		return xpos, finalSize
	end

	-- Function to draw the clock animation
	local function drawClockAnimation(v, xpos, ypos, frame)
		local patch = v.getSpritePatch(SPR_WL4STOPWATCH, frame, 0, 0)
		if patch then
			v.draw(xpos, ypos, patch, V_SNAPTOTOP | V_PERPLAYER)
		end
	end

	-- Function to handle different timer display modes
	local function WL4HUD_KeroClock(v, player)
		if not player.mo then return end
		local mapOK = kombi.hurryup or kombi.metalTimer
		if not mapOK then return end

		local centerX, baseY = center - 8, hudinfo[HUD_SCORE].y * FRACUNIT
		local coinTics = kombi.coinlossticks or 0
		-- If coin-loss animation active, just draw the stopwatch:
		if coinTics > coinLossTreasureWaitTics - 1 then
			drawClockAnimation(v, centerX - 8, (baseY / FRACUNIT) + 8, ((player.wl4kombitime) / 3) % 6 or 0)
			return
		end

		local clockScale = getClockSize(kombi.animationClock)

		local yoffset = 0
		if kombi.outtatimegong then
			yoffset = coinTics * -7 * FRACUNIT
		elseif kombi.animationClock >= letgoby - hurryuptimermoveoffset then
			yoffset = ease.linear(min(FixedDiv(kombi.animationClock - (letgoby - hurryuptimermoveoffset), hurryuptimermoveoffset), FRACUNIT), ((100 - 8) * FRACUNIT) - baseY, 0)
		else
			yoffset = ((100 * FRACUNIT) - baseY) + (-8 * clockScale)
		end
		local frame   = ((player.wl4kombitime) / 3) % 6 or 0
		local mode    = clocktype.value
		local clr     = getTimeColor(kombi.disptime)

		-- build the two strings to draw:
		local bigDigits, smallDigits = "", ""
		if mode == 3 then
			-- Tics mode: just render the precomputed display time
			bigDigits = tostring(kombi.disptime)
		else
			-- Mania/CD or Classic mode
			local mins = kombi.timeleftmins
			local secs = kombi.timeleftsecs
			local cents = kombi.timeleftcents
			local overflow = mins > 9
			local drawDots = kombi.disptime % 35 < 18

			-- big part: MM:SS (or M:SS if no overflow)
			if overflow then
				bigDigits = string.format("%02d", mins)
			else
				bigDigits = string.format("%1d", mins % 10)
			end

			if not overflow then
				if drawDots then
					bigDigits = $ .. "C"
				else
					bigDigits = $ .. " "
				end
			end

			bigDigits = $ .. string.format("%02d", secs)

			-- the small centiseconds only in mania/CD modes:
			if mode == 1 or mode == 2 then
				if drawDots then
					smallDigits = "D"
				else
					smallDigits = " "
				end
				smallDigits = $ .. string.format("%02d", cents)
			end
		end

		-- now draw everything in one go:
		-- big digits at scale 2
		local xPos = ((centerX + (#bigDigits * 8)) * FRACUNIT) - #bigDigits * 8 * clockScale
		local xadd = drawTimerDigits(v, xPos, baseY + yoffset, bigDigits, clr, 2)

		-- small digits at scale 1, offset under the big ones
		if #smallDigits > 0 then
			-- push them right so they line up under the seconds
			local smallX = xadd -- centerX + (#bigDigits) * offset
			local smallY = baseY + (15 * clockScale) + yoffset
			drawTimerDigits(v, smallX, smallY, smallDigits, clr, 1)
		end

		-- finally, draw the clock animation
		drawClockAnimation(v, centerX - 8, (baseY / FRACUNIT) + 8, frame)
	end

	-- Function to handle treasure display
	local function WL4HUD_Treasure(v, player)
		local mapinfo = mapheaderinfo[gamemap]
		if not mapinfo then return end

		if modeattacking then return end -- We're looking for *time*, not how much we can steal outta badniks.

		-- Uppercase titles for string comparisons
		local TITLE = string.upper(mapinfo.lvlttl or "")
		local SUB   = string.upper(mapinfo.subttl or "")

		if K_IsSpecialStage(player) then
			return
		end

		if K_IsHub() then
			local maxDigits = 7
			local xPreOffset = maxDigits * 8
			local whatToDraw = string.format("%0"..maxDigits.."d", (player.totalTreasure or 0))
			local padding = 8
			local bagPatch = v.cachePatch("WL4TREASUREBAG")
			v.draw(320 - xPreOffset - padding - bagPatch.width, padding, bagPatch, V_SNAPTOTOP|V_SNAPTORIGHT|V_HUDTRANS)
			drawTimerDigits(v, 320 - xPreOffset - padding, padding, whatToDraw, SKINCOLOR_WHITE, 1, V_SNAPTOTOP|V_SNAPTORIGHT|V_HUDTRANS, "WL4Treasure", FRACUNIT)
			return
		end

		local alpha = 0
		if not K_GetSetting(player, "treasureOn") then
			if kombi.outtatimegong then
				alpha = clamp(10 - abs(kombi.coinlossticks), 0, 10)
				if alpha == 10 then
					return
				end
				alpha = $ << V_ALPHASHIFT
			elseif player.exiting < 1 then
				return
			elseif player.exiting then
				alpha = clamp(10 - abs(player.kombi.recordedExiting - player.exiting)/2, 0, 10)
				if alpha == 10 then
					return
				end
				alpha = $ << V_ALPHASHIFT
			end
		end

		local coinlossticks = max((kombi.coinlossticks or 0) - coinLossTreasureWaitTics, 0)
		local flags = coinlossticks < 1 and V_SNAPTORIGHT or 0
		local xoffset = coinlossticks > 7 and -46*FRACUNIT or coinlossticks * -7*FRACUNIT
		local size = coinlossticks > 7 and FRACUNIT*2 or FRACUNIT

		local xpos = (320 * FRACUNIT) + xoffset - ((offset * size) * 8) - size
		local ypos = (hudinfo[HUD_SCORE].y + 2) * FRACUNIT

		v.drawScaled(xpos, ypos, size, v.cachePatch("WLCOIN$"), alpha | V_SNAPTOTOP | V_PERPLAYER | flags)

		for i = 0, 5 do
			local frame = (player.wl4score or 0) / (10 ^ i) % 10
			drawCoinDigit(v, (320 * FRACUNIT) + xoffset - ((offset * size) * (2 + i)), ypos, size, frame, alpha | flags, SKINCOLOR_WHITE)
		end
	end

	customhud.SetupItem("kerotime", "KombiWL4", WL4HUD_KeroClock)
	customhud.SetupItem("treasure", "KombiWL4", WL4HUD_Treasure)
end

local function K_CheckTag(mobj)
	if not mobj.spawnpoint then return end
	return mobj.spawnpoint.tag
end

addHook("MobjThinker", function(mobj)
	if mobj.alpha < 1 then return end
	if not mobj.spawnpoint then return end
	local s = P_SpawnMobj(mobj.x,mobj.y,mobj.z,MT_WLPORTALSMALL)
	local m = P_SpawnMobj(mobj.x,mobj.y,mobj.z,MT_WLPORTALMEDIUM)
	local l = P_SpawnMobj(mobj.x,mobj.y,mobj.z,MT_WLPORTALLARGE)
	s.destlevel = mobj.spawnpoint.args[0]
	m.destlevel = mobj.spawnpoint.args[0]
	l.destlevel = mobj.spawnpoint.args[0]
	s.switch = K_CheckTag(mobj)
	m.switch = K_CheckTag(mobj)
	l.switch = K_CheckTag(mobj)
	mobj.alpha = 0
end, MT_WLPORTALSPAWNER)

local function K_RunPortalSwitchCheck(mobj, onlyswitch)
	if onlyswitch then
		return mobj.switch and kombi.activeportal == mobj.switch
	else
		return not mobj.switch or (kombi.activeportal and kombi.activeportal == mobj.switch)
	end
end

local function K_PortalThinker(mobj)
	if not mobj.switch then
		mobj.switch = K_CheckTag(mobj)
	end

	-- Store the original scale if not set
	if not mobj.kmbiogscale then
		mobj.kmbiogscale = mobj.scale
	end

	if kombi.hurryup and K_RunPortalSwitchCheck(mobj) then
		-- Grow to 2x original scale
		mobj.alpha = FRACUNIT
		mobj.destscale = 2 * mobj.kmbiogscale
		mobj.scalespeed = FixedDiv(mobj.kmbiogscale, 24*FRACUNIT)
	else
		-- Shrink to 0.25x original scale
		if mobj.destlevel then
			mobj.alpha = 0
		end
		mobj.destscale = FixedDiv(mobj.kmbiogscale, 4*FRACUNIT)
		mobj.scalespeed = FixedDiv(mobj.kmbiogscale, 24*FRACUNIT)
	end
end

addHook("MobjThinker", function(mobj)
	mobj.rollangle = $ + FixedDiv(ANGLE_45, 45*FRACUNIT)
	K_PortalThinker(mobj)
end, MT_WLPORTALSMALL)

addHook("MobjThinker", function(mobj)
	mobj.rollangle = $ + FixedDiv(ANGLE_45, 30*FRACUNIT)
	K_PortalThinker(mobj)
end, MT_WLPORTALMEDIUM)

addHook("MobjThinker", function(mobj)
	mobj.rollangle = $ + FixedDiv(ANGLE_45, 25*FRACUNIT)
	K_PortalThinker(mobj)
end, MT_WLPORTALLARGE)

addHook("TouchSpecial",function(port,mo)
	if mo.player.wl4exitcutscene or mo.player.exiting or mo.player.kombi.portalexiting then return true end
	if kombi.hurryup and K_RunPortalSwitchCheck(port) then
		mo.player.exitcutscene = 1
		--print(mo.player.wldestlevel)
		mo.player.wldestlevel = port.destlevel
		P_DoPlayerFinish(mo.player)
		mo.momx = 0
		mo.momy = 0
		--print("total time taken: \$G_TicsToMinutes(mo.player.wl4kombitime,true)\:\$G_TicsToSeconds(mo.player.wl4kombitime)\.\$G_TicsToCentiseconds(mo.player.wl4kombitime)\")
		--print("in escape time list format: \$G_TicsToSeconds(mo.player.wl4kombitime) + (G_TicsToMinutes(mo.player.wl4kombitime, true)*60)\")
		if mo.player.kombi.health then
			CONS_Printf(mo.player,"Gained " .. mo.player.kombi.health*50 .. " bonus treasure for " .. mo.player.kombi.health .. " HP.")
			mo.player.wl4score = $+mo.player.kombi.health*50
		end
		mo.player.kombi.portalexiting = true
	end
	return true
end,MT_WLPORTALLARGE)

addHook("MobjSpawn", function(switch)
	for i = 1, 3 do
		local part = P_SpawnMobjFromMobj(switch, 0, 0, 0, MT_FROGSWITCHANIMATOR)
		part.tracer = switch
		part.frame = i
		part.dispoffset = 5-i
	end
	switch.alpha = 0
end, MT_KOMBIFROGSWITCH)

local function R_WorldToScreen2(p, cam, target)
	-- local sx = cam.angle - R_PointToAngle2(p.mo.x, p.mo.y, target.x, target.y)
	local sx = cam.angle - R_PointToAngle(target.x, target.y)
	local visible = false

	-- Get the h distance from the target
	local hdist = R_PointToDist(target.x, target.y)
	-- print(AngleFixed(sx)/FU )
	if sx > ANGLE_90 or sx < ANGLE_270 then
		-- sx = 0 -- return {x=0, y=0, scale=0}
		visible = false
	else
		sx = FixedMul(160*FU, tan($1)) + 160*FU
		visible = true
	end

	local sy = 100*FU + 160 * (tan(cam.aiming) - FixedDiv(target.z-cam.z, 1 + FixedMul(hdist, cos(cam.angle - R_PointToAngle(target.x, target.y))) ))
	local ss = FixedDiv(160*FU, hdist)

	return {x=sx, y=sy, scale=ss, onscreen=visible}
end

addHook("MobjCollide", function(switch, mo)
	if kombi.hurryup then return end
	if not mo or not mo.valid then return end
	if mo.type ~= MT_PLAYER then return end
	local relzpos = mo.z - switch.z
	if relzpos == 74*FRACUNIT or relzpos == mo.height + 74*FRACUNIT then -- TODO: Make these checks better.
		if abs(mo.momz) <= 2*FRACUNIT then
			mo.player.kombi.hudstopwatchpos = R_WorldToScreen2(mo.player, camera, switch)
			K_PunchFrogSwitch(0, switch.escapetype, switch.portal) -- PASSES: (Time Defecit, Escape Type, Portals to Open)
		end
	end
end, MT_KOMBIFROGSWITCH)

addHook("ThinkFrame", function()
	if not (kombi.hurryup or kombi.metalTimer) then kombi.animationClock = 0 return end
	kombi.animationClock = $ + 1
	local clock = kombi.animationClock
	if kombi.falsealarm then return
	else
		if clock <= pauseby then
			for player in players.iterate do
				if clock == pauseby then
					K_PauseMomentum(player)
				else
					if player.wl4kombitime then player.wl4kombitime = $ - 1 end
				end
			end
		end
		if clock == letgoby and not kombi.metalTimer then
			for player in players.iterate do
				K_ResumeMomentum(player)
			end
		end
	end
end)

addHook("MobjThinker", function(mobj)
	if not mobj.corrected then
		mobj.scale = $*2
		mobj.corrected = true
	end
	if mobj.spawnpoint and not mobj.escapetype then
		mobj.escapetype = mobj.spawnpoint.args[0] or mobj.spawnpoint.extrainfo
		mobj.portal = mobj.spawnpoint.tag
	end
	local clock = kombi.animationClock
	if kombi.falsealarm then return
	elseif clock - pause == pressanimframes then
		local part = P_SpawnMobjFromMobj(mobj, 0, 0, 0, MT_FROGSWITCHANIMATOR)
		part.corrected = true
		part.tracer = mobj
		part.frame = E
		part.dispoffset = 1
	end
end, MT_KOMBIFROGSWITCH)

local frogSwitchEyeRemaps = {
	SKINCOLOR_KOMBI_FROGSWITCH,
	SKINCOLOR_KOMBI_FROGSWITCH,
	SKINCOLOR_RED,
	SKINCOLOR_YELLOW,
}

addHook("MobjThinker", function(mobj)
	if not mobj.corrected then
		mobj.scale = $*2
		mobj.corrected = true
	end
	local frame = mobj.frame
	if frame == D then return end

	local mainbody = mobj.tracer
	if not mainbody then return end

	local animClock = kombi.animationClock
	local isPressing = animClock < pressanimframes
	local isUnpressing = (animClock - pause) >= pressanimframes and (animClock - pause) <= (pressanimframes + unpressanimframes)
	local inPost = (animClock - pause) > (pressanimframes + unpressanimframes)

	if frame == B and not inPost then
		mobj.color = SKINCOLOR_KOMBI_FROGSWITCH
	end

	if isPressing then
		if frame ~= B then return end
		local t = FixedDiv(animClock, pressanimframes)
		if (mobj.eflags & MFE_VERTICALFLIP) ~= 0 then
			mobj.z = mainbody.z + ease.outback(t, 0, presstotalmovement)
		else
			mobj.z = mainbody.z - ease.outback(t, 0, presstotalmovement)
		end
	elseif isUnpressing then
		if frame > C then return end
		local t = FixedDiv(animClock - pressanimframes - pause, unpressanimframes)
		if (mobj.eflags & MFE_VERTICALFLIP) ~= 0 then
			mobj.z = mainbody.z - ease.linear(t, 0, unpresstotalmovement)
			if frame == B then
				mobj.z = mobj.z + presstotalmovement
			end
		else
			mobj.z = mainbody.z + ease.linear(t, 0, unpresstotalmovement)
			if frame == B then
				mobj.z = mobj.z - presstotalmovement
			end
		end
	elseif frame == B and inPost and not kombi.falsealarm then
		mobj.color = frogSwitchEyeRemaps[(((animClock-pause-pressanimframes-unpressanimframes) / 4) % 4) + 1]
	end
end, MT_FROGSWITCHANIMATOR)

local priority = {
	_minv = true, _inv = true, _shoes = true,
	wlclos = true, _drown = true, sacler = true,
	clear = true, wl4did = true,
}

local credit_map = {
	kombi = {default = "sa1tos", super = "opnyht"},
	sonic = {default = "sa1tos", super = "opnyht"},
	adventuresonic = {default = "sa1tos", super = "livean"},
	shayde = {default = "sa2tos", super = "livean"},
}



addHook("MusicChange", function(oldname, newname, mflags, looping, position, prefade, fadein)
	newname = newname:lower()
	kombi.currentlyplaying = newname

	if cv_kombimaptitle.value == 1 then
		print("Now playing track: " .. newname)
	end
	if not (consoleplayer and consoleplayer.valid) then return end

	local p = consoleplayer
	local skin = skins[p.skin].name
	local jing = K_GetSetting(p, "jingleStyle")
	local advTracks = K_GetSetting(p, "sonicAdventureTracks")
	local superStyle = K_GetSetting(p, "superThemeStyle")

	-- Simple replacements
	if newname == "_chsel" and K_GetSetting(p, "jingleStyle") == 0 then
		return "sa1cyb", mflags, looping, position, 0, fadein
	end
	if newname == "_creds" then return credit_map[skin].default end
	if newname == "_conti" then return true end
	if newname == "_clear" then return "sacler" end
	if newname == "_drown" then
		if oldname == "sadrwn" then
			return true
		else
			return "sadrwn", mflags, looping, position, 0, fadein
		end
	end
	if newname == "pizza" and string.lower(G_BuildMapTitle(gamemap)) == "castle cal-zone 1" then return "hurryu" end

	-- Hyper form
	if p.hyper and p.hyper.capable and p.powers[pw_super] then
		return "kdooms"
	end

	-- Escape Theme
	if kombi.hurryup and not priority[newname] and not p.exiting then
		return oldname == "hurryu" and true or "hurryu"
	end

	if p.powers[pw_super] and not priority[newname] then
		if oldname == "opnyht" or oldname == "livean" or oldname == "sheroes" then
			return true
		end
	end

    -- Adventure-specific tracks and map jingles
    local repls = kombi.musicReplacements or {}
    local title = string.lower(G_BuildMapTitle(gamemap))
    local bareKey    = title
    local fullKey    = string.format("level %s %s", gamemap, title)
    local simpleKey  = string.format("level %s", title)
    local trackKey   = "track " .. newname

    -- Alt Advenure 1 trackset
    if K_GetSetting(consoleplayer, "sonicAdventureTracks") and not priority[newname] then
        local title = string.lower(G_BuildMapTitle(gamemap))
        local trackKey = newname

        local music = K_GetIdleField(title, trackKey, gamemap, "music")
        if music ~= nil then
            return music
        end
    end

	-- Super theme
	if newname == "_super" then
		local custom = kombi.customTrackChars[skin]
		if superStyle == 0 or (superStyle == -1 and custom == "SA1") then
			return "opnyht", mflags, looping, position, 0, fadein
		elseif superStyle == 1 or (superStyle == -1 and custom == "SA2") then
			return "livean", mflags, looping, position, 0, fadein
		elseif superStyle == 2 then
			return "sheroes", mflags, looping, position, 0, fadein
		end
	end

	-- Jingles
	if jing ~= "Off" and p.valid and not p.powers[pw_super] then
		local style = jing == 1 or (jing == -1 and kombi.customTrackChars[skin] == "SA1")
		if newname == "_shoes" then
			return style and "heyyou" or "sagain", mflags, false, position, 0, fadein
		end
		if newname == "_inv" or newname == "_minv" then
			return style and "nofear" or "stilli", mflags, looping, position, 0, fadein
		end
	end
end)