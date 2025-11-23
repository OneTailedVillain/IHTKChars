local cv_timetic = CV_FindVar("timerres")

local function getHudInfo(hudConstant)
	return {
		x = hudinfo[hudConstant].x,
		y = hudinfo[hudConstant].y,
		flags = hudinfo[hudConstant].f
	}
end

local vanillaHuds = {}

function vanillaHuds.score(v, player)
  local hudScore = getHudInfo(HUD_SCORE)
  local scorePatch = v.cachePatch("STTSCORE")
  v.draw(hudScore.x, hudScore.y, scorePatch, hudScore.flags | V_HUDTRANS)
  
  local hudScoreNum = getHudInfo(HUD_SCORENUM)
  v.drawNum(hudScoreNum.x, hudScoreNum.y, player.score, hudScore.flags | V_HUDTRANS)
end

function vanillaHuds.lives(v, player)
  local hud = getHudInfo(HUD_LIVES)
  if not player.skincolor then return end
  
  -- Draw face background
  local liveBkPatch = v.cachePatch("STLIVEBK")
  v.drawScaled(hud.x * FRACUNIT, hud.y * FRACUNIT, FRACUNIT / 2,
			   liveBkPatch, hud.flags | V_PERPLAYER | V_HUDTRANS)
  
  local facePatch, colormap
  if player.spectator then
	colormap = v.getColormap(player.skin, SKINCOLOR_CLOUDY)
	facePatch = v.getSprite2Patch(player.skin, SPR2_XTRA, player.powers[pw_super] > 0, A, 1)
	v.drawScaled(hud.x * FRACUNIT, hud.y * FRACUNIT, FRACUNIT / 2,
				 facePatch, hud.flags | V_PERPLAYER | V_HUDTRANSHALF, colormap)
  elseif player.mo and player.mo.color then
	colormap = v.getColormap(player.skin, player.mo.color)
	facePatch = v.getSprite2Patch(player.skin, SPR2_XTRA, player.powers[pw_super] > 0, A, 1)
	v.drawScaled(hud.x * FRACUNIT, hud.y * FRACUNIT, FRACUNIT / 2,
				 facePatch, hud.flags | V_PERPLAYER | V_HUDTRANS, colormap)
	if st_translucency == 10 and player.powers[pw_super] == 1 and player.mo.tracer then
	  local v_supertrans = (player.mo.tracer.frame & FF_TRANSMASK) >> FF_TRANSSHIFT
	  if v_supertrans < 10 then
		v_supertrans = v_supertrans << V_ALPHASHIFT
		--colormap = R_GetTranslationColormap(player.skin, player.mo.tracer.color, GTC_CACHE)
		v.drawScaled(hud.x * FRACUNIT, hud.y * FRACUNIT, FRACUNIT / 2,
					 facePatch, hud.flags | V_PERPLAYER | v_supertrans, colormap)
	  end
	end
  elseif player.skincolor then
	colormap = v.getColormap(player.skin, player.skincolor)
	facePatch = v.getSprite2Patch(player.skin, SPR2_XTRA, player.powers[pw_super] > 0, A, 1)
	v.drawScaled(hud.x * FRACUNIT, hud.y * FRACUNIT, FRACUNIT / 2,
				 facePatch, hud.flags | V_PERPLAYER | V_HUDTRANS, colormap)
  end

  -- Determine the lives counter or team/role text
  if player.spectator then
	v_colmap = V_GRAYMAP
  else
	local v_colmap = V_YELLOWMAP
	local livescount, notgreyedout, candrawlives = 0, false, false

	if G_TagGametype() and (player.pflags & PF_TAGIT) then
	  v_colmap = V_ORANGEMAP
	elseif G_GametypeHasTeams() then
	  if player.ctfteam == 1 then
		v_colmap = V_REDMAP
	  elseif player.ctfteam == 2 then
		v_colmap = V_BLUEMAP
	  end
	end

	if G_GametypeUsesLives() then
	  if (netgame or multiplayer) and G_GametypeUsesCoopLives() and cv_cooplives.value == 3 then
		livescount = 0
		notgreyedout = (player.lives > 0)
		for _, p in ipairs(players) do
		  if not p.ingame or p.lives < 1 then continue end
		  if p.lives > 1 then notgreyedout = true end
		  if p.lives == INFLIVES then
			livescount = INFLIVES
			break
		  elseif livescount < 99 then
			livescount = livescount + p.lives
		  end
		end
	  else
		livescount = ((netgame or multiplayer) and G_GametypeUsesCoopLives() and cv_cooplives.value == 0)
					  and INFLIVES or player.lives
		notgreyedout = true
	  end
	  candrawlives = true
	elseif G_PlatformGametype() and not (gametyperules & GTR_LIVES) then
	  livescount = INFLIVES
	  notgreyedout = true
	  candrawlives = true
	end

	if candrawlives then
	  v.draw(hud.x + 22, hud.y + 10, v.cachePatch("STLIVEX"),
			 hud.flags | V_PERPLAYER | V_HUDTRANS)
			 /*
	  if livescount == INFLIVES then
		v.drawCharacter(hud.x + 50, hud.y + 8,
						string.char(0x16) | 0x80 | hud.flags | V_PERPLAYER | V_HUDTRANS,
						false)
	  else
	  */
		if player.playerstate == PST_DEAD and (not player.spectator) and
		   (livescount ~= 0 or player.deadtimer < (TICRATE << 1)) and
		   not (player.pflags & PF_FINISHED) then
		  livescount = livescount + 1
		end
		if livescount > 99 then livescount = 99 end
		local drawFlags = hud.flags | V_PERPLAYER | (notgreyedout and V_HUDTRANS or V_HUDTRANSHALF)
		v.drawString(hud.x + 58, hud.y + 8, tostring(livescount), drawFlags, "right")
	  --end
	else
	  if G_TagGametype() and (player.pflags & PF_TAGIT) then
		v.drawRightAlignedString(hud.x + 58, hud.y + 8, "IT!",
								 hud.flags | V_HUDTRANS | V_PERPLAYER, "right")
	  elseif G_GametypeHasTeams() then
		if player.ctfteam == 1 then
		  v.drawString(hud.x + 58, hud.y + 8, "RED",
					   hud.flags | V_HUDTRANS | V_PERPLAYER, "right")
		elseif player.ctfteam == 2 then
		  v.drawString(hud.x + 58, hud.y + 8, "BLUE",
					   hud.flags | V_HUDTRANS | V_PERPLAYER, "right")
		end
	  end
	end

	-- Draw the HUD name using an adaptive position/style
	v_colmap = v_colmap | V_HUDTRANS | hud.flags | V_PERPLAYER
	local hudname = skins[player.skin].hudname
	if #hudname <= 5 then
	  v.drawString(hud.x + 58, hud.y, hudname, v_colmap, "right")
	elseif v.stringWidth(hudname, v_colmap) <= 48 then
	  v.drawString(hud.x + 18, hud.y, hudname, v_colmap)
	elseif v.stringWidth(hudname, v_colmap, "thin") <= 40 then
	  v.drawString(hud.x + 58, hud.y, hudname, v_colmap, "thin-right")
	else
	  v.drawString(hud.x + 18, hud.y, hudname, v_colmap, "thin")
	end
  end

  -- Draw power stones (if applicable)
  if G_RingSlingerGametype() then
	local workx = hud.x + 1
	if (leveltime & 1) == 1 and player.powers[pw_invulnerability] and
	   (player.powers[pw_sneakers] == player.powers[pw_invulnerability]) then
	  for j = 0, 6 do
		-- [omitted: draw emerald patch for invulnerability]
		workx = workx + 8
	  end
	else
	  for j = 0, 6 do
		if player.powers[pw_emeralds] & (1 << j) then
		  -- [omitted: draw emerald patch if bit is set]
		end
		workx = workx + 8
	  end
	end
  end
end

function vanillaHuds.time(v, player)
  local hud = getHudInfo(HUD_TIME)
  local sbotime = v.cachePatch("STTTIME")
  local sboredtime = v.cachePatch("STTRTIME")
  local sbocolon = v.cachePatch("STTCOLON")
  local sboperiod = v.cachePatch("STTPERIO")
  
  local tics, minutes, seconds, tictrn
  local downwards = false

  if (gametyperules & GTR_STARTCOUNTDOWN) and (player.realtime <= (hidetime * TICRATE)) then
	tics = (hidetime * TICRATE) - player.realtime
	if tics < 3 * TICRATE then
	  ST_drawRaceNum(tics)
	end
	tics = tics + (TICRATE - 1)
	downwards = true
  elseif (gametyperules & GTR_TIMELIMIT) and cv_timelimit.value and timelimitintics > 0 then
	if timelimitintics > player.realtime then
	  tics = timelimitintics - player.realtime
	  if tics < 3 * TICRATE then
		ST_drawRaceNum(tics)
	  end
	  tics = tics + (TICRATE - 1)
	else
	  tics = 0
	end
	downwards = true
  elseif gametyperules & GTR_STARTCOUNTDOWN then
	tics = player.realtime - (hidetime * TICRATE)
  elseif mapheaderinfo[gamemap].countdown then
	tics = countdowntimer
	downwards = true
  elseif kombi.hurryup then
	tics = kombi.disptime
	downwards = true
  else
	tics = player.realtime
  end

  minutes = G_TicsToMinutes(tics, true)
  seconds = G_TicsToSeconds(tics)
  tictrn = G_TicsToCentiseconds(tics)

  downwards = downwards and (tics < 30 * TICRATE)
			  and (leveltime / 5 & 1 == 1) and not stoppedclock

  local patch = downwards and sboredtime or sbotime
  v.draw(hud.x, hud.y, patch, hud.flags | V_HUDTRANS)

  if downwards then return end

  if cv_timetic.value == 3 then
	local hudSeconds = getHudInfo(HUD_SECONDS)
	v.drawString(hudSeconds.x, hudSeconds.y, tostring(tics), hudSeconds.flags | V_HUDTRANS)
  else
	local hudMinutes = getHudInfo(HUD_MINUTES)
	v.drawNum(hudMinutes.x, hudMinutes.y, minutes, hudMinutes.flags | V_HUDTRANS)
	local hudColon = getHudInfo(HUD_TIMECOLON)
	v.draw(hudColon.x, hudColon.y, sbocolon, hudColon.flags | V_HUDTRANS)
	
	local hudSeconds = getHudInfo(HUD_SECONDS)
	v.drawPaddedNum(hudSeconds.x, hudSeconds.y, seconds, 2, hudSeconds.flags | V_HUDTRANS)
	
	if cv_timetic.value == 1 or cv_timetic.value == 2 or modeattacking or marathonmode then
	  local hudTicColon = getHudInfo(HUD_TIMETICCOLON)
	  v.draw(hudTicColon.x, hudTicColon.y, sboperiod, hudTicColon.flags | V_HUDTRANS)
	  local hudTics = getHudInfo(HUD_TICS)
	  v.drawPaddedNum(hudTics.x, hudTics.y, tictrn, 2, hudTics.flags | V_HUDTRANS)
	end
  end
end

function vanillaHuds.rings(v, player)
  local hud = getHudInfo(HUD_RINGS)
  local normalPatch = v.cachePatch("STTRINGS")
  local emptyPatch = v.cachePatch("STTRRING")
  
  local patch = (not player.spectator and player.rings <= 0 and
				 (leveltime / 5 & 1 == 1))
				and emptyPatch or normalPatch
  v.draw(hud.x, hud.y, patch, hud.flags | V_HUDTRANS)
  
  local ringnum = (player.rings < 0 or player.spectator or player.playerstate == PST_REBORN)
					and 0 or player.rings
  local ringHudConstant = (cv_timetic.value == 2) and HUD_RINGSNUMTICS or HUD_RINGSNUM
  local ringFlags = hud.flags | V_PERPLAYER | (player.spectator and V_HUDTRANSHALF or V_HUDTRANS)
  v.drawNum(getHudInfo(ringHudConstant).x, getHudInfo(ringHudConstant).y, ringnum, ringFlags)
end

customhud.SetupItem("score", "chocolate", vanillaHuds.score, "game", 3)
customhud.SetupItem("rings", "chocolate", vanillaHuds.rings, "game", 3)
customhud.SetupItem("time", "chocolate", vanillaHuds.time, "game", 3)
customhud.SetupItem("lives", "chocolate", vanillaHuds.lives, "game", 3)