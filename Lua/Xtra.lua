local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end

skincolors[SKINCOLOR_SUPER_COBALT1] = {
	name = "Super Cobalt 1",
	ramp = {0,0,0,0,144,144,145,146,147,148,151,153,156,157,157,157},
	invcolor = SKINCOLOR_ORANGE,
	invshade = 9,
	chatcolor = V_BLUEMAP,
	accessible = false
}
skincolors[SKINCOLOR_SUPER_COBALT2] = {
	name = "Super Cobalt 2",
	ramp = {0,0,144,145,147,148,149,150,152,154,156,157,157,158,158,158},
	invcolor = SKINCOLOR_ORANGE,
	invshade = 9,
	chatcolor = V_BLUEMAP,
	accessible = false
}
skincolors[SKINCOLOR_SUPER_COBALT3] = {
	name = "Super Cobalt 3",
	ramp = {144,145,146,147,148,149,150,151,152,153,154,155,156,157,158,159},
	invcolor = SKINCOLOR_ORANGE,
	invshade = 9,
	chatcolor = V_BLUEMAP,
	accessible = false
}
skincolors[SKINCOLOR_SUPER_COBALT4] = {
	name = "Super Cobalt 4",
	ramp = {146,147,148,149,150,151,152,153,154,155,156,157,158,159,253,254},
	invcolor = SKINCOLOR_ORANGE,
	invshade = 9,
	chatcolor = V_BLUEMAP,
	accessible = false
}
skincolors[SKINCOLOR_SUPER_COBALT5] = {
	name = "Super Cobalt 5",
	ramp = {147,148,149,150,152,153,154,155,156,157,158,159,253,253,254,254},
	invcolor = SKINCOLOR_ORANGE,
	invshade = 9,
	chatcolor = V_BLUEMAP,
	accessible = false
}
skincolors[SKINCOLOR_COBALTSUPER] = {
	name = "CobaltSuper",
	ramp = {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
	invcolor = SKINCOLOR_SANDY,
	invshade = 6,
	chatcolor = V_BLUEMAP,
	accessible = false
}
skincolors[SKINCOLOR_KOMBIAKAI] = {
	name = "Akai",
	ramp = {48,217,218,51,53,55,56,58,37,38,40,41,42,43,44,45},
	invcolor = SKINCOLOR_GREEN,
	invshade = 6,
	chatcolor = V_REDMAP,
	accessible = true
}
skincolors[SKINCOLOR_KOMBIBLACKSMITH] = {
	name = "Blacksmith",
	ramp = {49,51,52,54,56,59,59,60,41,42,43,44,44,45,45,71},
	invcolor = SKINCOLOR_GREEN,
	invshade = 6,
	chatcolor = V_REDMAP,
	accessible = true
}

skincolors[SKINCOLOR_KOMBI_CUSTOM_LIFEWHITE] = {
	name = "Lives Palette - White",
	ramp = {0,0,0,0,0,0,0,0,2,6,11,15,19,23,27,31},
	accessible = false
}

skincolors[SKINCOLOR_KOMBI_CUSTOM_LIFERED] = {
	name = "Lives Palette - Red",
	ramp = {35,35,35,35,35,35,35,35,36,38,40,42,44,71,47,31},
	accessible = false
}

skincolors[SKINCOLOR_KOMBI_CUSTOM_LIFES1CD] = {
	name = "Lives Palette - Sonic 1/Sonic CD",
	ramp = {73,73,73,73,73,73,73,73,74,75,76,77,78,79,239,31},
	accessible = false
}

skincolors[SKINCOLOR_KOMBI_CUSTOM_LIFES3] = {
	name = "Lives Palette - Sonic 3",
	ramp = {0,0,0,80,82,83,72,73,73,74,75,91,92,18,19,137},
	accessible = false
}

skincolors[SKINCOLOR_KOMBI_CUSTOM_SPINBALLDISP1] = {
	name = "Spinball Display - Red to Yellow",
	ramp = {55,55,55,53,53,53,74,74,74,73,73,73,0,0,0,0},
	accessible = false
}

mobjinfo[MT_SAEXPL] = {
spawnstate = S_THOK,
deathsound = sfx_yusfxz,
flags = MF_NOCLIP|MF_NOCLIPHEIGHT|MF_NOCLIPTHING|MF_NOBLOCKMAP|MF_SCENERY|MF_NOGRAVITY
}

states[S_KOMBITRICK] = {
	sprite = SPR_PLAY,
	frame = SPR2_TAUN,
	tics = 6,
	var1 = 0,
	var2 = 0,
	nextstate = S_PLAY_FALL
}
local kombiS3KDontFuckingUseThese = {
	[SKINCOLOR_KOMBI_CUSTOM_LIFEWHITE] = true,
	[SKINCOLOR_KOMBI_CUSTOM_LIFERED] = true,
	[SKINCOLOR_KOMBI_CUSTOM_LIFES1CD] = true,
	[SKINCOLOR_KOMBI_CUSTOM_LIFES3] = true,
	[SKINCOLOR_KOMBI_CUSTOM_SPINBALLDISP1] = true,
}
addHook("MobjSpawn", function(mobj)
	repeat
		mobj.color = P_RandomRange(0,172)
	until not kombiS3KDontFuckingUseThese[mobj.color]
end, MT_BALLOON)

-- Encompasses the intro... #PEAK!
-- we can use KeyDown hooks to override when the player presses a button and switch immediately to the title screen, just gotta make the intro a thing first
-- we can also do the same for the "PRESS START" text... i hope
-- TODO: THE ABOVE.
local elapsed = 0
local kombiwl4scene = 1
local kombiwhichgame = "wl4"
local introtracks = {
	["_title"] = true,
	["_wl4ti"] = true,
	["wl4int"] = true,
	["_wl3ti"] = true,
	["wl3int"] = true,
}
/*
if not srb2p then -- This isn't Wario Land 4-coded... BLOCKED!
	rawset(_G, "cv_kombiwl4titlescreen", CV_RegisterVar({ -- I'm the old SRB2! I want normal title screens!
	name = "k_wl4title",
	defaultvalue = "On",
	flags = CV_SAVE|CV_SHOWMODIF|CV_NETVAR,
	PossibleValue = {On = 1, Off = 0},
	}))
	if menuactive == true then
		kombiwl4scene = 0
	end
	hud.add(function(v, player)
		if not cv_kombiwl4titlescreen.value then return end
		elapsed = $ + 1
		v.drawFill() -- background. TODO: Make sure that we really want to hardcode this to always be black.
		local gameScenes = {
			wl4 = {
				[0] = function() -- Scene 0: Title Screen Animation
					local bglayer1 = v.cachePatch("WL4TIBG1")
					-- Background Layers
					v.draw(-128, -26, bglayer1)
					v.draw((elapsed / 8) % 512, 0, bglayer1)
					v.draw(((elapsed / 8) % 512) - 512, 0, bglayer1)
					v.draw((elapsed / 4) % 512, 46, v.cachePatch("WL4TIBG2"))
					v.draw(((elapsed / 4) % 512) - 512, 46, v.cachePatch("WL4TIBG2"))
					-- Foreground Layer
					local bglayer3 = v.cachePatch("WL4TIBG3")
					v.draw(((elapsed * 5) % 256) + 128, 130, bglayer3)
					v.draw(((elapsed * 5) % 256) - 128, 130, bglayer3)
					v.draw(((elapsed * 5) % 256) - 384, 130, bglayer3)
					-- Car and Wheels
					v.draw(262, 145, v.getSpritePatch(SPR_WARIOLANDWHEEL, A, 0, FixedAngle(elapsed * 12 * FRACUNIT)), 0)
					v.draw(180, 112, v.cachePatch("WL4TCAR"))
					v.draw(208, 145, v.getSpritePatch(SPR_WARIOLANDWHEEL, A, 0, FixedAngle(elapsed * 12 * FRACUNIT)), 0)
					-- Title Card Animation
					local titleOpacity = (-elapsed / 10) + 34
					if titleOpacity <= 0 then
						v.draw(0, 0, v.cachePatch("WL4TITLE"), min(max(2 ^ (((-elapsed / 10) + 40) + 15), 65536), 589824))
					elseif (-elapsed / 10) + 40 <= 0 then
						v.draw(0, 0, v.cachePatch("WL4TITLE"))
					end
				end,
				[1] = function() -- Scene 1: Nintendo Presents...
					local stretch = ease.outback(FixedDiv(min(elapsed-TICRATE/2, 14), 14), 0, FRACUNIT)
					local alphalevel = max(min((elapsed-TICRATE*5/2 or 0)/2, 10), 0)
					if alphalevel == 10 then
						return true
					end
					local logo = v.cachePatch("WL4NINTENDO")
					v.drawStretched(160*FRACUNIT, 100*FRACUNIT, max(FixedDiv(FRACUNIT, max(stretch,1)), FixedDiv(1, logo.height)), max(stretch, 1), logo, alphalevel<<V_ALPHASHIFT)
					if elapsed-TICRATE/2 >= TICRATE then
						alphalevel = $+10-min((elapsed-TICRATE or 0)/4, 10)
						if alphalevel == 10 then
							return
						end
						v.draw(160, 121, v.cachePatch("WL4NPRESENTS"), alphalevel<<V_ALPHASHIFT)
					end
				end,
				[2] = function() -- Scene 2: Somewhere in a back alley...
					local ypos = min(max((elapsed/2)-30, 0), 53)
					if elapsed == 136+TICRATE then
						return true
					end
					local alphalevel = 10-max(min((elapsed or 0)/3, 10), 0)
					if alphalevel == 10 then
						return
					end
					v.draw(160, -ypos, v.cachePatch("WL4INTRO1"), alphalevel<<V_ALPHASHIFT)
				end,
				[3] = function() -- Scene 3: In comes Wario.
					local doorbust = TICRATE*3/2
					if elapsed == doorbust then
						v.draw(160, 100, v.cachePatch("WL4SC3WARIO1"))
					elseif elapsed == doorbust+1 then
						v.draw(160, 100, v.cachePatch("WL4SC3WARIO2"))
					elseif elapsed > doorbust then
						v.draw(160, 100, v.cachePatch("WL4SC3WARIO3"))
						if elapsed == doorbust+TICRATE*2 then
							return true
						end
					end
				end,
				[4] = function() -- Scene 4: Wario gets into his car. Cue music.
					local xpos = (elapsed/2)-30
					if xpos > 106 then
						xpos = 106 + (xpos-106)/2
					end
					xpos = max(xpos, 0)
					local ypos = 130
					local carbodyoffset = 0
					local alphalevel = 10-max(min((elapsed or 0)/6, 10), 0)
					local carstartsat = TICRATE*13/3
					local carstarttime = TICRATE*4/3
					if alphalevel == 10 then
						return
					end
					local garagedooropening = 64
					local prefix = 1
					local openingdivisor = 8
					-- car SHOULD start by the time 4 rows of white come into view. reflect that here.
					if elapsed-(242-openingdivisor*4) >= carstartsat then
						garagedooropening = $-(elapsed-(242-openingdivisor*4)-carstartsat or 0)/8
						if garagedooropening <= 38 then
							return true
						elseif garagedooropening == 45 then
							S_ChangeMusic("_wl4ti", true)
							prefix = 4
						elseif garagedooropening <= 55 then
							prefix = 4
						elseif garagedooropening <= 60 then
							prefix = 3
						elseif garagedooropening <= 62 then
							prefix = 2
						end
					end
					if elapsed-242 >= carstartsat then
						if elapsed-242-carstartsat >= carstarttime then
							carbodyoffset = FixedInt(sin(FixedAngle(elapsed*FRACUNIT*32))*3) -- TICRATE*32 Hz, 3 Amp
						else
							carbodyoffset = FixedInt(sin(FixedAngle(elapsed*FRACUNIT*64))*5) -- TICRATE*64 Hz, 5 Amp
						end
					end
					v.drawFill(160-xpos, ypos-40, 303, 64, 0)
					v.drawFill(160-xpos, ypos-40, 303, garagedooropening, 31)
					v.draw(311-xpos, ypos, v.cachePatch("WL4INTRO3-" .. prefix .. "1"), alphalevel<<V_ALPHASHIFT)
					v.draw(366-xpos, ypos-40+carbodyoffset, v.cachePatch("WL4INTRO3-" .. prefix .. "2"), alphalevel<<V_ALPHASHIFT)
				end,
				[5] = function() -- Scene 4: Wario speeds down the street.
					-- the car flashes the screen at frame 19@60FPS, fades by frame 25.
					-- Wario's car takes 60@60FPS to stop moving.
					local xpos = ease.outsine(FixedDiv(min(elapsed, TICRATE), TICRATE), 0, 160)
					local caroffset = FixedInt(sin(FixedAngle(elapsed*FRACUNIT*32))*2) -- TICRATE*32 Hz, 2 Amp
					v.draw(160, 100, v.cachePatch("WL4INTROROAD" .. ((elapsed/2)%6)+1))
					v.draw((xpos-46)+caroffset, 119, v.cachePatch("WL4INTROCARSHADOW"))
					v.draw(xpos, 100+caroffset, v.cachePatch("WL4INTROCAR"))
					if elapsed == TICRATE*16/2 then
						return true
					end
					if elapsed >= 11 then
						local alphalevel = ease.linear(FixedDiv(min(max(elapsed-11,0), 8), 8), 0, 10)
						if alphalevel == 10 then
							return
						end
						v.drawScaled(0, 0, FRACUNIT*999, v.cachePatch("KOMBIFLASH"), (alphalevel<<V_ALPHASHIFT)|V_SNAPTOTOP|V_SNAPTOLEFT)
					end
				end,
				[6] = function() -- Scene 5: Cat walks along the street, Wario almost runs it over.
					-- archway and city scroll a total of 8px.
					local alphalevel = 10-min(max((elapsed/6), 0), 10)
					if alphalevel == 10 then
						return
					end
					local ypos = min(max(elapsed-48, 0)/6,8)
					local wariospeedsbyat = TICRATE*2
					local carposition
					local carscale
					local brightness
					local carelapsed = elapsed-84-wariospeedsbyat
					if carelapsed <= TICRATE then
						carposition = ease.linear(FixedDiv(min(max(carelapsed,0), TICRATE), TICRATE), 200, 132)
						--print(carposition,carelapsed)
						carscale = ease.linear(FixedDiv(min(max(carelapsed,0), TICRATE), TICRATE), FRACUNIT*7/2, FRACUNIT/8)
						brightness = ease.linear(FixedDiv(min(max(carelapsed,0), TICRATE), TICRATE), 4, 0)
					else
						carposition = ease.linear(FixedDiv(min(max(carelapsed-TICRATE,0), TICRATE), TICRATE), 132, 145)
						carscale = ease.linear(FixedDiv(min(max(carelapsed-TICRATE,0), TICRATE), TICRATE), FRACUNIT/8, FRACUNIT/8)
						brightness = 0
					end
					v.draw(160, 100+ypos, v.cachePatch("WL4INTRO5CITY"), alphalevel<<V_ALPHASHIFT)
					if carelapsed > TICRATE then
						v.drawScaled(162*FRACUNIT, carposition*FRACUNIT, carscale, v.cachePatch("WL4INTROCARBACK0"))
					end
					v.draw(160, 100-ypos, v.cachePatch("WL4INTRO5ARCHWAY"), alphalevel<<V_ALPHASHIFT)
					if carelapsed >= 0 and carelapsed <= TICRATE then
						v.drawScaled(162*FRACUNIT, carposition*FRACUNIT, carscale, v.cachePatch("WL4INTROCARBACK" .. brightness))
					end
					if carelapsed >= (TICRATE*7/8)+80+TICRATE then
						return true
					end
					if carelapsed >= TICRATE*7/8 then
						local alphalevel = ease.linear(FixedDiv(min(max((carelapsed-TICRATE*7/8)/8,0), 8), 8), 0, 10)
						if alphalevel == 10 then
							return
						end
						v.drawScaled(0, 0, FRACUNIT*999, v.cachePatch("KOMBIFLASH"), (alphalevel<<V_ALPHASHIFT)|V_SNAPTOTOP|V_SNAPTOLEFT)
					end
				end,
			},
		}

		local scenes = gameScenes[kombiwhichgame] or gameScenes["wl4"]
		if not scenes[kombiwl4scene] or type(scenes[kombiwl4scene]) != "function" then
			kombiwl4scene = 0 -- Skip to Scene 0! (Title Screen)
			return
		end
		if scenes[kombiwl4scene]() then
			kombiwl4scene = $+1
			elapsed = 0
		end
		kombidrawwl4font(v, "Press ENTER to skip...", 0, 0, 0)
	end, "title")
end

addHook("MusicChange", function(oldname, newname, mflags, looping, position, prefadems, fadeinms)
	if newname == "_title" then
		if kombiwl4scene > 0 then
			return "_wl4in", 0, true
		else
			return "_wl4ti"
		end
	end
end)

local validkeys = {
	["enter"] = true,
	["space"] = true
}

addHook("KeyDown", function(key)
	if kombiwl4scene != 0 and cv_kombiwl4titlescreen.value then
		if introtracks[currentlyplaying] then
			if key.name == "TILDE" then return end
			if not validkeys[key.name] then return true end
			S_ChangeMusic("_wl4ti", true)
			kombiwl4scene = 0
			return true
		end
	end
	if kombiwl4scene == 0 and cv_kombiwl4titlescreen.value and not menuactive and key.repeated then return true end
end)
*/
if not solchars then
	rawset(_G, "solchars", {})
end
solchars["kombi"] = {SKINCOLOR_SUPERGOLD1, 2}

local function WarioYahoo(player)
	S_StartSound(player, P_RandomRange(sfx_waow0,sfx_waow17))
end

local function K_RingCollect(ring, toucher)
	if toucher and toucher.valid
	and kombi.getGameID(toucher.player.realmo.skin) then
		if not P_CanPickupItem(toucher.player, false) and not (ring.flags2 & MF2_NIGHTSPULL) then return end
		S_StartSound(toucher, sfx_saring)
		P_SpawnMobj(ring.x, ring.y, ring.z, MT_SPARK)
		P_GivePlayerRings(toucher.player, 1)
		if (ring.type != MT_FLINGRING and ring.type != MT_FLINGCOIN) then
			if (maptol & TOL_NIGHTS) then
				P_DoNightsScore(toucher.player)
			else
				toucher.player.wl4score = $+10
			end
		end
		P_RemoveMobj(ring)
	end
end

addHook("TouchSpecial", K_RingCollect, MT_RING)
addHook("TouchSpecial", K_RingCollect, MT_FLINGRING)
addHook("TouchSpecial", K_RingCollect, MT_COIN)
addHook("TouchSpecial", K_RingCollect, MT_FLINGCOIN)

local function setTwirlStatus(player, hForce, vForce, springAngle)
	local shouldFlip
	if vForce < 0 then
		vForce = $ * -1
		shouldFlip = true
	end
	local launchpitch = R_PointToAngle2(0, 0, hForce, vForce)
	local pitch	   = ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, cos(springAngle)), vForce)
	local roll		= ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, sin(springAngle)), vForce)

	local fixedangle = AngleFixed(launchpitch)
	if K_GetSetting(player, "cdTwirl") == 2 
	  or (K_GetSetting(player, "cdTwirl")
		 and ((fixedangle > 30 * FRACUNIT and fixedangle < 120 * FRACUNIT)
		   or (fixedangle > 210 * FRACUNIT and fixedangle < 300 * FRACUNIT))
	  )
	then
		player.kombispringtwirl = true
	else
		player.kombispringtwirl = nil
	end

	if K_GetSetting(player, "sa1SpringBehavior") then
		player.kombi.springpitch = pitch
		player.kombi.springroll  = roll
		if shouldFlip then player.kombi.springpitch = $ + ANGLE_180 end
	end
end

addHook("TouchSpecial", function(special, toucher)
	local player = toucher.player
	if not player then error("Mobj attempted to touch a NiGHTS Bumper??? wtf") end
	if (player.bumpertime > (TICRATE/2)-5) or (player.powers[pw_carry] == CR_NIGHTSMODE) then return end
	local fa
	local xspeed
	local yspeed
	local speed = FixedMul(FixedDiv(special.info.speed*FRACUNIT,75*FRACUNIT), FixedSqrt(FixedMul(toucher.scale,special.scale)));
	if (special.threshold > 0) then
		fa = (FixedAngle(((special.threshold*30)-1)*FRACUNIT));
	else
		fa = 0;
	end
	xspeed = FixedMul(cos(fa), speed)
	yspeed = FixedMul(sin(fa), speed)
	player.kombi.forcespring = TICRATE
	setTwirlStatus(player, xspeed, yspeed, special.angle)
end, MT_NIGHTSBUMPER)

addHook("MobjSpawn", function(mo)
	mo.renderflags = RF_FULLBRIGHT|RF_NOCOLORMAPS
	mo.fuse,mo.tics = 25,40
	mo.sprite = SPR_SAEX
	mo.frame = A|FF_TRANS30
	mo.blendmode = AST_ADD
	mo.dispoffset = 99
end, MT_SAEXPL)

addHook("PlayerSpawn", function(player)
	player.alreadyextended = false
end)

-- Voice lines that play when you press TOSSFLAG as Kombi
rawset(_G, "kombiidletalks", {
	["track vsboss"] = sfx_sidbo2,
	["track vsalt"] = sfx_sidbo2,
	["track vsfang"] = sfx_sidbo3,
	["track vsmetl"] = sfx_sidbo1,
	["track vsbrak"] = sfx_sidun1,
	["track hurryu"] = sfx_sidwv2,

	["level greenflower zone 1"] = sfx_sidwv1,
	["level greenflower zone 2"] = sfx_sidec2,
	["level techno hill zone 1"] = sfx_sidss5,
	["level techno hill zone 2"] = sfx_sidtp0,
	["level deep sea zone 1"] = sfx_sidlw1,
	["level deep sea zone 2"] = sfx_sidlw2,
	["level castle eggman zone 1"] = sfx_sidss4,
	["level castle eggman zone 2"] = sfx_sidsh2,
	["level arid canyon zone 1"] = sfx_sidic3,
	["level arid canyon zone 2"] = sfx_sidsh3,
	["level red volcano zone 1"] = sfx_sidrm1,
	["level egg rock zone 1"] = sfx_sidfe1,
	["level egg rock zone 2"] = sfx_sidfe2,
	["level black core zone 1"] = sfx_sidsh1,
	["level frozen hillside zone"] = sfx_sidic1,
	["level forest fortress zone"] = sfx_sidun4,

	["station square"] = {
		mapnum = 3,
		ss97 = sfx_sidss1,
		mrun = sfx_sidmr1,
	},

	["windy valley zone"] = {
		wind = sfx_sidwv1,
		toda = sfx_sidwv2,
		tair = sfx_sidwv3,
	},

	["pipe towers zone"] = {
		mario1 = sfx_sidwv3,
		mario2 = sfx_sidss3,
	},

	["kori's cafe zone"] = {
		carcde = sfx_sidco1,
		ccafe = sfx_sidcg2,
		cdisco = sfx_sidic3,
		coutsi = sfx_sidic2,
		ccafeo = sfx_sidcg2,
		cnull = sfx_sidlw2,
	},

	["final demo zone"] = {
		default = sfx_sidss5,
		fdemo1 = sfx_sidwv1,
		fdemo2 = sfx_sidec2,
		fdemo3 = sfx_sidss5,
		thzalt = sfx_sidtp0,
		fdemo5 = sfx_sidss4,
		fdemo6 = sfx_sidsh2,
		fdemo7 = sfx_sidlw2,
		fdemob = sfx_sidbo2,
	},

	["emerald coast"] = {
		ecoa = sfx_sidec1,
	},

	["windy valley"] = {
		wiva = sfx_sidwv1,
		wv2 = sfx_sidwv2,
	},

	["casinopolis"] = {
		icap = sfx_sidco1,
	},

	["ice cap"] = {
		icap = sfx_sidic1,
	},

	["twinkle park"] = {
		twik = sfx_sidtp2,
		tp0 = sfx_sidtp0,
	},

	["speed highway"] = {
		sphg = sfx_sidsh1,
		sh2 = sfx_sidsh3,
		sphi = sfx_sidsh1,
		down = sfx_sidsh2,
		dawn = sfx_sidsh3,
	},

	["red mountain"] = {
		rmou = sfx_sidrm1,
		rmo2 = sfx_sidrm2,
	},

	["sky deck"] = {
		sdec = sfx_sidsd1,
	},

	["lost world"] = {
		lwor = sfx_sidlw1,
		lwo2 = sfx_sidlw1,
	},

	["final egg"] = {
		fegg = sfx_sidfe2,
		fbos = sfx_sidbo4,
	},

	["aether's castle"] = sfx_sidwv3,

	["mindscape"] = {
		mindsc   = sfx_sidcg3,
		mndult   = sfx_sidsup,
		phase1   = sfx_sidbo1,
		ps1ult   = sfx_sidsup,
		phase2   = sfx_sidbo2,
		cbacc	= sfx_kbossw,
		colaps   = sfx_sidbo4,
		und3	 = sfx_sidsup,
		ps3ult   = sfx_sidsup,
	},
})

-- Combined audio/config table for Kombi (sfx + music replacements)
kombi.mapaudios = {
	-- Global music replacements (track -> replacement)
	["vsboss"] = "SA1VEM",
	["vsalt"] = "SA1VEM", 
	["vsfang"] = "SA1VCH",
	["vsmetl"] = "SA1SD2",
	["vsbrak"] = "SA1VEV",
	["gfz1"] = "SA1EC1",
	["gfz2"] = "SA1EC2",
	["thz1"] = "SA1TP1",
	["thz2"] = "SA1CO2",
	["dsz1"] = "SA1LW1",
	["dsz2"] = "SA1LW2",
	["cez1"] = "SA1CO3",
	["cez2"] = "SA1CO2",
	["rvz1"] = "SA1RM1",
	["rvz2"] = "SA1RM2",
	["rvzalt"] = "SA1RM2",
	["erz1"] = "SA1FE1",
	["erz2"] = "SA1FE2",
	["bcz1"] = "SA1SD1",
	["disco"] = "SA1TOE",
	["atz"] = "SA1IC2",
	["ccz"] = "SA1SH3",
	["dhz"] = "SA1WV1",
	["_conti"] = "SA1WYC",
	["thorndyke mansion"] = "SA1SS0",
	["infernal cavern zone"] = "SA1RM2", 
	["940 station x"] = "SA1SS0",
	["161 beach coast"] = "SA1EC2",
	["greenflower city"] = "SA1SS0",
	["mystic ruins"] = "SA1MR0",
	["timeless village"] = "SA1MR0",
	
	-- Global SFX (level -> sfx)
	["greenflower zone 1"] = sfx_sidwv1,
	["greenflower zone 2"] = sfx_sidec2,
	["techno hill zone 1"] = sfx_sidss5,
	["techno hill zone 2"] = sfx_sidtp0,
	["deep sea zone 1"] = sfx_sidlw1,
	["deep sea zone 2"] = sfx_sidlw2,
	["castle eggman zone 1"] = sfx_sidss4,
	["castle eggman zone 2"] = sfx_sidsh2,
	["arid canyon zone 1"] = sfx_sidic3,
	["arid canyon zone 2"] = sfx_sidsh3,
	["red volcano zone 1"] = sfx_sidrm1,
	["egg rock zone 1"] = sfx_sidfe1,
	["egg rock zone 2"] = sfx_sidfe2,
	["black core zone 1"] = sfx_sidsh1,
	["frozen hillside zone"] = sfx_sidic1,
	["forest fortress zone"] = sfx_sidun4,
	["aether's castle"] = sfx_sidwv3,
	
	-- Per-map overrides (mapname -> {track -> {sfx, replace}})
	["station square"] = {
		mapnum = 3,
		default = { sfx = sfx_sidss1, replace = "SA1SS0" },
		ss97 = { sfx = sfx_sidss1, replace = "SA1SS0" },
		mrun = { sfx = sfx_sidmr1, replace = "SA1MR0" },
	},
	["windy valley zone"] = {
		wind = { sfx = sfx_sidwv1, replace = "SA1WV1" },
		toda = { sfx = sfx_sidwv2, replace = "SA1WV2" },
		tair = { sfx = sfx_sidwv3, replace = "SA1WV3" },
	},
	["pipe towers zone"] = {
		mario1 = { sfx = sfx_sidwv3 },
		mario2 = { sfx = sfx_sidss3 },
	},
	["kori's cafe zone"] = {
		carcde = { sfx = sfx_sidco1 },
		ccafe = { sfx = sfx_sidcg2 },
		cdisco = { sfx = sfx_sidic3 },
		coutsi = { sfx = sfx_sidic2 },
		ccafeo = { sfx = sfx_sidcg2 },
		cnull = { sfx = sfx_sidlw2 },
	},
	["final demo zone"] = {
		default = { sfx = sfx_sidss5 },
		fdemo1 = { sfx = sfx_sidwv1, replace = "SA1EC1" },
		fdemo2 = { sfx = sfx_sidec2, replace = "SA1EC2" },
		fdemo3 = { sfx = sfx_sidss5, replace = "SA1TP1" },
		thzalt = { sfx = sfx_sidtp0, replace = "SA1CO2" },
		fdemo5 = { sfx = sfx_sidss4, replace = "SA1CO3" },
		fdemo6 = { sfx = sfx_sidsh2, replace = "SA1CO2" },
		fdemo7 = { sfx = sfx_sidlw2, replace = "SA1RM2" },
		fdemob = { sfx = sfx_sidbo2, replace = "SA1VEM" },
	},
	["emerald coast"] = {
		ecoa = { sfx = sfx_sidec1 },
	},
	["emerald coast 1"] = {
		default = { replace = "SA1EC1", sfx = sfx_sidec1 },
	},
	["neo emerald coast 1"] = {
		default = { replace = "SA1EC1", sfx = sfx_sidec1 },
	},
	["neo emerald coast 2"] = {
		default = { replace = "SA1EC2", sfx = sfx_sidec2 },
	},
	["windy valley"] = {
		wiva = { sfx = sfx_sidwv1 },
		wv2  = { sfx = sfx_sidwv2 },
	},
	["casinopolis"] = {
		icap = { sfx = sfx_sidco1 },
	},
	["ice cap"] = {
		icap = { sfx = sfx_sidic1 },
	},
	["twinkle park"] = {
		twik = { sfx = sfx_sidtp2 },
		tp0  = { sfx = sfx_sidtp0 },
	},
	["speed highway"] = {
		sphg = { sfx = sfx_sidsh1 },
		sh2  = { sfx = sfx_sidsh3 },
		sphi = { sfx = sfx_sidsh1 },
		down = { sfx = sfx_sidsh2 },
		dawn = { sfx = sfx_sidsh3 },
	},
	["red mountain"] = {
		rmou = { sfx = sfx_sidrm1 },
		rmo2 = { sfx = sfx_sidrm2 },
	},
	["sky deck"] = {
		sdec = { sfx = sfx_sidsd1 },
	},
	["lost world"] = {
		lwor = { sfx = sfx_sidlw1 },
		lwo2 = { sfx = sfx_sidlw1 },
	},
	["final egg"] = {
		fegg = { sfx = sfx_sidfe2 },
		fbos = { sfx = sfx_sidbo4 },
	},
	["mindscape"] = {
		mindsc = { sfx = sfx_sidcg3 },
		mndult = { sfx = sfx_sidsup },
		phase1 = { sfx = sfx_sidbo1, replace = "SA1VEM" },
		ps1ult = { sfx = sfx_sidsup },
		phase2 = { sfx = sfx_sidbo2 },
		cbacc  = { sfx = sfx_kbossw },
		colaps = { sfx = sfx_sidbo4 },
		und3   = { sfx = sfx_sidsup },
		ps3ult = { sfx = sfx_sidsup },
	},
	["looping meadow zone"] = {
		dhz = { replace = "SA1MR0", sfx = sfx_sidcg3 },
	},
	["disco city zone"] = {
		disco  = { sfx = sfx_sidsh2 },
		mp_for = { replace = "SA1MR0", sfx = sfx_sidcg3 },
		apz1   = { replace = "SA1SS0", sfx = sfx_sidec2 },
	},
	["social valley zone"] = {
		svz = { replace = "SA1SS0", sfx = sfx_sidec2 },
	},
}

-- Simple lookup function
rawset(_G, "K_GetIdleField", function(mapname, track, mapnum, field)
	if not (field == "sfx" or field == "music") then
		error("K_GetIdleField: field must be 'sfx' or 'music'")
	end

	if cv_kombimaptitle.value == 1 then
		print("Searching for field '" .. field .. "' for map '" .. tostring(mapname) .. "', track '" .. tostring(track) .. "', mapnum " .. tostring(mapnum))
	end

	-- 1. Check map-specific overrides first (highest priority)
	local mapdata = kombi.mapaudios[mapname]
	if type(mapdata) == "table" then
		-- Check mapnum restriction if present
		if not mapdata.mapnum or mapdata.mapnum == mapnum then
			local trackdata = track and mapdata[track] or mapdata.default
			if trackdata then
				local value = trackdata[field == "music" and "replace" or field]
				if value ~= nil then
					if cv_kombimaptitle.value == 1 then
						print("Found map override for '" .. mapname .. "' => " .. tostring(value))
					end
					return value
				end
			end
		end
	end

	-- 2. Check global music replacements (strings in the main table)
	if field == "music" and track then
		local music = kombi.mapaudios[track]
		if type(music) == "string" then
			if cv_kombimaptitle.value == 1 then
				print("Found track '" .. track .. "' => " .. tostring(music))
			end
			return music
		end
	end

	-- 3. Check global SFX (sfx objects in the main table)
	if field == "sfx" then
		local sfx = kombi.mapaudios[mapname]
		if type(sfx) == "number" then
			if cv_kombimaptitle.value == 1 then
				print("Found map '" .. mapname .. "' => " .. tostring(sfx))
			end
			return sfx
		end
	end

	-- 4. Return defaults
	if field == "sfx" then
		if cv_kombimaptitle.value == 1 then
			print("No sfx found; returning default sfx_sidgen")
		end
		return sfx_sidgen
	else
		if cv_kombimaptitle.value == 1 then
			print("No music found; returning nil")
		end
		return nil
	end
end)

local function stripColorTags(text)
	return text:gsub("[%z\128-\143]", "")
end

local REGEN_RATE = FixedDiv(FRACUNIT, FRACUNIT * 100) -- Fraction of MaxHealth regenerated per second
local REGEN_STEP = TICRATE -- Regeneration interval in tics

--------------------------------------------------------------------------------
-- Function to handle health regeneration for players
local function handleHealthRegen(player)
	if not player.rblxhp or player.rblxhp < 1 then return end
	if leveltime % REGEN_STEP == 0 then
		player.rblxhp = $ + ((FixedMul(player.rblxmaxhp * FRACUNIT, REGEN_RATE)) * (REGEN_STEP / TICRATE))
	end
	if player.rblxhp > player.rblxmaxhp * FRACUNIT then
		player.rblxhp = player.rblxmaxhp * FRACUNIT
	end
end
--------------------------------------------------------------------------------

-- Constants
kombi.resultsDelays = {
	resultScreen  = TICRATE * 2 + 65,
	winVoice	  = TICRATE * 2 + 2,
}
kombi.trueExiting = UINT16_MAX

-- Sound helpers
local function playRandomSound(origin, a, b)
	if P_RandomRange(0,1) == 0 then
		S_StopSoundByID(origin, a)
		S_StartSound(origin, b)
	else
		S_StopSoundByID(origin, b)
		S_StartSound(origin, a)
	end
end

local function playMapIdleSound(player, mapId)
	local title = string.lower(stripColorTags(G_BuildMapTitle(mapId)))
	local snd   = K_GetIdleField(title, currentlyplaying, mapId, "sfx")
	playRandomSound(player.realmo, sfx_sidgen, snd)
end

-- State-toggle helper for button presses
local function handleToggleFlag(player, buttonMask, flagName, onPress)
	local pressed = (player.cmd.buttons & buttonMask) ~= 0
	if pressed and not player[flagName] then
		player[flagName] = true
		if onPress then onPress(player) end
	elseif not pressed and player[flagName] then
		player[flagName] = false
	end
end

-- Main hook
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not player.kombi then return end

	-- 1) Kombi idle‐sound when tossing flag
	if player.realmo.skin == "kombi" then
		handleToggleFlag(player, BT_TOSSFLAG, "kombitossingflag", function(p)
			playMapIdleSound(p, gamemap)
		end)
	end

	-- 2) Kombi pterodactyl‐carry sound
	if player.realmo.skin == "kombi" then
		local carryingPtero = (player.powers[pw_carry] == 11)
		if carryingPtero and not player.kombipteracarried then
			S_StartSound(player.mo, sfx_scaptr)
			player.kombipteracarried = true
		elseif not carryingPtero then
			player.kombipteracarried = false
		end
	end

	-- 3) Health regeneration (unchanged)
	handleHealthRegen(player)
end)

addHook("MobjThinker", function(mo)
	if not mo.valid or not mo.fuse then return end
	if ((mo.frame & FF_FRAMEMASK) < P) then
		mo.frame = $+1
		if mo.target and mo.target.valid then --Stop an enemy's generic "pop" sounds.
			S_StopSoundByID(mo.target, sfx_pop)
		end
	end
	if (mo.fuse < 18) then
		local TRANS = min(FF_TRANS90, 10<<16 - (mo.fuse/2)<<16 ) --Fading away!
		mo.frame = ($ & ~FF_TRANSMASK)|TRANS
	end
end, MT_SAEXPL)

addHook("ThinkFrame", function()
	skincolors[SKINCOLOR_COBALTSUPER].ramp = skincolors[SKINCOLOR_SUPER_COBALT1 + abs( ( (leveltime >> 1) % 9) - 4)].ramp
end)

local coolBonuses = {100,200,300,400,500,600,800,1000,1500,2000}

addHook("TouchSpecial", function(post, mobj)
	if kombi.getGameID(mobj.skin) then
		post.info.painsound = sfx_sachek
	else
		post.info.painsound = sfx_strpst
	end
end, MT_STARPOST)

addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not kombi.charDefs[player.mo.skin] then return end
	if player.powers[pw_sneakers] then
		if player.kombi.lastHadSneakers then return end
		player.kombi.lastHadSneakers = true
		player.powers[pw_sneakers] = 15*TICRATE + (TICRATE * 2/3)
	else
		player.kombi.lastHadSneakers = false
	end

	if player.powers[pw_invulnerability] then
		if player.kombi.lastHadInvuln then return end
		player.kombi.lastHadInvuln = true
		player.powers[pw_invulnerability] = 23*TICRATE
	else
		player.kombi.lastHadInvuln = false
	end
end)