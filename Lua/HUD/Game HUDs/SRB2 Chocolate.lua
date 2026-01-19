local cv_timetic = CV_FindVar("timerres")

local function getHudInfo(hudConstant)
	return {
		x = hudinfo[hudConstant].x,
		y = hudinfo[hudConstant].y,
		flags = hudinfo[hudConstant].f
	}
end

local cv_cooplives = CV_FindVar("cooplives")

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
  local st_translucency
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
  local v_colmap = V_YELLOWMAP
  if player.spectator then
	v_colmap = V_GRAYMAP
  else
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
		  if p.lives < 1 then continue end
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

local lt_titlecard = false
local lt_start = false

--
-- Returns true if the current level has a title card.
--
local function G_IsTitleCardAvailable()
	--[[
	-- The current level header explicitly disabled the title card.
	local titleflag = LF_NOTITLECARDFIRST

	if modeattacking ~= ATTACKING_NONE then
		titleflag = LF_NOTITLECARDRECORDATTACK
    end

	if mapheaderinfo[gamemap].levelflags & titleflag then
		return false
    end

	-- The current gametype doesn't have a title card.
	if gametyperules & GTR_NOTITLECARD then
		return false
    end
	]]
	-- The current level has no name.
	if not mapheaderinfo[gamemap].lvlttl then
		return false
    end

	-- The title card is available.
	return true
end

local lt_patches = {}
local lt_scroll = 0
local lt_mom = 0
local lt_zigzag = 0

local lt_ticker, lt_lasttic = 0, 0
local lt_exitticker, lt_endtime = 0, 0

--
-- Load the graphics for the title card.
-- Don't let LJ see this
--
local function ST_cacheLevelTitle(v)
	local function SETPATCH(default, warning, custom, idx, v)
	    local patlumpnum = LUMPERROR
	    if mapheaderinfo[gamemap].custom then
	        local patlumpnum = mapheaderinfo[gamemap].custom
	        if patlumpnum ~= LUMPERROR then
	            lt_patches[idx] = v.cachePatch(patlumpnum)
	        end
	    end
	    if patlumpnum == LUMPERROR then
	        if not (mapheaderinfo[gamemap].levelflags & LF_WARNINGTITLE) then
	            lt_patches[idx] = v.cachePatch(default, PU_HUDGFX)
	        else
	            lt_patches[idx] = v.cachePatch(warning, PU_HUDGFX)
	        end
	    end
	end

	SETPATCH("LTACTBLU", "LTACTRED", ltactdiamond, 0, v)
	SETPATCH("LTZIGZAG", "LTZIGRED", ltzzpatch, 1, v)
	SETPATCH("LTZZTEXT", "LTZZWARN", ltzztext, 2, v)
end

--
-- lt_start the title card.
--
local function ST_lt_startTitleCard()
    lt_titlecard = true
	-- cache every HUD patch used
	lt_start = true

	-- initialize HUD variables
	lt_ticker = 0
	lt_exitticker = 0
	lt_lasttic = 0
	lt_endtime = 2*TICRATE + 10
	lt_scroll = 320 * FRACUNIT
	lt_mom = 0
end

local lastLevelTime = INT32_MAX

addHook("MapChange", function(mapid)
	if not G_IsTitleCardAvailable() then return end
	lastLevelTime = INT32_MAX
	ST_lt_startTitleCard()
end)

--
-- Run the title card.
-- Called from ST_Ticker.
--
local function ST_runTitleCard()
	if not lt_titlecard or not G_IsTitleCardAvailable() then
		return
    end

	if lt_ticker >= (lt_endtime + TICRATE) then
        lt_titlecard = false
		return
    end

	if lt_ticker < 115 then
		-- tick
		lt_ticker = $+1
		if lt_ticker >= lt_endtime then
			lt_exitticker = $+1
        end

		-- scroll to screen (level title)
		if not lt_exitticker then
			if abs(lt_scroll) > FRACUNIT then
				lt_scroll = $-(lt_scroll>>2)
			else
				lt_scroll = 0
            end
		-- scroll away from screen (level title)
		else
			lt_mom = $-FRACUNIT*6
			lt_scroll = $+lt_mom
		end

		-- scroll to screen (zigzag)
		if not lt_exitticker then
			if abs(lt_zigzag) > FRACUNIT then
				lt_zigzag = $+(abs(lt_zigzag)>>2)
			else
				lt_zigzag = 0
            end
		-- scroll away from screen (zigzag)
		else
			lt_zigzag = $+lt_mom
        end
	end
end

-- For ST_drawTitleCard
-- Returns the width of the act num patch(es)
local function V_LevelActNumWidth(num, v)
	local result = 0;

	if num == 0 then
		result = v.cachePatch("TTL"..num).width
    end

	while num > 0 and num <= 99 do
		result = result + v.cachePatch("TTL"+num%10).width
		num = num/10
	end

	return result
end

-- Draw an act number for a level title
local function V_DrawLevelActNum(x, y, num, flags, v)
	if num > 99 then
		return -- not supported
    end

	while num > 0 do
		if num > 9 then -- if there are two digits, draw second digit first
			v.draw(x + (V_LevelActNumWidth(num) - V_LevelActNumWidth(num%10)), y, v.cachePatch("TTL0"..(num%10)), flags)
		else
			v.draw(x, y, v.cachePatch("TTL0"..num), flags)
        end
		num = $/10
	end
end

local function V_DrawCenteredString(x, y, string, option, v)
	x = x-v.stringWidth(string, option)/2
	v.drawString(x, y, string, option)
end

--
-- Draw the title card itself.
--
local function ST_drawTitleCard(v, player)
	if not lt_titlecard then
        return
    end
	if leveltime != lastLevelTime then
		ST_runTitleCard()
	end
    if lt_start then
        ST_cacheLevelTitle(v)
        lt_zigzag = -(lt_patches[1].width * FRACUNIT)
        lt_start = false
    end
	local lvlttl = mapheaderinfo[gamemap].lvlttl
	local subttl = mapheaderinfo[gamemap].subttl
	local actnum = mapheaderinfo[gamemap].actnum
	local lvlttlxpos, ttlnumxpos, zonexpos
	local subttlxpos = 320/2
	local ttlscroll = FixedInt(lt_scroll)
	local zzticker
	local actpat, zigzag, zztext
	local colornum = player.skincolor
	local colormap

	colormap = v.getColormap(TC_DEFAULT, colornum)

	if not G_IsTitleCardAvailable() then
		return
    end

	if (lt_ticker-lt_lasttic) > 1 then
		lt_ticker = lt_lasttic+1
    end

	ST_cacheLevelTitle(v)
	actpat = lt_patches[0]
	zigzag = lt_patches[1]
	zztext = lt_patches[2]

	lvlttlxpos = ((320/2) - (v.levelTitleWidth(lvlttl)/2))

	if actnum > 0 then
		lvlttlxpos = $-V_LevelActNumWidth(actnum, v)
    end

	ttlnumxpos = lvlttlxpos + v.levelTitleWidth(lvlttl)
	zonexpos = ttlnumxpos - v.levelTitleWidth("Zone")
	ttlnumxpos = $+1

	if lvlttlxpos < 0 then
		lvlttlxpos = 0
    end

	if not splitscreen or (splitscreen and stplyr == players[displayplayer]) then
		zzticker = lt_ticker
		v.draw(FixedInt(lt_zigzag), (-zzticker) % zigzag.height, zigzag, V_SNAPTOTOP|V_SNAPTOLEFT, colormap)
		v.draw(FixedInt(lt_zigzag), (zigzag.height-zzticker) % zigzag.height, zigzag, V_SNAPTOTOP|V_SNAPTOLEFT, colormap)
		v.draw(FixedInt(lt_zigzag), (-zztext.height+zzticker) % zztext.height, zztext, V_SNAPTOTOP|V_SNAPTOLEFT, colormap)
		v.draw(FixedInt(lt_zigzag), (zzticker) % zztext.height, zztext, V_SNAPTOTOP|V_SNAPTOLEFT, colormap)
	end

	if actnum then
		if not splitscreen then
			if actnum > 9 then -- slightly offset the act diamond for two-digit act numbers
				v.draw(ttlnumxpos + (V_LevelActNumWidth(actnum)/4) + ttlscroll, 104 - ttlscroll, actpat, 0, colormap)
			else
				v.draw(ttlnumxpos + ttlscroll, 104 - ttlscroll, actpat, 0, colormap)
            end
		end
		V_DrawLevelActNum(ttlnumxpos + ttlscroll, 104, actnum, V_PERPLAYER, v)
	end

	v.drawLevelTitle(lvlttlxpos - ttlscroll, 80, lvlttl, V_PERPLAYER)
	if not (mapheaderinfo[gamemap].levelflags & LF_NOZONE) then
		v.drawLevelTitle(zonexpos + ttlscroll, 104, "Zone", V_PERPLAYER)
    end
	V_DrawCenteredString(subttlxpos - ttlscroll, 135, subttl, V_PERPLAYER|V_ALLOWLOWERCASE, v)

	lt_lasttic = lt_ticker
end

customhud.SetupItem("score", "chocolate", vanillaHuds.score, "game", 3)
customhud.SetupItem("rings", "chocolate", vanillaHuds.rings, "game", 3)
customhud.SetupItem("time", "chocolate", vanillaHuds.time, "game", 3)
customhud.SetupItem("lives", "chocolate", vanillaHuds.lives, "game", 3)
customhud.SetupItem("stagetitle", "chocolate", ST_drawTitleCard, "game", 3)