-- the .lua dedicated to creating everything we'll require later
-- rawset EVERYTHING to _G because we can't just declare a function normally and expect it to work

local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end

SafeFreeSlot("sfx_mwmush","sfx_mwhurt","sfx_mwfeth","S_KOMBI_GROW","SPR2_GROW","SKINCOLOR_KOMBI_FIREFLOWER","SKINCOLOR_KOMBI_FROGSWITCH","SKINCOLOR_BIONIKCOLOR",
"sfx_sachek","sfx_saspng", "sfx_sascor",
"sfx_sgood1","sfx_sgood2","sfx_sgood3","sfx_sgood4","sfx_sgood5","sfx_sgood6",
"sfx_shurt1","sfx_shurt2","sfx_shurt3","sfx_shurt4")

sfxinfo[sfx_saspng].flags = SF_X8AWAYSOUND|SF_X4AWAYSOUND|SF_X2AWAYSOUND

skincolors[SKINCOLOR_KOMBI_FIREFLOWER] = {
	name = "Flamesman",
	ramp = {0,0,0,80,48,216,217,50,51,53,55,58,61,63,45,46},
	invcolor = SKINCOLOR_AQUAMARINE,
	invshade = 11,
	accessible = true
}

skincolors[SKINCOLOR_KOMBI_FROGSWITCH] = {
	name = "Frog Switched",
	ramp = {0,1,128,129,131,132,133,133,148,148,149,149,150,153,168,31},
	invcolor = SKINCOLOR_CRIMSON,
	invshade = 10,
	accessible = true
}

skincolors[SKINCOLOR_BIONIKCOLOR] = {
	name = "Bionikle",
	ramp = {201,203,205,205,206,206,206,207,185,186,169,159,253,253,254,254},
	invcolor = SKINCOLOR_MINT,
	invshade = 8,
	accessible = true
}

local playersize
local smallrescale = FRACUNIT*2/3
local medrescale = FRACUNIT*5/6
local powerupinterval = TICRATE / 3

local function warn(str)
	print("\131WARNING: \128"..str);
end

local function notice(str)
	print("\x83NOTICE: \x80"..str);
end

kombi.initHealthFuncs = {
	wl4 = {
		minihearts = function(player)
			if mapheaderinfo[gamemap].bonustype == 1 then
				return -32768
			end
			return 0
		end,

		maxhealth = 8,

		health = function(player)
			if ultimatemode then
				return 1
			end

			if mapheaderinfo[gamemap].bonustype == 1 then
				return player.kombi.maxhealth
			end

			return (player.kombi.maxhealth / 2) or 1
		end
	},
	wlsi = {
		health    = function(player)
			return player.kombi.maxhealth*2
		end,
		maxhealth = 6
	},
	sms  = {
		health    = 8,
		maxhealth = 8
	},
	smw  = {
		health    = 8,
		maxhealth = 8
	},
	mm   = {
		health    = 28,
		maxhealth = 28
	},
}

kombi.MS = {
	NOCAP = 1, -- Disable The Speed Cap In General
	OLDSPINPHYS = 2, -- Don't Allow Spin Steering For This Character
	CLASSICAIRDRAG = 4, -- Use Classic-Like Air Drag For This Character
	NOROLLOCK = 8, -- Disable SRB2 Roll Locking For This Character
	AIRACCEL = 16, -- Makes Air Movement Act Closer To Ground Movement
	DOSLOPELAUNCH = 32, -- Overrides SRB2's Z Momentum halving when you launch yourself off a slope
}

kombi.MSE = {
	DASHANIM = 1, -- Use SPR_DASH For This Character
	RUNONWATER = 2, -- If Player's Speed > 40 FRACUNITs And Doesn't Have Z Momentum, Then They Can Run On Water
	SA1JUMPRECOVER = 4, -- Allow The Player To Recover Via Their JUMP Key
	SASOUNDREPLACEMENTS = 8, -- Toggle SA-Sound Replacements
	PEELOUTLEGS = 16, -- Toggle Papersprite Peelout For This Character
	CDSPRINGTWIRL = 32, -- Toggle SCD-Like Spring Twirl For Spring-Like Objects
}

kombi.charDefs = {
	kombi = {
		-- Extra less-than-necessary fluff parameter.
		realName         = "Kombi",
		-- Controls Game HUD and how damage affects this character
		gameID           = "wl4",
		-- Flags affecting how this character utilizes physics
		physFlags        = kombi.MS.NOCAP | kombi.MS.CLASSICAIRDRAG | kombi.MS.NOROLLOCK | kombi.MS.AIRACCEL | kombi.MS.DOSLOPELAUNCH,
		-- Flags affecting special FX/Miscellaneous moves that don't apply to buttons
		extraFlags       = kombi.MSE.DASHANIM | kombi.MSE.PEELOUTLEGS | kombi.MSE.RUNONWATER | kombi.MSE.SA1JUMPRECOVER | kombi.MSE.SASOUNDREPLACEMENTS | kombi.MSE.CDSPRINGTWIRL,
		-- What trackset should be preferred when using this character (applies to Super Music, Speed Shoes, and Invincibility)
		customTrack      = "SA1",
		-- What this character uses in the Cresits sequence.
		creditMusic      = { default = "sa1tos", super = "opnyht" },
		-- Squashing and stretching depending on how fast you're going/how fast you were when you hit the ground
		squashAndStretch = true,
		-- WL2/WL3-like sliding down slopes ability (takes BT_)
		slideAbility     = BT_CUSTOM2,
		-- Shoulder Bashing ability (takes BT_)
		bashAbility      = BT_CUSTOM1,
		-- Sound bank for events like getting hurt or collecting keyzer
		sfxBank          = {
			pain  = { sfx_shurt1, sfx_shurt2, sfx_shurt3, sfx_shurt4 },
			cheer = { sfx_sgood1, sfx_sgood2, sfx_sgood3, sfx_sgood4, sfx_sgood5, sfx_sgood6 },
		},
		-- Full names used for the OLDC character switcher
		fullName         = "KOMBI THE RABBIT",
		-- What voice clips to play in Adventure Style's rank sequence
		rankTalks        = {
			E = { sfx_kclbad, sfx_serank },
			D = { sfx_kcgood, sfx_sdrank },
			C = { sfx_kcgood, sfx_scrank },
			B = { sfx_kcbest, sfx_sbrank },
			A = { sfx_kcbest, sfx_sarank },
		},
	},

	stryke = {
		realName         = "Stryke",
		gameID           = "wlsi",
		physFlags        = kombi.MS.NOCAP | kombi.MS.AIRACCEL | kombi.MS.DOSLOPELAUNCH,
		extraFlags       = kombi.MSE.SA1JUMPRECOVER | kombi.MSE.SASOUNDREPLACEMENTS,
		fullName         = "STRYKE THE BEAR",
		squashAndStretch = true,
		rankTalks        = {
			E = { sfx_nclbad },
			D = { sfx_ncgood },
			C = { sfx_ncgood },
			B = { sfx_ncbest },
			A = { sfx_kerank },
		},
	},

	tynker = {
		realName         = "Tynker",
		gameID           = "sms",
		squashAndStretch = true,
		physFlags        = kombi.MS.NOCAP | kombi.MS.NOROLLOCK | kombi.MS.AIRACCEL | kombi.MS.DOSLOPELAUNCH,
		extraFlags       = kombi.MSE.DASHANIM | kombi.MSE.RUNONWATER | kombi.MSE.SA1JUMPRECOVER | kombi.MSE.SASOUNDREPLACEMENTS,
	},

	avaryce = {
		realName         = "Avaryce",
		gameID           = "wl4",
		physFlags        = kombi.MS.NOCAP | kombi.MS.AIRACCEL | kombi.MS.DOSLOPELAUNCH,
		extraFlags       = kombi.MS.DASHANIM,
		customTrack      = "SA1",
		fullName         = "AVARYCE THE HEDGEHOG",
		squashAndStretch = true,
		slideAbility     = BT_CUSTOM2,
	},

	shayde = {
		realName         = "Shayde",
		gameID           = "smw",
		physFlags        = kombi.MS.NOCAP | kombi.MS.OLDSPINPHYS | kombi.MS.CLASSICAIRDRAG | kombi.MS.AIRACCEL | kombi.MS.DOSLOPELAUNCH,
		extraFlags       = kombi.MSE.RUNONWATER | kombi.MSE.DASHANIM | kombi.MSE.PEELOUTLEGS,
		customTrack      = "SA2",
		creditMusic      = { default = "sa2tos", super = "livean" },
		squashAndStretch = true,
		fullName         = "SHAYDE THE RABBIT",
		rankTalks        = {
			E = { sfx_herank },
			D = { sfx_hdrank },
			C = { sfx_hcrank },
			B = { sfx_hbrank },
			A = { sfx_harank },
		},
	},

	bionik = {
		gameID         = "mm",
		physFlags      = kombi.MS.NOCAP | kombi.MS.NOROLLOCK | kombi.MS.AIRACCEL | kombi.MS.DOSLOPELAUNCH,
		extraFlags     = kombi.MSE.RUNONWATER | kombi.MSE.SA1JUMPRECOVER,
	},
}

if not srb2p then -- non-functions

states[S_KOMBI_GROW] = {
	sprite = SPR_PLAY,
	frame = SPR2_GROW|A,
	tics = -1,
	var1 = 6,
	var2 = 2,
	nextstate = S_KOMBI_GROW,
}

local fireflowermap = {
SKINCOLOR_PLUM,
SKINCOLOR_RED,
SKINCOLOR_KOMBI_FIREFLOWER,
SKINCOLOR_GREEN,
}

rawset(_G, "TR_FIRE", 1)
rawset(_G, "TR_FLAT", 2)
rawset(_G, "TR_ZOMBIE", 3)
rawset(_G, "TR_ZOMBIEACTIVE", 4)
rawset(_G, "TR_PUFFY", 5)

if not kombiShieldToSMW then
	rawset(_G, "kombiShieldToSMW", {}) -- Shield Remappings
end

kombiShieldToSMW = {
	[SH_PITY] = "mushroom",
	[SH_PINK] = "mushroom",
	[SH_ARMAGEDDON] = "fireflower",
	[SH_WHIRLWIND] = "capefeather",
	[SH_ELEMENTAL] = "fireflower",
	[SH_ATTRACT] = "fireflower",
	[SH_FLAMEAURA] = "fireflower",
	[SH_BUBBLEWRAP] = "capefeather",
	[SH_THUNDERCOIN] = "capefeather",
	[SH_FORCE] = "mushroom",
}


function kombi.getGameID(skin)
    return kombi.charDefs and kombi.charDefs[skin] and kombi.charDefs[skin].gameID or nil
end

function kombi.getSfxBank(skin)
    return kombi.charDefs and kombi.charDefs[skin] and kombi.charDefs[skin].sfxBank or nil
end

function kombi.getSlideAbility(skin)
    return kombi.charDefs and kombi.charDefs[skin] and kombi.charDefs[skin].slideAbility or nil
end

function kombi.getBashAbility(skin)
    return kombi.charDefs and kombi.charDefs[skin] and kombi.charDefs[skin].bashAbility or nil
end

if not kombimobjtransformations then
	rawset(_G, "kombimobjtransformations", {})
end

local translist = kombimobjtransformations

translist[MT_SPINBOBERT] = TR_ZOMBIE
translist[MT_SPINBOBERT_FIRE1] = TR_ZOMBIE
translist[MT_SPINBOBERT_FIRE2] = TR_ZOMBIE
translist[MT_SMASHINGSPIKEBALL] = TR_FLAT
translist[MT_BUMBLEBORE] = TR_PUFFY

if not kombiSMWItems then
	rawset(_G, "kombiSMWItems", {}) -- SMW-Styled Items
end

local cycles = 2

kombiSMWItems["small"] = { -- state used for whenever we're small.
	reservesfx = sfx_null, -- the sfx_ constant to play when this item gets reserved. Defaults to sfx_mwresr.
	pickupsfx = sfx_mwhurt, -- the sfx_ constant to play when we pick this item up. Defaults to sfx_mwmush.
	priority = INT32_MIN, -- NEVER let small replace any of our current power-ups, unless we really want to force it (e.g. in our hit function). Defaults to 0.
	dieonhit = true, -- Die if we get hit in this power-up state. Defaults to false.
	reservable = false, -- If this power-up can be reserved. Defaults to true.
	forcespr2 = SPR2_GROW, -- the SPR2 to force the player into. Defaults to the last SPR2 the player was in.
	collectionanimatesplayer = true, -- Disables the frame part of the automatic freezing if set to true. Default is false.
	initcollectfunc = function(player, clock, oldpower) -- Called for the FIRST tic we get a power-up. Use this to do things such as setting important variables beforehand.
		player.mo.state = S_KOMBI_GROW
		player.mo.color = player.skincolor
	end,
	collectfunc = function(player, clock) -- Called when Shayde collects this item, clock being how many tics this has been running for. Return true in this function to release control back to the player!
		local progress = clock%(powerupinterval/cycles)
		local phase = (clock-1)/powerupinterval
		if clock < powerupinterval then
			if progress >= powerupinterval / (cycles*2) then
				player.mo.frame = B
			else
				player.mo.frame = C
			end
		else
			if progress >= powerupinterval / (cycles*2) then
				player.mo.frame = B
			else
				player.mo.frame = A
			end
		end
		if clock == powerupinterval * 2 then -- Ensures no animation weirdness happens due to flooring issues
			player.mo.state = S_PLAY_PAIN
			return true
		end
	end
}

kombiSMWItems["mushroom"] = {
	hudgraphic = "SMWMUSHROOM", -- All base HUD drawing systems use this to determine what the hell they're even drawing in the first place. Defaults to "NULLA0".
	priority = 1, -- Used to determine if we should replace our reserved item slot with this power-up. Higher replaces lower!
	collectionanimatesplayer = true,
	forcespr2 = SPR2_GROW,
	pickupsfx = sfx_mwmush,
	hudframes = 1, -- Animation frames for our HUD. Defaults to 1.
	objectsprite = SPR_KSMW, -- used for our associated MT_ object, refer to SRB2's documentation for how these are used! Defaults to SPR_KSMW.
	objectframe = A, -- used for our associated MT_ object, refer to SRB2's documentation for how these are used! Defaults to A.
	objectframes = 1, -- used for our associated MT_ object, refer to SRB2's documentation for how these are used! Defaults to 1.
	frametime = -1, -- used for our associated MT_ object, refer to SRB2's documentation for how these are used! Defaults to -1.
	movement = "slide", -- Movement type for this object, this one makes it always move forwards and immediately change direction when it hits a wall. Defaults to "stationary".
	initcollectfunc = function(player, clock, oldpower)
		player.previousstate = player.mo.state
		player.mo.state = S_KOMBI_GROW
	end,
	collectaniminpost = true, -- If true, collectfunc ONLY runs in a PostThink frame. Only use this if you're desperate to make something work. Default false.
	collectfunc = function(player, clock)
		local progress = clock%(powerupinterval/cycles)
		local phase = (clock-1)/powerupinterval
		if clock < powerupinterval then
			if progress >= powerupinterval / (cycles*2) then
				player.mo.frame = B
			else
				player.mo.frame = A
			end
		else
			if progress >= powerupinterval / (cycles*2) then
				player.mo.frame = B
			else
				player.mo.frame = C
			end
		end
		if clock == powerupinterval * 2 then -- Ensures no animation weirdness happens due to flooring issues
			player.mo.state = player.previousstate
			return true
		end
	end
}

kombiSMWItems["fireflower"] = {
	hudgraphic = "SMWFIREFLOWER1",
	priority = 2,
	pickupsfx = sfx_mwmush,
	usesfx = sfx_mwthrw, -- SFX to play when Shayde presses CUSTOM 2 with this power-up. Defaults to sfx_null.
	hudframes = 1,
	objectsprite = SPR_KSMW,
	objectframe = B,
	objectframes = 2,
	frametime = 18,
	movement = "stationary", -- stay there and think about what you've done
	prefcolor = SKINCOLOR_KOMBI_FIREFLOWER, -- The preferred color to switch back to after doing color-modifying effects, like with the color changing when we're invincible. Default is the player's skincolor variable.
	allowfirebutton = true, -- allows the power-up to be used with the Fire button.
	initcollectfunc = function(player, clock, oldpower)
		local index = ((clock/3)%#fireflowermap)+1
		player.mo.color = fireflowermap[index]
	end,
	collectfunc = function(player, clock)
		if clock == powerupinterval*2 then
			player.mo.color = SKINCOLOR_KOMBI_FIREFLOWER
			return true
		else
			local index = ((clock/3)%#fireflowermap)+1
			player.mo.color = fireflowermap[index]
		end
	end,
	usefunc = function(player) -- Called when Shayde presses CUSTOM 2 while he has this power-up.
		if player.weapondelay then return end
		local mo = P_SpawnPlayerMissile(player.mo, MT_FIREBALL, 0)
		if mo then
			P_InstaThrust(mo, player.mo.angle, ((mo.info.speed>>FRACBITS)*player.mo.scale) + player.speed)
			S_StartSound(player.mo, sfx_mario7)
		end
		player.weapondelay = TICRATE/3
	end,
	spinjumpfunc = function(player) -- Called when Shayde attempts to spinjump (CUSTOM 3) with this.
	end
}

kombiSMWItems["capefeather"] = {
	hudgraphic = "SMWCAPEFEATHER",
	priority = 2,
	pickupsfx = sfx_mwfeth,
	hudframes = 1,
	objectsprite = SPR_KSMW,
	objectframe = D,
	objectframes = 1,
	frametime = -1,
	movement = "leaf", -- glide down into the pits of nothingness like a falling leaf in autumn
	initcollectfunc = function(player, clock, oldpower)
		player.mo.color = player.skincolor
	end,
	collectfunc = function(player, clock)
		if clock == TICRATE then
			return true
		end
	end,
	usefunc = function(player)
	end,
	spinjumpfunc = function(player)
	end
}
/*
EXTRA FUNCTIONS THAT WE HAVE CODED, YET DON'T USE HERE:
activefunc -- Called every tic that we have this power-up.
duration -- How long this power-up will last for. Defaults to nil.
revertpowerup -- If we get hit (or if our duration value passes), this power-up is what we'll revert to. Default (only if both duration was set and said duration is the cause of our downgrade) is "mushroom".
canbereserved -- Determines if we can reserve this item. Default is true.
reservetransform -- What Power-Up this should get set to instead, if it just so happens that we already have this Power-Up or one that is of higher priority. Useful if you want to stomp out cheesing potential. Nothing is done if unset.
smbrules -- If you have to get a lower-priority item first, before you're allowed to take this one. Does not take into account if there's no item one priority value lower than yours. Defaults to false.
*/

SafeFreeSlot("sfx_kclear","sfx_kbossw","sfx_scaptr",
"MT_SAEXPL","MT_KOMBIMACANDCHEESE",
"SPR_SAEX","SPR_WARIOLANDWHEEL","SPR_MACNCHEESE", -- SAEX spawner is in WL4HP because i don't think i'd wanna write more hooks (proceeds to do it anyway)
"S_KOMBIMAC",
"SKINCOLOR_SUPER_COBALT1", "SKINCOLOR_SUPER_COBALT2", "SKINCOLOR_SUPER_COBALT3", "SKINCOLOR_SUPER_COBALT4", "SKINCOLOR_SUPER_COBALT5",
"SKINCOLOR_COBALTSUPER",
"SKINCOLOR_KOMBIAKAI","SKINCOLOR_KOMBIBLACKSMITH",
"sfx_kmland",
"sfx_waow0","sfx_waow1","sfx_waow2","sfx_waow3","sfx_waow4","sfx_waow5","sfx_waow6","sfx_waow7","sfx_waow8","sfx_waow9","sfx_waow10",
"sfx_waow11","sfx_waow12","sfx_waow13","sfx_waow14","sfx_waow15","sfx_waow16","sfx_waow17","sfx_waow18","sfx_kmcbad","sfx_kcgood","sfx_kcbest",
-- Idle voice lines
"sfx_sidmr2",
"sfx_sidmr1",
"sfx_sidtp0",
"sfx_sidss2",
"sfx_sidss1",
"sfx_sidss3",
"sfx_sidss4",
"sfx_sidss5",
"sfx_sidfe1",
"sfx_sidfe2",
"sfx_sidlw1",
"sfx_sidlw2",
"sfx_sidsd3",
"sfx_sidsd2",
"sfx_sidsd1",
"sfx_sidrm1",
"sfx_sidrm2",
"sfx_sidsh3",
"sfx_sidsh2",
"sfx_sidsh1",
"sfx_sidtp2",
"sfx_sidtp1",
"sfx_sidic3",
"sfx_sidic2",
"sfx_sidic1",
"sfx_sidco2",
"sfx_sidco1",
"sfx_sidwv3",
"sfx_sidwv2",
"sfx_sidwv1",
"sfx_sidec2",
"sfx_sidec1",
"sfx_sidgen",
"sfx_sidsup",
"sfx_sidbo4",
"sfx_sidbo3",
"sfx_sidun4",
"sfx_sidun3",
"sfx_sidun2",
"sfx_sidun1",
"sfx_sidbo2",
"sfx_sidbo1",
"sfx_sidcg1",
"sfx_sidcg2",
"sfx_sidcg3",
"sfx_sidsh0",
"sfx_sideg2",
"sfx_sideg1",
"sfx_sidtik",
"sfx_sideg0",
"sfx_sidmr3",
"SKINCOLOR_KOMBI_CUSTOM_LIFEWHITE",
"SKINCOLOR_KOMBI_CUSTOM_LIFERED",
"SKINCOLOR_KOMBI_CUSTOM_LIFES1CD",
"SKINCOLOR_KOMBI_CUSTOM_LIFES3",
"SKINCOLOR_KOMBI_CUSTOM_SPINBALLDISP1",
"sfx_hldeny",
"S_KOMBITRICK")
sfxinfo[sfx_sidmr2].caption = "Angel Island, huh?"
sfxinfo[sfx_sidmr1].caption = "Must be lonely here..."
sfxinfo[sfx_sidtp0].caption = "Not a fan of places like this..."
sfxinfo[sfx_sidss2].caption = "No time to rest!"
sfxinfo[sfx_sidss1].caption = "The station's the city center!"
sfxinfo[sfx_sidss3].caption = "I feel like a rat!"
sfxinfo[sfx_sidss4].caption = "No time to play!"
sfxinfo[sfx_sidss5].caption = "This place changed a lot!"
sfxinfo[sfx_sidfe1].caption = "Where does this end?"
sfxinfo[sfx_sidfe2].caption = "Wait, Robotnik!"
sfxinfo[sfx_sidlw1].caption = "It's so quiet here..."
sfxinfo[sfx_sidlw2].caption = "Where am I?"
sfxinfo[sfx_sidsd3].caption = "What's with this ship?"
sfxinfo[sfx_sidsd2].caption = "I hate this wind!"
sfxinfo[sfx_sidsd1].caption = "AAH! Don't fall!"
sfxinfo[sfx_sidrm2].caption = "That lava's hot!"
sfxinfo[sfx_sidrm1].caption = "Where'd the Egg Carrier go?"
sfxinfo[sfx_sidsh3].caption = "The cars barely move!"
sfxinfo[sfx_sidsh2].caption = "No time to relax!"
sfxinfo[sfx_sidsh1].caption = "Super sonic speed!"
sfxinfo[sfx_sidtp2].caption = "Looks deserted."
sfxinfo[sfx_sidtp1].caption = "Bumper car area entrance."
sfxinfo[sfx_sidic3].caption = "Watch and learn!"
sfxinfo[sfx_sidic2].caption = "Everything's frozen!"
sfxinfo[sfx_sidic1].caption = "It's cold!"
sfxinfo[sfx_sidco2].caption = "What's that smell? Trash?"
sfxinfo[sfx_sidco1].caption = "Pinball!"
sfxinfo[sfx_sidwv3].caption = "It's so high up!"
sfxinfo[sfx_sidwv2].caption = "I better get out of here!"
sfxinfo[sfx_sidwv1].caption = "I hear wind!"
sfxinfo[sfx_sidec2].caption = "Nice breeze!"
sfxinfo[sfx_sidec1].caption = "Just cruising!"
sfxinfo[sfx_sidgen].caption = "Better get moving!"
sfxinfo[sfx_sidsup].caption = "Chaos Emeralds power!"
sfxinfo[sfx_sidbo4].caption = "Now it's MY turn!"
sfxinfo[sfx_sidbo3].caption = "Where's his weak spot?"
sfxinfo[sfx_sidun4].caption = "I smell oil!"
sfxinfo[sfx_sidun3].caption = "That's his core!"
sfxinfo[sfx_sidun2].caption = "Not bad!"
sfxinfo[sfx_sidun1].caption = "Not getting away this time!"
sfxinfo[sfx_sidbo2].caption = "You're no match!"
sfxinfo[sfx_sidbo1].caption = "He can't be invincible!"
sfxinfo[sfx_sidcg1].caption = "No fighting!"
sfxinfo[sfx_sidcg2].caption = "Been good, guys?"
sfxinfo[sfx_sidcg3].caption = "Such a peaceful place!"
sfxinfo[sfx_sidsh0].caption = "Got sand in my eye!"
sfxinfo[sfx_sideg2].caption = "This ship is too weird!"
sfxinfo[sfx_sideg1].caption = "This ship's too much!"
sfxinfo[sfx_sidtik].caption = "That's bad!"
sfxinfo[sfx_sideg0].caption = "Robotnik's base!"
sfxinfo[sfx_sidmr3].caption = "Now this is more like it!"
-- Divisor lmao
sfxinfo[sfx_kclear].caption = "Yes!"
sfxinfo[sfx_kbossw].caption = "I'll play with you later!"
sfxinfo[sfx_scaptr].caption = 'Hey; let go!'
sfxinfo[sfx_waow0].caption = "Ya-hooooo!"
sfxinfo[sfx_waow1].caption = "Yahooo!"
sfxinfo[sfx_waow2].caption = "Ya-hoooo!"
sfxinfo[sfx_waow3].caption = "Ya-hoo!"
sfxinfo[sfx_waow4].caption = "Yahoo!"
sfxinfo[sfx_waow5].caption = "Hey, go!"
sfxinfo[sfx_waow6].caption = "Wow!"
sfxinfo[sfx_waow7].caption = "Wohhw!"
sfxinfo[sfx_waow8].caption = "Wow!"
sfxinfo[sfx_waow9].caption = "Ha, ha ha ha ha ha!"
sfxinfo[sfx_waow10].caption = "Hee, hee hee hee hee hee!"
sfxinfo[sfx_waow11].caption = "Ha ha- haa!!"
sfxinfo[sfx_waow12].caption = "Ha, ha ha ha ha!!"
sfxinfo[sfx_waow13].caption = "E-E-E-EXCLELLENT-E!"
sfxinfo[sfx_waow14].caption = "Excellent-e!"
sfxinfo[sfx_waow15].caption = "Excellent-e!"
sfxinfo[sfx_waow16].caption = "Alright!"
sfxinfo[sfx_waow17].caption = "Alright!"
sfxinfo[sfx_waow18].caption = "Wah!"
sfxinfo[sfx_hldeny].caption = "\135Can't Use\x80" -- for SOME reason using the usual hex for this caption turns it cyan and eats the first two proper letters
end

if not K_MMStats then rawset(_G, "K_MMStats", {}) end

local function safeGetMT(mt)
	local success, value = pcall(function() return mt end)
	return success and value or nil
end

--- Initializes health for a mobj.
--- @param mobj table The mobj to initialize.
rawset(_G, "HL_InitHealth", function(mobj)
	local health = kombi.RunHook("GetEnemyHealth", mobj)
	if not health then
		mobj.mmhealth = $ or (K_MMStats[mobj.type] and K_MMStats[mobj.type].health) or
			FixedMul(max(1, FixedInt(FixedSqrt(max(1, FixedDiv(FixedMul(mobj.radius * 2, mobj.height), 4 * FRACUNIT / 3))))), FRACUNIT * 7 / 25)
		if type(mobj.mmhealth) == "table" then
			mobj.mmhealth = mobj.mmhealth.health
		end
		mobj.hl1armor = 0
	end
end)

---@param mobj mobj_t
addHook("MobjSpawn", function(mobj)
	HL_InitHealth(mobj)
end)

rawset(_G, "DMG", { -- TYPEOFDAMAGE
	GENERIC = 0,
	GIB = 1,
	BLAST = 1,
	NOGIB = 2, -- Don't gib even if victim health reaches less than -50% of their max health.
})

--- Special damage handlers.
rawset(_G, "kombiMMSpecialHandlers", {
	["doomguy"] = function(tmthing, thing, damage)
		P_DamageMobj(thing, tmthing, tmthing.target, damage * 5, 0)
	end,
	["bj"] = function(tmthing, thing, damage)
		if thing.player.wolfenstein then
			thing.player.wolfenstein.health = $ - damage * 5
			P_DamageMobj(thing, tmthing, tmthing.target, 0, 0)
			if thing.player.wolfenstein.health < 0 then
				P_KillMobj(thing, tmthing, tmthing.target, 0)
			end
		end
	end,
	["duke"] = function(tmthing, thing, damage)
		duke_roboinfo[tmthing.type].damage = damage * 5
		P_DamageMobj(thing, tmthing, tmthing.target, 1, 0)
	end,
	["tailsguy"] = function(tmthing, thing, damage)
		local damage = tmthing.mmdamage or 1
		thing.player.tgvars.health = $ - (damage * 5) + 10
		P_DamageMobj(thing, tmthing, tmthing.target, 100, 0)
		if thing.player.tgvars.health < 0 then
			P_KillMobj(thing, tmthing, tmthing.target, 0)
		end
		thing.player.powers[pw_flashing] = 0
	end,
	["samus"] = function(tmthing, thing, damage)
		TakeSamusEnergy(thing.player, damage, true, tmthing, tmthing.target)
	end,
	["basesamus"] = function(tmthing, thing, damage)
		TakeSamusEnergy(thing.player, damage * 5, true, tmthing, tmthing.target)
	end,
	["mcsteve"] = function(tmthing, thing, damage)
		if stevehelper then
			stevehelper.damage(thing.player, inflictor, damage)
		end
	end,
	["bionik"] = function(tmthing, thing, damage)
		if not thing.player.kombimm then print("No pips?") return end

		thing.player.powers[pw_flashing] = 50
		P_DoPlayerPain(thing.player, src, inf)
		P_PlayerEmeraldBurst(thing.player, false)
		P_PlayerWeaponAmmoBurst(thing.player)
		P_PlayerFlagBurst(thing.player, false)

		thing.player.kombimm.curpips = $ - damage

		if thing.player.kombimm.curpips <= 0 then P_KillMobj(thing, tmthing, (tmthing and tmthing.target) or tmthing, 0) end
	end,
})

rawset(_G, "K_DoDamage", function(thing, tmthing, dmg)
	local hldamage = dmg or (tmthing and tmthing.mmdamage)
	if not thing.mmhealth then HL_InitHealth(thing) end
	print("Victim health was " .. thing.mmhealth)

	if hldamage then
		if thing.hl1armor then
			thing.hl1armor = max(thing.hl1armor - (2 * (hldamage * FRACUNIT) / 5), 0)
			thing.mmhealth = max(thing.mmhealth - hldamage / 5 + min(thing.hl1armor / FRACUNIT, 0), 0)
		else
			thing.mmhealth = thing.mmhealth - hldamage
		end
		print("Dealt " .. hldamage .. " damage")
		print("Victim health is now " .. thing.mmhealth)
		if thing.mmhealth <= 0 then
			P_KillMobj(thing, tmthing, (tmthing and tmthing.target) or tmthing, 0)
		end
	end
end)

--- Damages a mobj based on its health logic.
--- @param tmthing mobj_t Damage source.
--- @param thing mobj_t Target mobj.
--- @param customDamage number? Optional custom damage.
--- @param customDamageType number? Optional damage type override.
rawset(_G, "HL_HurtMobj", function(tmthing, thing, customDamage, customDamageType)
	if thing.megaman then P_DamageMobj(thing, tmthing, tmthing.target, tmthing.id) return end
	local damagetype = customDamageType or tmthing.mmdamagetype
	local damage = customDamage or tmthing.mmdamage or tmthing.damage
	if not (thing.flags & MF_SHOOTABLE) then return end
	if damage or 0 > 0 then
		S_StartSound(thing, sfx_kmmdmg)
		if kombiMMSpecialHandlers[thing.skin] then
			kombiMMSpecialHandlers[thing.skin](tmthing, thing, customDamage or tmthing.mmdamage)
		elseif thing.skin == "kombifreeman" then
			P_DamageMobj(thing, tmthing, tmthing.target, damage * 5, customDamageType or 0)
		else
			K_DoDamage(thing, tmthing, damage)
		end
	end
end)

rawset(_G, "HL_GetDistance", function(obj1, obj2) -- get distance between two objects; useful for things like explosion damage calculation
	if not obj1 or not obj2 then return nil end -- Ensure both objects exist

	local dx = obj1.x - obj2.x
	local dy = obj1.y - obj2.y
	local dz = obj1.z - obj2.z

	return FixedHypot(FixedHypot(dx, dy), dz) -- 3D distance calculationd
end)

function A_StopMomentum(actor)
	if actor.momx and actor.momy and actor.momz then
		actor.angle = R_PointToAngle2(0, 0, actor.momx, actor.momy)
		local horizontalSpeed = R_PointToDist2(0, 0, actor.momx, actor.momy)
		actor.pitch = -R_PointToAngle2(0, 0, horizontalSpeed, actor.momz)
	end
	actor.momx = 0
	actor.momy = 0
	actor.momz = 0
	actor.flags = $|MF_NOGRAVITY
end

function A_HLExplode(actor, range, baseDamage)
	if not (actor and actor.valid) then return end -- Ensure the actor exists

	local function DamageAndBoostNearby(refmobj, foundmobj)
		if not foundmobj or foundmobj == refmobj then return end -- Skip if no object or self

		if not P_CheckSight(refmobj, foundmobj) then return end -- Skip if we don't have a clear view

		local dist = HL_GetDistance(refmobj, foundmobj)
		if dist > range then return end -- Only affect objects within range

		-- Calculate and apply damage
		local damage = max(1, FixedMul(baseDamage or 100, FixedDiv(range - dist, range)))
		HL_HurtMobj(refmobj, foundmobj, damage, DMG.BLAST)
	end

	-- Process nearby objects for damage and boosting
	searchBlockmap("objects", DamageAndBoostNearby, actor, actor.x - range, actor.x + range, actor.y - range, actor.y + range)

	-- Process breakable FOFs in affected sectors
	local function ProcessFOFs(sector)
		if sector then
			for rover in sector.ffloors() do
				if (rover.flags & FOF_BUSTUP) and (rover.flags & FOF_EXISTS) then  -- Check if the FOF is real and is breakable
					EV_CrumbleChain(sector, rover)
				end
			end
		end
	end

	local function ProcessSectorLines(refmobj, line)
		-- Check both front and back sectors of the line
		ProcessFOFs(line.frontsector)
		ProcessFOFs(line.backsector)
	end

	-- Search for lines in the affected area
	searchBlockmap("lines", ProcessSectorLines, actor, actor.x - (range/2), actor.x + (range/2), actor.y - (range/2), actor.y + (range/2))

	-- Stop momentum
	A_StopMomentum(actor)
end

--- Sets an object's stats.
rawset(_G, "K_SetStats", function(mt, wishhealth, wishdamage)
	local mobjType = type(mt) == "string" and _G[mt] or mt
	if not mobjType then return end
	K_MMStats[mobjType] = {health = wishhealth, damage = wishdamage}
end)

-- Utility function to find the index of a value in a table
function table.indexOf(tbl, value)
	for i, v in ipairs(tbl) do
		if v == value then
			return i
		end
	end
	return nil
end

--- Switches the player's weapon.
--- @param player player_t The target to switch weapons.
--- @param direction integer The direction you want to search in. Expected to be 1 or -1.
rawset(_G, "K_SwitchWeapon", function(player, direction)
	-- Ensure the player and inventory are valid
	if not (player and player.kombimm and player.kombimm.inv) then return end

	-- Get all available weapon names from the inventory
	local weapon_list = {}
	for weapon_name, owned in pairs(player.kombimm.inv) do
		if owned and KMM_WpnStats[weapon_name] then
			table.insert(weapon_list, weapon_name)
		end
	end

	-- Exit early if there are no available weapons
	if #weapon_list == 0 then return end

	-- Determine the current weapon's index
	local current_index = table.indexOf(weapon_list, player.kombimm.weapon) or 1 -- Default to first weapon if not found

	-- Calculate the new weapon index with wrapping
	local new_index = (((current_index + direction - 1) % #weapon_list) + 1)
	if new_index == 0 then new_index = #weapon_list end

	-- Update the player's weapon
	player.kombimm.weapon = weapon_list[new_index]
end)

local function SetupObjects()
	-- Zone 1
	K_SetStats(safeGetMT(MT_BLUECRAWLA), {health = 10}, {dmg = 2})
	K_SetStats(safeGetMT(MT_REDCRAWLA), {health = 12}, {dmg = 3})
	K_SetStats(safeGetMT(MT_GFZFISH), {health = 8}, {dmg = 3})
	K_SetStats(safeGetMT(MT_GOLDBUZZ), {health = 14}, {dmg = 3})

	-- Zone 2
	K_SetStats(safeGetMT(MT_REDBUZZ), {health = 16}, {dmg = 3})
	K_SetStats(safeGetMT(MT_DETON), {health = 18}, {dmg = 4, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_POPUPTURRET), {health = 12}, {dmg = 3})
	K_SetStats(safeGetMT(MT_SPRINGSHELL), {health = 20}, {dmg = 4})
	K_SetStats(safeGetMT(MT_YELLOWSHELL), {health = 20}, {dmg = 4})

	-- Zone 3
	K_SetStats(safeGetMT(MT_SKIM), {health = 22}, {dmg = 4, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_CRUSHSTACEAN), {health = 24}, {dmg = 4})
	K_SetStats(safeGetMT(MT_JETJAW), {health = 26}, {dmg = 5})
	K_SetStats(safeGetMT(MT_BIGMINE), {health = 28}, {dmg = 5, dmgtype = DMG.BLAST})

	-- Zone 4
	K_SetStats(safeGetMT(MT_FACESTABBER), {health = 30}, {dmg = 5})
	K_SetStats(safeGetMT(MT_FACESTABBERSPEAR), nil, {dmg = 5, dmgtype = DMG.GIB})
	K_SetStats(safeGetMT(MT_ROBOHOOD), {health = 32}, {dmg = 5})
	K_SetStats(safeGetMT(MT_EGGGUARD), {health = 34}, {dmg = 6})
	K_SetStats(safeGetMT(MT_GSNAPPER), {health = 36}, {dmg = 6})

	-- Zone 5
	K_SetStats(safeGetMT(MT_VULTURE), {health = 38}, {dmg = 6})
	K_SetStats(safeGetMT(MT_POINTY), {health = 40}, {dmg = 7})
	K_SetStats(safeGetMT(MT_MINUS), {health = 42}, {dmg = 7})
	K_SetStats(safeGetMT(MT_CANARIVORE), {health = 44}, {dmg = 7})

	-- Zone 6
	K_SetStats(safeGetMT(MT_UNIDUS), {health = 46}, {dmg = 7})
	K_SetStats(safeGetMT(MT_PYREFLY), {health = 48}, {dmg = 8})
	K_SetStats(safeGetMT(MT_PTERABYTE), {health = 50}, {dmg = 8})
	K_SetStats(safeGetMT(MT_DRAGONBOMBER), {health = 52}, {dmg = 9, dmgtype = DMG.BLAST})

	-- Zone 7
	K_SetStats(safeGetMT(MT_JETTBOMBER), {health = 54}, {dmg = 9, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_JETTGUNNER), {health = 56}, {dmg = 9})
	K_SetStats(safeGetMT(MT_SNAILER), {health = 58}, {dmg = 10})
	K_SetStats(safeGetMT(MT_CRAWLACOMMANDER), {health = 60}, {dmg = 10})
	K_SetStats(safeGetMT(MT_SPINCUSHION), {health = 62}, {dmg = 10})

	-- Bonus Zone 1
	K_SetStats(safeGetMT(MT_PENGUINATOR), {health = 30}, {dmg = 5})
	K_SetStats(safeGetMT(MT_POPHAT), {health = 32}, {dmg = 5})

	-- Challenge Zone 1
	K_SetStats(safeGetMT(MT_CACOLANTERN), {health = 34}, {dmg = 6})
	K_SetStats(safeGetMT(MT_SMASHINGSPIKEBALL), nil, {dmg = 10, dmgtype = DMG.GIB})

	-- Challenge Zone 2
	K_SetStats(safeGetMT(MT_HIVEELEMENTAL), {health = 36}, {dmg = 6}) -- Glorified beehive
	K_SetStats(safeGetMT(MT_BUMBLEBORE), {health = 38}, {dmg = 7}) -- spawned by MT_HIVEELEMENTAL
	K_SetStats(safeGetMT(MT_SPINBOBERT), {health = 40}, {dmg = 7})
	K_SetStats(safeGetMT(MT_BANPYURA), {health = 42}, {dmg = 7})
	K_SetStats(safeGetMT(MT_HANGSTER), {health = 44}, {dmg = 7})

	-- Challenge Zone 3
	K_SetStats(safeGetMT(MT_BUGGLE), {health = 46}, {dmg = 8})

	-- Bonus Zone 2
	K_SetStats(safeGetMT(MT_GOOMBA), {health = 12}, {dmg = 2})
	K_SetStats(safeGetMT(MT_BLUEGOOMBA), {health = 12}, {dmg = 2}) -- equals MT_GOOMBA

	-- Act 3 Bosses
	K_SetStats(safeGetMT(MT_EGGMOBILE), {health = 60}, {dmg = 10}) -- Zone 1 boss
	K_SetStats(safeGetMT(MT_EGGMOBILE2), {health = 70}, {dmg = 10}) -- Zone 2 boss
	K_SetStats(safeGetMT(MT_EGGMOBILE3),   {health = 80}, {dmg = 11}) -- Zone 3 boss
	K_SetStats(safeGetMT(MT_EGGMOBILE4),   {health = 90}, {dmg = 11}) -- Zone 4 boss
	K_SetStats(safeGetMT(MT_SHOCKWAVE),    nil, {dmg = 6, dmgtype = DMG.GIB}) -- Zone 4 Electric Shockwave
	K_SetStats(safeGetMT(MT_FANG),		 {health = 100}, {dmg = 12}) -- Zone 5 boss
	K_SetStats(safeGetMT(MT_METALSONIC_BATTLE), {health = 120}, {dmg = 13}) -- Zone 8 boss
	K_SetStats(safeGetMT(MT_CYBRAKDEMON),  {health = 150}, {dmg = 15, dmgtype = DMG.GIB}) -- Final Zone boss
	K_SetStats(safeGetMT(MT_CYBRAKDEMON_ELECTRIC_BARRIER), nil, {dmg = 15, dmgtype = DMG.GIB})
	K_SetStats(safeGetMT(MT_CYBRAKDEMON_VILE_EXPLOSION), nil, {dmg = 18, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_CYBRAKDEMON_MISSILE), nil, {dmg = 16, dmgtype = DMG.BLAST})
	-- Other
	K_SetStats(safeGetMT(MT_ROSY),		 {health = 20})
	K_SetStats(safeGetMT(MT_PLAYER),	   {health = 28})
	-- K_SetStats(safeGetMT("MT_SUPERARM"), {health = 28}, {dmg = nil, dmgtype = DMG.GIB})
	-- K_SetStats(safeGetMT("MT_GUTSMAN"), {health = 28}, {dmg = nil, dmgtype = DMG.GIB})
	-- Projectiles
	K_SetStats(safeGetMT(MT_REDRING),		 nil, {dmg = 2})
	K_SetStats(safeGetMT(MT_THROWNBOUNCE),	  nil, {dmg = 2})
	K_SetStats(safeGetMT(MT_THROWNAUTOMATIC),   nil, {dmg = 2})
	K_SetStats(safeGetMT(MT_THROWNSCATTER),	 nil, {dmg = 2})
	K_SetStats(safeGetMT(MT_THROWNGRENADE),	 nil, {dmg = 2, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_THROWNEXPLOSION),   nil, {dmg = 2, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_CORK),			  nil, {dmg = 2}) -- used by MT_FANG
	K_SetStats(safeGetMT(MT_FBOMB),           nil, {dmg = 10, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_ROCKET),			nil, {dmg = 3, dmgtype = DMG.BLAST}) -- used by MT_CYBRAKDEMON
	K_SetStats(safeGetMT(MT_LASER),			 nil, {dmg = 3})
	K_SetStats(safeGetMT(MT_TORPEDO),		   nil, {dmg = 9, dmgtype = DMG.BLAST}) -- Zone 4 Boss Torpedo
	K_SetStats(safeGetMT(MT_TORPEDO2),		  nil, {dmg = 9, dmgtype = DMG.BLAST}) -- Zone 4 Boss Torpedo (albeit now shot by his decoys)
	K_SetStats(safeGetMT(MT_ENERGYBALL),		nil, {dmg = 2})
	K_SetStats(safeGetMT(MT_MINE),			  nil, {dmg = 2, dmgtype = DMG.BLAST})
	K_SetStats(safeGetMT(MT_JETTBULLET),		nil, {dmg = 2})
	K_SetStats(safeGetMT(MT_TURRETLASER),	   nil, {dmg = 3})
	K_SetStats(safeGetMT(MT_ARROW),			 nil, {dmg = 2}) -- arrow from MT_ROBOHOOD
	K_SetStats(safeGetMT(MT_DEMONFIRE),		 nil, {dmg = 3})
	K_SetStats(safeGetMT(MT_CANNONBALL),		nil, {dmg = 3, dmgtype = DMG.GIB})
end

addHook("AddonLoaded", function()
	SetupObjects()
end)

local transtunes = {
	[TR_ZOMBIE] = "wl3zmb",
	[TR_FIRE] = "wl3fir",
	[TR_FLAT] = "wl3fla"
}

--- Applies a Wario Land transformation to the target.
--- @param target table The object to transform.
--- @param trans string The transformation identifier.
--- @return boolean True if the transformation was applied, otherwise nil.
rawset(_G, "K_SetWLTransformation", function(target,trans) -- environmental effects and their consequences
	if target and trans and not target.transformation then
		S_StartSound(target, sfx_wltran)
		local newform = kombi.RunHook("PlayerWLTrans", target, trans) or trans
		target.transformation = newform
		if transtunes[trans] then
			S_ChangeMusic(transtunes[trans], true, player)
		end
		return true
	end
end)

--- Resets the Wario Land transformation of the target.
--- @param target table The object whose transformation is to be reset.
--- @return nil
rawset(_G, "K_ResetWLTransformation", function(target) -- okay u're good to go naow
	local tunecheck = transtunes[target.transformation]
	if target then
		local newform = kombi.RunHook("PlayerWLTrans", target, "reset")
		target.transformation = newform
		target.color = skins[target.skin].prefcolor
		target.player.normalspeed = skins[target.skin].normalspeed
		target.player.kombi.speedcap = false
		if kombi.charDefs[target.skin] then
			if not kombi.charDefs[target.skin].squashAndStretch then
				target.player.realmo.spriteyscale = FRACUNIT
				target.player.realmo.spritexscale = FRACUNIT
			end
		end
		COM_BufInsertText(target.player, "tunes -default")
	end
end)

rawset(_G, "kombidrawwl4font", function(v,text,x,y,flags) -- peakio land 4 font
	local dotext = text
	local xpos = x
	local ypos = y
	local textflags = flags or 0
	for i = 1,#dotext do
		local dothis = dotext:byte(i,i);
		v.draw(xpos, ypos, v.cachePatch("WL4FONT" .. dothis), textflags)
		xpos = $+8
	end
end)

local oppositefaces = {
	--awake to asleep
	["JOHNBLK1"] = "JOHNBLK0",
	--asleep to awake
	["JOHNBLK0"] = "JOHNBLK1",
}

rawset(_G, "K_SwapKeroBlocks", function()
	for sec in sectors.iterate do
		for rover in sec.ffloors() do
			if not rover.valid then continue end
			local side = rover.master.frontside
			if not (side.midtexture == R_TextureNumForName("JOHNBLK1")
			or side.midtexture == R_TextureNumForName("JOHNBLK0")) then
				continue
			end
			local oppositeface = oppositefaces[
				string.sub(R_TextureNameForNum(side.midtexture),1,8)
			]
			if oppositeface == nil then continue end

			if rover.flags & FOF_SOLID then
				rover.flags = $|FOF_NOSHADE&~(FOF_SOLID)
				rover.alpha = 255
			else
				rover.flags = $|FOF_SOLID&~(FOF_NOSHADE)
				rover.alpha = 255
			end
			side.midtexture = R_TextureNumForName(oppositeface)
		end
	end
end)

rawset(_G, "kombiDrawSMWFont", function(v,text,x,y,flags,colormap) -- super midio world font
	local dotext = tostring(text)
	local xpos = x
	local ypos = y
	local textflags = flags or 0
	local cmap = colormap or v.getColormap(nil, SKINCOLOR_WHITE)
	for i = 1,#dotext do
		local dothis = dotext:byte(i,i);
		v.draw(xpos, ypos, v.cachePatch("SMWHUDFONT" .. dothis), textflags, cmap)
		xpos = $+8
	end
end)

local SMWAllowedChars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890!?" -- everything i bothered to set up

rawset(_G, "kombiDrawSMWLifeFont", function(v, text, x, y, flags, colormap) -- the SMW font but unnecessarily italicized
	local dotext = tostring(text):upper():gsub(".", function(c)
		return SMWAllowedChars:find(c, 1, true) and c or "?"
	end)

	local xpos = x
	local ypos = y
	local textflags = flags or 0
	local cmap = colormap or v.getColormap(nil, SKINCOLOR_WHITE)

	for i = 1,#dotext do
		local dothis = dotext:byte(i,i)
		local thetext = v.cachePatch("SMWLIFEFONT" .. dothis)
		v.draw(xpos, ypos, thetext, textflags, cmap)
		xpos = xpos+thetext.width-1
	end
end)

rawset(_G, "kombiGetSMWLifeFontWidth", function(v,text) -- above but purely for getting the width
	local dotext = tostring(text):upper():gsub(".", function(c)
	return SMWAllowedChars:find(c, 1, true) and c or "?"
	end)
	local xpos = 0
	for i = 1,#dotext do
		local dothis = dotext:byte(i,i)
		local thetext = v.cachePatch("SMWLIFEFONT" .. dothis)
		xpos = xpos+thetext.width-1
	end
	return xpos
end)

rawset(_G, "kombiDrawSpinballFont", function(v,text,x,y,size,flags,colormap) -- peaknic spinball font
	local dotext = tostring(text):upper()
	local xpos = x
	local ypos = y
	local textflags = flags or 0
	local cmap = colormap or v.getColormap(nil, SKINCOLOR_GREEN)
	if size then
		xpos = $*FRACUNIT
	end
	for i = 1,#dotext do
		local dothis = dotext:byte(i,i)
		local thetext = v.cachePatch("SPINBALL" .. dothis)
		if size then
			v.drawScaled(xpos, ypos*FRACUNIT, size, thetext, textflags, colormap)
			xpos = $+FixedMul(thetext.width*FRACUNIT, size)
		else
			v.draw(xpos, ypos, thetext, textflags, cmap)
			xpos = $+thetext.width
		end
	end
end)

--- Returns the player_t associated with the provided object.
--- @param var userdata|table Either a player_t or an object (mobj_t) containing a player reference.
--- @return table The player_t object.
rawset(_G, "K_GetPlayer", function(var) -- adapt to getting either the mobj_t of the player or the player_t itself
	if var and var.valid and var.mo then
		return var -- Already a player_t
	end
	if var and var.valid and var.player then
		return var.player -- Get player_t from mobj_t
	end
	-- What the hell?! We're not supposed to be down here! Stop the count and get us the hell outta this place!!
	local errortype = type(var) == "userdata" and userdataType(var) or type(var)
	error("Bad argument #1 to 'K_GetPlayer' (PLAYER_T* or MOBJ_T* with reference to a PLAYER_T* expected, got " .. errortype .. ")", 2) -- Print an error to the console!! Let them know how badly they fucked up!!!
	-- "A dud!" - The Simpsons... I think
	return {}
end)

--- Pauses the player.
--- @param player table The player to pause.
--- @return nil
rawset(_G, "K_PauseMomentum", function(player) -- stop the player
	if not player.paused then
		player.oldvel = {x = player.mo.momx, y = player.mo.momy, z = player.mo.momz, angle = player.drawangle}
		player.mo.momx = 0
		player.mo.momy = 0
		player.mo.momz = 0
		player.paused = true
		player.freezeframe = player.mo.frame
		player.freezesprite2 = player.mo.sprite2
	end
end)

--- Resumes the player.
--- This assumes you have ran K_PauseMomentum previously.
--- @param player table The player to resume.
--- @return nil
rawset(_G, "K_ResumeMomentum", function(player) -- stopn't the player
	if player.paused then
		if player.oldvel then
			player.mo.momx = player.oldvel.x
			player.mo.momy = player.oldvel.y
			player.mo.momz = player.oldvel.z
		end
		player.paused = false
	else
		error("Call to K_ResumeMomentum to an unpaused player!", 1)
	end
end)

--- Validates a given power-up and returns its configuration table.
---@param newpower any  -- The power-up to validate.
---@return table|nil  -- Returns the configuration table if valid; otherwise, nil.
rawset(_G, "K_PowerUpValidityChecks", function(newpower) -- checks to make the below work fine
	if not newpower then
		return
	end
	local powerupconvars = kombiSMWItems[newpower]
	if not powerupconvars then
		local errortype = type(var) == "userdata" and userdataType(var) or (type(var) == "string" and var) or type(var)
		error("Bad argument #1 to 'K_SetPowerUp' (valid POWER_T* expected, got " .. errortype .. ")", 2) -- please don't give us something we don't even know anything about
		return
	else
		return powerupconvars
	end
end)

--- Updates the player's reserve item if the new power-up has an equal or higher priority than the current one.
---@param victim any  -- The identifier for the target player.
---@param currentItem any  -- The current item/power-up.
---@return nil
rawset(_G, "K_UpdateReserveItem", function(victim,currentItem) -- set reserve item, includes checks to make sure we don't replace anything better
	local powerup = kombi.RunHook("PlayerItemReserve", target, currentItem) or currentItem
	if not powerup then return end
	local player = K_GetPlayer(victim)
	if not player then
		return
	end
	local selectedItemData = K_PowerUpValidityChecks(powerup)
	if not selectedItemData then
		error("Unexpected circumstance in 'K_UpdateReserveItem' (Item " .. powerup .. " does not exist!)", 2)
		return
	end
	if not selectedItemData.priority then
		warn("Unexpected circumstance in 'K_UpdateReserveItem' (Item " .. powerup .. " lacks a priority argument!)")
		selectedItemData.priority = 0
	end
	local reserveItemData = K_PowerUpValidityChecks(player.kombi.smwreserveitem)
	local currentItemData = K_PowerUpValidityChecks(player.kombi.smwpowerupstate)
	if selectedItemData and selectedItemData.priority then
		-- don't be mid and attempt to replace our item if we have a better one
		if selectedItemData.priority >= currentItemData.priority and not (currentItemData.reservable == false) then
			player.kombi.smwreserveitem = powerup
			if selectedItemData.reservesfx != nil then
				S_StartSound(player.mo, selectedItemData.reservesfx)
			else
				S_StartSound(player.mo, sfx_mwresr)
			end
		end
	end
end)

--- Sets the player's active power-up and triggers its associated effects.
--- Different from K_PushPowerUp in that this is forced.
---@param victim any  -- The target player.
---@param newpower any  -- The new power-up to assign.
---@return nil
rawset(_G, "K_SetPowerUp", function(victim, newpower) -- set current item, regardless of what our old item was
	local powerup = kombi.RunHook("PlayerItemGet", target, currentItem, true) or newpower
	local powerupconvars = K_PowerUpValidityChecks(powerup) -- TODO: Fire Flower to Cape Feather doesn't reserve the Fire Flower... Wonder why? Super Mushroom to Fire Flower works fine...
	if not powerupconvars then return end
	local player = K_GetPlayer(victim)
	if not player then return end
	local oldpower = player.kombi.smwpowerupstate
	if not oldpower then
		error("Unexpected circumstance in 'K_SetPowerUp' (Player's previous power does not exist!)", 2)
		return
	end
	player.kombi.smwpowerupstate = powerup
	local pickupSound = powerupconvars.pickupsfx != nil and powerupconvars.pickupsfx or sfx_mwmush
	S_StartSound(player.mo, pickupSound)
	K_PauseMomentum(player)
	player.kombi.clock = 0
	if powerupconvars.initcollectfunc then
		powerupconvars.initcollectfunc(player, player.kombi.clock, oldpower) -- (player, animclock, prevpower)
	elseif powerupconvars.collectfunc then
		powerupconvars.collectfunc(player, player.kombi.clock, oldpower)
	end
	player.incollectanim = true
end)

--- Pushes a new power-up onto the player if it is of higher (or equal) priority; otherwise, updates the reserve.
--- Different from K_SetPowerUp in that it doesn't always switch the current power-up.
---@param victim any  -- The target player.
---@param newpower any  -- The power-up to push.
---@return void
rawset(_G, "K_PushPowerUp", function(victim, newpower) -- set current item only if it's of better status
	local powerup = kombi.RunHook("PlayerItemGet", target, currentItem, false) or newpower
	local powerupconvars = K_PowerUpValidityChecks(powerup)
	if not powerupconvars then return end
	local player = K_GetPlayer(victim)
	if not player then return end
	local currentPower = player.kombi.smwpowerupstate
	local currentPowerConvars = kombiSMWItems[currentPower]
	local powerupconvars = kombiSMWItems[powerup]
	if not powerupconvars then
		error("Bad argument #1 to 'K_PushPowerUp' (valid POWER_T* expected, got " .. tostring(powerup) .. ")", 2) -- please don't give us something we don't even know anything about
		return
	end
	if powerup ~= currentPower and
	(not currentPowerConvars or powerupconvars.priority >= currentPowerConvars.priority) then
		K_UpdateReserveItem(player, currentPower)
		K_SetPowerUp(victim, powerup)
	elseif currentPowerConvars and powerupconvars.priority <= currentPowerConvars.priority or powerup == currentPower then
		K_UpdateReserveItem(player, powerup)
	end
end)

rawset(_G, "kombidrawlifefont", function(v,text,x,y,size,lifetype,flags) -- Draw Genesis-like life font
	local dotext = text
	local xpos = x or 0
	local ypos = y or 0
	local lifetypes =
	{
	["0"] = 0,
	["white"] = 0,
	["none"] = 0,
	["1"] = 1,
	["s1"] = 1,
	["sonic 1"] = 1,
	["sonic the hedgehog 1"] = 1,
	["scd"] = 1,
	["sonic cd"] = 1,
	["sonic the hedgehog cd"] = 2,
	["2"] = 2,
	["s3"] = 2,
	["sonic 3"] = 2,
	["sonic the hedgehog 3"] = 2,
	["s3k"] = 2,
	["sonic 3 & knuckles"] = 2,
	["sonic 3 and knuckles"] = 2,
	}
	local colormap
	if type(lifetype) == "userdata" and userdataType(lifetype) == "colormap" then
		colormap = lifetype
	else
		colormap = v.getColormap(nil, SKINCOLOR_KOMBI_CUSTOM_LIFEWHITE+lifetypes[string.lower(tostring(lifetype or 0))])
	end
	local textflags = flags or 0
	if size then
		xpos = $*FRACUNIT
		for i = 1,tostring(dotext):len() do
			local dothis = dotext:byte(i,i)
			local thetext = v.cachePatch("KMBILIVE" .. dothis)
			v.drawScaled(xpos, ypos*FRACUNIT, size, thetext, textflags, colormap)
			xpos = $+FixedMul(thetext.width*FRACUNIT,size)
		end
	else
		for i = 1,tostring(dotext):len() do
			local dothis = dotext:byte(i,i)
			local thetext = v.cachePatch("KMBILIVES" .. dothis)
			v.draw(xpos, ypos, thetext, textflags, colormap)
			xpos = $+thetext.width
		end
	end
end)

rawset(_G, "kombigetlifefontwidth", function(v,text) -- above, but purely for font width
	local dotext = text
	local xpos = 0
	for i = 1,tostring(dotext):len() do
		local dothis = dotext:byte(i,i)
		local thetext = v.cachePatch("KMBILIVES" .. dothis)
		xpos = $+thetext.width
	end
	return xpos
end)

local coolBonuses = {100,200,300,400,500,600,800,1000,1500,2000}

--- Applies a bonus to the player's score and updates bonus tracking data.
--- Expected bonus value is within 0-10.
---@param player any  -- The player object.
---@param bonus number  -- The bonus value; only values greater than 0 are processed.
---@return void
rawset(_G, "K_GiveSA2Bonus", function(player,bonus)
	if bonus > 0 then -- can't index out of lists!
		local score = coolBonuses[min(bonus,10)] -- I know y'all gon' try to give something greater than a "Perfect!" dude don't even try
		P_AddPlayerScore(player, score)
		player.wl4score = $+((score/10)/3)*10 -- Save our treasure a slice of our speed bonus
		player.kombi.bonuses = $ or {}
		table.insert(player.kombi.bonuses, {btype = bonus, bclock = 0})
	end
end)

kombi.L_FixedDecimal = kombi.L_FixedDecimal or function(str,maxdecimal)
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
end

local CREDIT_HEADER = 8
local CREDIT_NORMAL = 20
local CREDIT_CENTER = INT16_MAX

kombi.credits = {
	{'IHTKChars Credits', CREDIT_CENTER},
	{'', CREDIT_NORMAL},
	{'Programming', CREDIT_HEADER},
	{'"I Hate Those Koopalings"', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Open Assets', CREDIT_HEADER},
	{'"SP Moves Enjoyer"', CREDIT_NORMAL},
	{'"MotdSpork"', CREDIT_NORMAL},
	{'"aquaponiee"', CREDIT_NORMAL},
	{'"Sls64LGamingBro"', CREDIT_NORMAL},
	{'"Buggie"', CREDIT_NORMAL},
	{'"Golden Shine"', CREDIT_NORMAL},
	{'"Wumbo"', CREDIT_NORMAL},
	{'"Cobaltn\'t"', CREDIT_NORMAL},
	{'"Gomynola"', CREDIT_NORMAL},
	{'"Biff"', CREDIT_NORMAL},
	{'"romoney5"', CREDIT_NORMAL},
	{'Louis-Antoine "LJ Sonic" de Moulins', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Character Design', CREDIT_HEADER},
	{'"I Hate Those Koopalings"', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Game Credits', CREDIT_HEADER},
	{'SEGA - Sonic Adventure', CREDIT_NORMAL},
	{'SEGA - Sonic the Hedgehog 3', CREDIT_NORMAL},
	{'SEGA - Sonic the Hedgehog CD', CREDIT_NORMAL},
	{'Nintendo - Wario Land 4', CREDIT_NORMAL},
	{'Nintendo - Wario Land: Shake it!', CREDIT_NORMAL},
	{'Nintendo - Super Mario Sunshine', CREDIT_NORMAL},
	{'Nintendo - Super Metroid', CREDIT_NORMAL},
	{'Tour de Pizza - Pizza Tower', CREDIT_NORMAL},
	{'Capcom - Mega Man X', CREDIT_NORMAL},
	{'Nintendo - Donkey Kong Country', CREDIT_NORMAL},
	{'Nintendo - Super Mario World', CREDIT_NORMAL},
	{'Nintendo - Super Mario Galaxy', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Music and Sound FX', CREDIT_HEADER},
	{'Tour de Pizza - Pizza Tower', CREDIT_NORMAL},
	{'SEGA - Sonic Adventure', CREDIT_NORMAL},
	{'Nintendo - Wario Land 3', CREDIT_NORMAL},
	{'Nintendo - Wario Land 4', CREDIT_NORMAL},
	{'Nintendo - Super Mario World', CREDIT_NORMAL},
	{'Nintendo - Super Mario 64', CREDIT_NORMAL},
	{'Nintendo - Earthbound', CREDIT_NORMAL},
	{'VALVe - Half-Life', CREDIT_NORMAL},
	{'id Software - DOOM', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Level Design', CREDIT_HEADER},
	{'"Speedcore Tempest"', CREDIT_NORMAL},
	{'"Pyrodiac"', CREDIT_NORMAL},
	{'Art', CREDIT_HEADER},
	{'Sonic Team', CREDIT_NORMAL},
	{'"TehRealSalt"', CREDIT_NORMAL},
	{'"GameMaster12"', CREDIT_NORMAL},
	{'Yoichi Kotabe', CREDIT_NORMAL},
	{'John Duggan', CREDIT_NORMAL},
	{'Dhabih Eng', CREDIT_NORMAL},
	{'Chuck Jones', CREDIT_NORMAL},
	{'Shigefumi Hino', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Sonic Robo Blast 2 Credits', CREDIT_CENTER},
	{'', CREDIT_NORMAL},
	{'Game Design', CREDIT_HEADER},
	{'Sonic Team Junior', CREDIT_NORMAL},
	{'"SSNTails"', CREDIT_NORMAL},
	{'Johnny "Sonikku" Wallbank', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Programming', CREDIT_HEADER},
	{'"altaluna"', CREDIT_NORMAL},
	{'Alam "GBC" Arias', CREDIT_NORMAL},
	{'Logan "GBA" Arias', CREDIT_NORMAL},
	{'Zolton "Zippy_Zolton" Auburn', CREDIT_NORMAL},
	{'Colette "fickleheart" Bordelon', CREDIT_NORMAL},
	{'Andrew "orospakr" Clunis', CREDIT_NORMAL},
	{'Sally "TehRealSalt" Cochenour', CREDIT_NORMAL},
	{'Gregor "Oogaland" Dick', CREDIT_NORMAL},
	{'Callum Dickinson', CREDIT_NORMAL},
	{'Scott "Graue" Feeney', CREDIT_NORMAL},
	{'Victor "SteelT" Fuentes', CREDIT_NORMAL},
	{'Nathan "Jazz" Giroux', CREDIT_NORMAL},
	{'"Golden"', CREDIT_NORMAL},
	{'Vivian "toaster" Grannell', CREDIT_NORMAL},
	{'Julio "Chaos Zero 64" Guir', CREDIT_NORMAL},
	{'"Hanicef"', CREDIT_NORMAL},
	{'"Hannu_Hanhi"', CREDIT_NORMAL},
	{'"hazepastel"', CREDIT_NORMAL},
	{'Kepa "Nev3r" Iceta', CREDIT_NORMAL},
	{'Thomas "Shadow Hog" Igoe', CREDIT_NORMAL},
	{'Iestyn "Monster Iestyn" Jealous', CREDIT_NORMAL},
	{'"Kaito Sinclaire"', CREDIT_NORMAL},
	{'"Kalaron"', CREDIT_NORMAL},
	{'Ronald "Furyhunter" Kinard', CREDIT_NORMAL},
	{'"Lat\'"', CREDIT_NORMAL},
	{'"LZA"', CREDIT_NORMAL},
	{'Matthew "Shuffle" Marsalko', CREDIT_NORMAL},
	{'Steven "StroggOnMeth" McGranahan', CREDIT_NORMAL},
	{'"Morph"', CREDIT_NORMAL},
	{'Louis-Antoine "LJ Sonic" de Moulins', CREDIT_NORMAL},
	{'John "JTE" Muniz', CREDIT_NORMAL},
	{'Colin "Sonict" Pfaff', CREDIT_NORMAL},
	{'James "james" Robert Roman', CREDIT_NORMAL},
	{'Sean "Sryder13" Ryder', CREDIT_NORMAL},
	{'Ehab "Wolfy" Saeed', CREDIT_NORMAL},
	{'Tasos "tatokis" Sahanidis', CREDIT_NORMAL},
	{'Riku "Ors" Salminen', CREDIT_NORMAL},
	{'Jonas "MascaraSnake" Sauer', CREDIT_NORMAL},
	{'Wessel "sphere" Smit', CREDIT_NORMAL},
	{'"SSNTails"', CREDIT_NORMAL},
	{'"VelocitOni"', CREDIT_NORMAL},
	{'Ikaro "Tatsuru" Vinhas', CREDIT_NORMAL},
	{'Ben "Cue" Woodford', CREDIT_NORMAL},
	{'Lachlan "Lach" Wright', CREDIT_NORMAL},
	{'Marco "mazmazz" Zafra', CREDIT_NORMAL},
	{'"Zwip-Zwap Zapony"', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Art', CREDIT_HEADER},
	{'Victor "VAdaPEGA" Ara\x1fjo', CREDIT_NORMAL},
	{'"Arrietty"', CREDIT_NORMAL},
	{'Ryan "Blaze Hedgehog" Bloom', CREDIT_NORMAL},
	{'Graeme P. "SuperPhanto" Caldwell', CREDIT_NORMAL},
	{'"ChrispyPixels"', CREDIT_NORMAL},
	{'Paul "Boinciel" Clempson', CREDIT_NORMAL},
	{'Sally "TehRealSalt" Cochenour', CREDIT_NORMAL},
	{'"Dave Lite"', CREDIT_NORMAL},
	{'Desmond "Blade" DesJardins', CREDIT_NORMAL},
	{'Sherman "CoatRack" DesJardins', CREDIT_NORMAL},
	{'"DirkTheHusky"', CREDIT_NORMAL},
	{'Jesse "Jeck Jims" Emerick', CREDIT_NORMAL},
	{'"Fighter_Builder"', CREDIT_NORMAL},
	{'Buddy "KinkaJoy" Fischer', CREDIT_NORMAL},
	{'Vivian "toaster" Grannell', CREDIT_NORMAL},
	{'James "SwitchKaze" Hale', CREDIT_NORMAL},
	{'James "SeventhSentinel" Hall', CREDIT_NORMAL},
	{'Kepa "Nev3r" Iceta', CREDIT_NORMAL},
	{'Iestyn "Monster Iestyn" Jealous', CREDIT_NORMAL},
	{'William "GuyWithThePie" Kloppenberg', CREDIT_NORMAL},
	{'Alice "Alacroix" de Lemos', CREDIT_NORMAL},
	{'Logan "Hyperchaotix" McCloud', CREDIT_NORMAL},
	{'Alexander "DrTapeworm" Moench-Ford', CREDIT_NORMAL},
	{'Andrew "Senku Niola" Moran', CREDIT_NORMAL},
	{'"MotorRoach"', CREDIT_NORMAL},
	{'Phillip "TelosTurntable" Robinson', CREDIT_NORMAL},
	{'"Scizor300"', CREDIT_NORMAL},
	{'Wessel "sphere" Smit', CREDIT_NORMAL},
	{'David "Instant Sonic" Spencer Jr.', CREDIT_NORMAL},
	{'"SSNTails"', CREDIT_NORMAL},
	{'Daniel "Inazuma" Trinh', CREDIT_NORMAL},
	{'"VelocitOni"', CREDIT_NORMAL},
	{'Jarrett "JEV3" Voight', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Music and Sound Production', CREDIT_HEADER},
	{'Victor "VAdaPEGA" Ara\x1fjo', CREDIT_NORMAL},
	{'Malcolm "RedXVI" Brown', CREDIT_NORMAL},
	{'Dave "DemonTomatoDave" Bulmer', CREDIT_NORMAL},
	{'Paul "Boinciel" Clempson', CREDIT_NORMAL},
	{'"Cyan Helkaraxe"', CREDIT_NORMAL},
	{'Claire "clairebun" Ellis', CREDIT_NORMAL},
	{'James "SeventhSentinel" Hall', CREDIT_NORMAL},
	{'Kepa "Nev3r" Iceta', CREDIT_NORMAL},
	{'Iestyn "Monster Iestyn" Jealous', CREDIT_NORMAL},
	{'Jarel "Arrow" Jones', CREDIT_NORMAL},
	{'Alexander "DrTapeworm" Moench-Ford', CREDIT_NORMAL},
	{'Stefan "Stuf" Rimalia', CREDIT_NORMAL},
	{'Shane Mychal Sexton', CREDIT_NORMAL},
	{'Dave "Big Wave Dave" Spencer', CREDIT_NORMAL},
	{'David "instantSonic" Spencer', CREDIT_NORMAL},
	{'"SSNTails"', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Level Design', CREDIT_HEADER},
	{'Colette "fickleheart" Bordelon', CREDIT_NORMAL},
	{'Hank "FuriousFox" Brannock', CREDIT_NORMAL},
	{'Matthew "Fawfulfan" Chapman', CREDIT_NORMAL},
	{'Paul "Boinciel" Clempson', CREDIT_NORMAL},
	{'Sally "TehRealSalt" Cochenour', CREDIT_NORMAL},
	{'Desmond "Blade" DesJardins', CREDIT_NORMAL},
	{'Sherman "CoatRack" DesJardins', CREDIT_NORMAL},
	{'Ben "Mystic" Geyer', CREDIT_NORMAL},
	{'Nathan "Jazz" Giroux', CREDIT_NORMAL},
	{'Vivian "toaster" Grannell', CREDIT_NORMAL},
	{'James "SeventhSentinel" Hall', CREDIT_NORMAL},
	{'Kepa "Nev3r" Iceta', CREDIT_NORMAL},
	{'Thomas "Shadow Hog" Igoe', CREDIT_NORMAL},
	{'"Kaito Sinclaire"', CREDIT_NORMAL},
	{'Alexander "DrTapeworm" Moench-Ford', CREDIT_NORMAL},
	{'"Revan"', CREDIT_NORMAL},
	{'Anna "QueenDelta" Sandlin', CREDIT_NORMAL},
	{'Wessel "sphere" Smit', CREDIT_NORMAL},
	{'"SSNTails"', CREDIT_NORMAL},
	{'Rob Tisdell', CREDIT_NORMAL},
	{'"Torgo"', CREDIT_NORMAL},
	{'Jarrett "JEV3" Voight', CREDIT_NORMAL},
	{'Johnny "Sonikku" Wallbank', CREDIT_NORMAL},
	{'Marco "mazmazz" Zafra', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Boss Design', CREDIT_HEADER},
	{'Ben "Mystic" Geyer', CREDIT_NORMAL},
	{'Vivian "toaster" Grannell', CREDIT_NORMAL},
	{'Thomas "Shadow Hog" Igoe', CREDIT_NORMAL},
	{'John "JTE" Muniz', CREDIT_NORMAL},
	{'Samuel "Prime 2.0" Peters', CREDIT_NORMAL},
	{'"SSNTails"', CREDIT_NORMAL},
	{'Johnny "Sonikku" Wallbank', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Testing', CREDIT_HEADER},
	{'Discord Community Testers', CREDIT_NORMAL},
	{'Hank "FuriousFox" Brannock', CREDIT_NORMAL},
	{'Cody "Playah" Koester', CREDIT_NORMAL},
	{'Skye "OmegaVelocity" Meredith', CREDIT_NORMAL},
	{'Stephen "HEDGESMFG" Moellering', CREDIT_NORMAL},
	{'Rosalie "ST218" Molina', CREDIT_NORMAL},
	{'Samuel "Prime 2.0" Peters', CREDIT_NORMAL},
	{'Colin "Sonict" Pfaff', CREDIT_NORMAL},
	{'Bill "Tets" Reed', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Special Thanks', CREDIT_HEADER},
	{'id Software', CREDIT_NORMAL},
	{'Doom Legacy Project', CREDIT_NORMAL},
	{'FreeDoom Project', CREDIT_NORMAL},
	{'Kart Krew', CREDIT_NORMAL},
	{'Alex "MistaED" Fuller', CREDIT_NORMAL},
	{'Howard Drossin', CREDIT_NORMAL},
	{'Pascal "CodeImp" vd Heiden', CREDIT_NORMAL},
	{'Randi Heit (<!>)', CREDIT_NORMAL},
	{'Simon "sirjuddington" Judd', CREDIT_NORMAL},
	{'SRB2 Community Contributors', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Produced By', CREDIT_HEADER},
	{'Sonic Team Junior', CREDIT_NORMAL},
	{'', CREDIT_NORMAL},
	{'Published By', CREDIT_HEADER},
	{'A 28K dialup modem', CREDIT_NORMAL},
}