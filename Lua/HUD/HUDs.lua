rawset(_G, "K_IsSpecialStage", function(player, skipTypeCheck)
	local mapinfo = mapheaderinfo[gamemap]
	if not mapinfo then return true end

	return
		mapinfo.bonustype == 3 or
		mapinfo.bonustype == 4 or
		(mapinfo.ssspheres or 0) > 1 or
		(maptol & TOL_NIGHTS) or
		(player.powers[pw_carry] == CR_NIGHTSMODE or player.powers[pw_carry] == CR_NIGHTSFALL) or
		G_IsSpecialStage(gamemap) or
		(not skipTypeCheck and mapinfo.typeoflevel ~= nil and not (mapinfo.typeoflevel & (TOL_SP|TOL_COOP)))
end)

rawset(_G, "K_IsHub", function(ignoreTutorial)
	local mapinfo = mapheaderinfo[gamemap]
	if not mapinfo then return true end
	local TITLE   = string.upper(mapinfo.lvlttl or "")
	local SUB     = string.upper(mapinfo.subttl or "")

	return
		(OLDC and gamemap == OLDC.hub) or
		string.find(TITLE, "HUB") or
		string.find(SUB, "HUB") or
		string.find(TITLE, "THORNDYKE MANSION") or
		(string.find(TITLE, "TUTORIAL") and not ignoreTutorial) or
		string.find(TITLE, "E.G.G. BASE") or
		string.find(TITLE, "GOLDEN PYRAMID") or
		(rawget(_G, "sugoi") and sugoi.IsHubLevel())
end)

local function shouldShowHealth(player)
	local mapinfo = mapheaderinfo[gamemap]
	if not mapinfo then return false end

	local TITLE = string.upper(mapinfo.lvlttl or "")
	local SUB   = string.upper(mapinfo.subttl or "")

	local shouldHideHealth = K_IsSpecialStage(player, true) or K_IsHub(true)

	if shouldHideHealth then
		return false
	end

	return true
end

local function applyCharacterHUDSwaps(player)
	if not player or not player.realmo then
		return
	end

	local skin = player.realmo.skin

	-- list skins that should use the GenericSA1 variant of the vanilla HUD
	local use_generic_sa1 = {
		kombi   = true,
		avaryce = true,
		stryke  = true,
		bionik  = true,
		thorne  = true,
	}

	if use_generic_sa1[player.realmo.skin] and customhud.CheckType("rings") == "chocolate" then
		customhud.SwapItem("time", "GenericSA1")
		customhud.SwapItem("score", "GenericSA1")
		customhud.SwapItem("rings", "GenericSA1")
		customhud.SwapItem("lives", "GenericSA1")
		customhud.SwapItem("itemhunt", "GenericSA1")
	end

	if skin == "shayde" then
		customhud.disable("kerotime")
		customhud.disable("kombimmammo")
		customhud.disable("kombihealth")
		customhud.SwapItem("lives", "ShaydeMario")
		customhud.SwapItem("treasure", "ShaydeMario")
		customhud.SwapItem("time", "ShaydeMario")
		customhud.SwapItem("score", "ShaydeMario")
		customhud.SwapItem("rings", "ShaydeMario")
		customhud.SwapItem("reserve", "ShaydeMario")
	elseif skin == "kombi" or skin == "avaryce" then
		customhud.enable("kerotime")
		customhud.enable("treasure")
		customhud.enable("kombihealth")
		customhud.SwapItem("kerotime", "KombiWL4")
		customhud.SwapItem("treasure", "KombiWL4")
		customhud.SwapItem("kombihealth", "KombiWL4")
		customhud.SwapItem("PTSR:DEFAULT:BAR", "KombiWL4")
		customhud.disable("reserve")
		customhud.disable("kombimmammo")
	elseif skin == "stryke" then
		customhud.enable("kerotime")
		customhud.enable("treasure")
		customhud.enable("kombihealth")
		customhud.SwapItem("kerotime", "KombiWL4")
		customhud.SwapItem("treasure", "KombiWL4")
		customhud.SwapItem("kombihealth", "StrykeWLSI")
		customhud.disable("reserve")
		customhud.disable("kombimmammo")
	elseif skin == "bionik" then
		customhud.enable("kerotime")
		customhud.enable("treasure")
		customhud.enable("kombihealth")
		customhud.enable("kombimmammo")
		customhud.SwapItem("kerotime", "KombiWL4")
		customhud.SwapItem("treasure", "KombiWL4")
		customhud.SwapItem("kombihealth", "BionikMM")
		customhud.disable("reserve")
	elseif skin == "thorne" then
		customhud.enable("kerotime")
		customhud.enable("treasure")
		customhud.enable("kombihealth")
		customhud.SwapItem("kerotime", "KombiWL4")
		customhud.SwapItem("treasure", "KombiWL4")
		customhud.SwapItem("kombihealth", "ThorneZelda")
		customhud.disable("reserve")
		customhud.disable("kombimmammo")
	else
		customhud.disable("treasure")
		customhud.disable("kombihealth")
		customhud.disable("reserve")
		customhud.disable("kombimmammo")
	end

	-- If we previously had rings set to ShaydeMario and this isn't Shayde,
	-- set the vanilla HUD items to either GenericSA1 (for listed skins) or chocolate.
	if skin ~= "shayde" and customhud.CheckType("rings") == "ShaydeMario" then
		local vanilla_variant = use_generic_sa1[skin] and "GenericSA1" or "chocolate"
		customhud.SwapItem("time", vanilla_variant)
		customhud.SwapItem("score", vanilla_variant)
		customhud.SwapItem("rings", vanilla_variant)
		customhud.SwapItem("lives", vanilla_variant)
		customhud.SwapItem("treasure", "KombiWL4")
	end

	if not use_generic_sa1[player.realmo.skin] and customhud.CheckType("rings") == "GenericSA1" then
		local vanilla_variant = "chocolate"
		customhud.SwapItem("time", vanilla_variant)
		customhud.SwapItem("score", vanilla_variant)
		customhud.SwapItem("rings", vanilla_variant)
		customhud.SwapItem("lives", vanilla_variant)
		customhud.SwapItem("treasure", "KombiWL4")
	end

	if shouldShowHealth(player) then
		customhud.disable("kombihealth")
	end

	if not shouldShowHealth(player) then
		customhud.disable("kombihealth")
	end
end

-- after ~8 tics (13@60FPS): text starts fadein; box ends fadein
-- after ~18 (31@60FPS): text ends fadein
-- continuing dialogue should regress back to 8 tics, then continue back up to 18 (switching out to like. player.kombi.SA1Dialogue[2], or whatever's the next line)

hud.add(function(v,player)
	applyCharacterHUDSwaps(player)
	if not player.mo return end

	-- kombiDrawSpinballFont(v,"spinnin my balls",0,0,nil,FRACUNIT/3,v.getColormap(nil, SKINCOLOR_KOMBI_CUSTOM_SPINBALLDISP1))
end)
/*
hud.add(function(v,player)
	kombiDrawSpinballFont(v,"spinnin my balls",0,0,nil,FRACUNIT,v.getColormap(nil, SKINCOLOR_KOMBI_CUSTOM_SPINBALLDISP1))
end, "escpanel")
*/