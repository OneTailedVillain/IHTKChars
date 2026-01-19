-- Compatibility wrapper: maps old CustomFontString(...) -> drawInFont(...)
local function CustomFontString(v, x, y, str, fontName, flags, align, scale, color)
	-- Basic guards / defaults
	if type(flags) ~= "number" then flags = 0 end
	if type(align) ~= "string" then align = nil end

	if scale == nil then
		-- convert integer coords to fixed point
		x = (x or 0) * FRACUNIT
		y = (y or 0) * FRACUNIT
		scale = FRACUNIT
	end

	local cmap = nil
	if color ~= nil then
		cmap = v.getColormap(nil, color)
	end

	-- Ensure the string is a string
	str = tostring(str or "")

	-- Call drawInFont with the mapped arguments
	if type(drawInFont) == "function" then
		drawInFont(v, x, y, scale, fontName, str, flags, align, cmap, nil, nil, nil)
	else
		error("drawInFont is not available -- ensure HUDLib is loaded before calling CustomFontString()")
	end
end

-- slice heights
local borderHeight     = 12
local borderMainHeight = 18

local function drawBox(v, x, y, lines)
    local pStart = cachePatch(v, "SABBACK1")
    local pMid   = cachePatch(v, "SABBACK2")
    local pEnd   = cachePatch(v, "SABBACK3")
    local flags = V_50TRANS
    local drawX = x - (pStart.width / 2)

    v.draw(drawX, y, pStart, flags)
    for i = 0, lines - 1 do
        v.draw(drawX, y + borderHeight + i * borderMainHeight, pMid, flags)
    end
    v.draw(drawX, y + borderHeight + lines * borderMainHeight, pEnd, flags)
end

local header       = {"time", "rings"}
local footerKey    = "totalsc"
local statSets     = {
    none     = {"enemysc"},
    normal     = {"enemysc",
					"timesc",
					"ringsc",
					--"treasure"
				},
    boss       = {
					"bosssc",
					"guardsc",
					"ringsc"
				},
    erz3       = {
					"enemysc",
					"bosssc",
					"timesc",
					"ringsc",
					--"treasure"
				},
    nights     = {"nightsc","lapsc"},
    nightslink = {"linksc","lapsc"},
}
local friendlynames = {
    time="TIME", rings="RINGS",
    enemysc="ENEMY SCORE", timesc="TIME SCORE", ringsc="RING SCORE",
    bosssc="BOSS SCORE", guardsc="GUARD SCORE",
    nightsc="NiGHTS SCORE", linksc="LINK SCORE", lapsc = "LAP SCORE",
    totalsc="TOTAL SCORE", weightsc="SCORE",
	treasure = "TREASURE",
}

-- build a unified keysList per category
local resultItems = {}
for cat,stats in pairs(statSets) do
    local keysList = {}
    -- header
    for _,h in ipairs(header) do keysList[#keysList+1] = h end
    -- stats
    for _,s in ipairs(stats) do keysList[#keysList+1] = s end
    -- footer
    keysList[#keysList+1] = footerKey
    resultItems[cat] = keysList
end

local resultsItemsStart = TICRATE*4/3
local resultsItemTiming = TICRATE/3
local resultsPhaseWaits = {TICRATE, TICRATE, TICRATE, TICRATE}
local phaseTransCondits = {
	nil, -- Always allow transition to the second phase
	nil, -- Always allow transition to the third phase (since it'll handle ending quotes aswell as mission graphics)
	function(player) -- Skip all other phases if this function returns false
		local pk = player.kombi
		return pk.achievedemblems or 0 > 100
	end
}

local DEBUG_SHOW_ALL    = false
local DECR_RATE         = 444
local RING_INCR_RATE    = 12

local boxOffsets = {22,12,0}

local hasResultsOpen = false
local lastRevealCount = 0
local isDecrementing  = false
local decrIndex       = 1

local headerValues, valuesList

local LABEL_MARGIN = 240
local headerPos = {x=40,y=6}
local statsPos  = {x=40,y=6}
local footerPos = {x=40,y=6}

local missionIconStretchInTime  = TICRATE/2
local missionIconWaitToFadeTime = TICRATE*2/3
local missionIconFadeTime       = TICRATE/2

kombi.victoryQuotes = {
	kombi = {
		vict = sfx_kclear,
		bvic = sfx_kbossw,
		best = sfx_kcbest,
		good = sfx_kcgood,
		bad  = sfx_kmcbad
	},
}

local function clamp(value, min, max)
    if value < min then
        return min
    elseif value > max then
        return max
    else
        return value
    end
end

local ANGLE_30  = FixedAngle(FRACUNIT*30)
local ANGLE_330 = FixedAngle(FRACUNIT*330)
local ANGLE_210 = FixedAngle(FRACUNIT*210)
local ANGLE_150 = FixedAngle(FRACUNIT*150)

---@param v videolib
---@param player player_t
---@param emeralds integer
local function drawCurrentEmeralds(v, player, emeralds)
    -- Pre-cache emerald patches
    local emeraldpics = {}
    for i = 0, 6 do
        emeraldpics[i] = v.cachePatch("CHAOS" .. (i + 1))
    end

    -- Base coordinates
    local centerX = BASEVIDWIDTH / 2
    local centerY = 90
    
    -- Emerald positions in a circle (except center emerald)
    local radius = 28  -- Radius for the circle
    local emeraldAngles = {
        ANGLE_90,    -- EMERALD1 (top)
        ANGLE_30,    -- EMERALD2 (top-right)
        ANGLE_330,   -- EMERALD3 (bottom-right)
        ANGLE_270,   -- EMERALD4 (bottom)
        ANGLE_210,   -- EMERALD5 (bottom-left)
        ANGLE_150,   -- EMERALD6 (top-left)
        0            -- EMERALD7 (center - will be handled separately)
    }

    -- Draw each emerald if collected
    for i = 0, 6 do
        if (emeralds & (1 << i)) ~= 0 then
            if i == 6 then
                -- Center emerald (special case)
                v.draw(centerX - 11, centerY - 11, emeraldpics[6])
            else
                -- Circular positioned emeralds
                local angle = emeraldAngles[i + 1]
                local offsetX = FixedMul(cos(-angle), radius * FRACUNIT)
                local offsetY = FixedMul(sin(-angle), radius * FRACUNIT)
                
                -- Convert to integer coordinates and center the emerald
                local x = centerX + FixedInt(offsetX) - 11
                local y = centerY + FixedInt(offsetY) - 11
                
                v.draw(x, y, emeraldpics[i])
            end
        end
    end
end

local function highestbit(x)
    local bit = 1
    while bit <= x do
        bit = bit << 1
    end
    return bit >> 1
end

local phaseLogic = {
    [1] = {  -- Score Tally Screen
---@param player player_t
        think = function(player)
            local pk = player.kombi
            local countDown = kombi.trueExiting - player.exiting
            local elapsed   = max(0, countDown - kombi.resultsDelays.resultScreen)
			local pos = 96

            if elapsed < resultsItemsStart then
                pk.currentRevealCount = 0
            elseif elapsed >= resultsItemsStart + pk.totalCount * resultsItemTiming then
                pk.currentRevealCount = pk.totalCount
            else
                pk.currentRevealCount = ((elapsed - resultsItemsStart) / resultsItemTiming) + 1
            end

			if player.awayviewmobj and player.awayviewmobj.type == MT_ALTVIEWMAN then
				P_MoveOrigin(player.awayviewmobj, player.mo.x + cos(player.kombi.victangle) * pos, player.mo.y + sin(player.kombi.victangle) * pos, player.kombi.viccamzpos)
			end

            if pk.currentRevealCount > pk.lastRevealCount then
                pk.lastRevealCount = pk.currentRevealCount
                if pk.currentRevealCount == pk.totalCount then
                    pk.isDecrementing = true
                    pk.decrIndex      = #header + 1
                    
                    -- Store original values of no-count categories BEFORE decrementing starts
                    pk.noCountSubtract = 0
                    for idx, key in ipairs(pk.keysList) do
                        if key == "enemysc" or key == "bosssc" then
                            pk.noCountSubtract = $ + (pk.valuesList[idx] or 0)
                        end
                    end
                else
                    S_StartSound(nil, sfx_sascor, player)
                end
            end

            if pk.isDecrementing and pk.decrIndex <= #header + pk.statCount then
                if pk.valuesList[pk.decrIndex] > 0 then
                    local d = min(pk.valuesList[pk.decrIndex], DECR_RATE)
                    pk.valuesList[pk.decrIndex]   = pk.valuesList[pk.decrIndex]   - d
                    pk.valuesList[#pk.valuesList] = pk.valuesList[#pk.valuesList] + d
					local key = pk.keysList[pk.decrIndex]
                else
                    pk.decrIndex = pk.decrIndex + 1
                end
            end

			if pk.isDecrementing and pk.decrIndex > (#header + pk.statCount) then
				local total = pk.valuesList[#pk.valuesList] or 0
				P_AddPlayerScore(player, total - (pk.noCountSubtract or 0))
				return true
			end
        end,

---@param v videolib
---@param player player_t
		hud = function(v, player)
			local pk = player.kombi
			if not pk.hasResultsOpen then return end

			local hc = #header
			local sc = (pk.statCount or 0)
			local tc = pk.totalCount
			local rc = pk.currentRevealCount
			local ks = pk.keysList

            -- use match to ensure the blue boxes are centered for extra cool points
			local hbl = hc - 1
            local mbl = sc - 1

            -- helper to compute a single box’s pixel‐height from its line‑count
            local function boxHeight(lines)
                return borderHeight * 2 + lines * borderMainHeight
            end

            -- heights of each of the three boxes
            local h1 = boxHeight(hbl)      -- header box (hbl lines)
            local h2 = boxHeight(mbl)    -- stats box (mbl lines)
            local h3 = boxHeight(0)      -- footer box (0 lines)

            -- total height = box1 + gap2 + box2 + gap3 + box3
            local totalHeight = h1 + boxOffsets[2] + h2 + boxOffsets[3] + h3

            -- topY so that (topY) .. (topY+totalHeight) is centered
            local topY = ((200 - totalHeight) / 2)

            -- now build our three box origins
            local pos = {
                {160, topY},
                {160, topY + h1 + boxOffsets[2]},
                {160, topY + h1 + boxOffsets[2] + h2 + boxOffsets[3]},
            }
			drawBox(v, pos[1][1], pos[1][2], 1)
			drawBox(v, pos[2][1], pos[2][2], mbl)
			drawBox(v, pos[3][1], pos[3][2], 0)

			-- draw labels
			for i = 1, tc do
				local x, y
				if i <= hc then
					x, y = pos[1][1] + headerPos.x, pos[1][2] + (i - 1) * 18 + headerPos.y
				elseif i <= hc + sc then
					local si = i - hc
					x, y = pos[2][1] + statsPos.x, pos[2][2] + (si - 1) * 18 + statsPos.y
				else
					x, y = pos[3][1] + footerPos.x, pos[3][2] + footerPos.y
				end
				CustomFontString(v, x - 160, y,
					friendlynames[ks[i]], "S2FNT", V_HUDTRANS, "left", nil, SKINCOLOR_SILVER)
			end

			-- draw values, with full time rendering for "time" keys (always showing centiseconds)
			for i = 1, rc do
				local key = ks[i]
				local raw = tonumber(pk.valuesList[i]) or 0
				local x0, y0
				if i <= hc then
					x0, y0 = pos[1][1] + headerPos.x + LABEL_MARGIN, pos[1][2] + (i - 1) * 17 + headerPos.y
				elseif i <= hc + sc then
					local si = i - hc
					x0, y0 = pos[2][1] + statsPos.x + LABEL_MARGIN, pos[2][2] + (si - 1) * 17 + statsPos.y
				else
					x0, y0 = pos[3][1] + footerPos.x + LABEL_MARGIN, pos[3][2] + footerPos.y - 2
				end

				if key == "time" then
					local tics    = raw
					local minutes = G_TicsToMinutes(tics, true)
					local seconds = G_TicsToSeconds(tics)
					local centis  = G_TicsToCentiseconds(tics)

					-- build a "[m]:[ss]:[cc]" string
					local timestr = string.format("%d:%02d:%02d", minutes, seconds, centis)

					CustomFontString(
					  v,
					  (x0 - 160) * FRACUNIT,
					  y0 * FRACUNIT,
					  timestr,
					  "SA1NM",
					  V_HUDTRANS,
					  "right",
					  FRACUNIT/2,
					  SKINCOLOR_SILVER
					)
				else
					CustomFontString(
					  v,
					  (x0 - 160) * FRACUNIT,
					  y0 * FRACUNIT,
					  tostring(raw),
					  "SA1NM",
					  V_HUDTRANS,
					  "right",
					  FRACUNIT/2,
					  SKINCOLOR_SILVER
					)
				end
			end
		end
    },

    [2] = { -- Ring Bank Screen
---@param player player_t
        think = function(player)
			local pk = player.kombi
			local pos = 96

			-- load or default the on-disk table
			local filePath  = "totalrings.dat"
			local totalTbl  = loadTableFromFile(filePath, {})

			if player.awayviewmobj and player.awayviewmobj.type == MT_ALTVIEWMAN then
				P_MoveOrigin(player.awayviewmobj, player.mo.x + cos(player.kombi.victangle) * pos, player.mo.y + sin(player.kombi.victangle) * pos, player.kombi.viccamzpos)
			end

			local mh = mapheaderinfo[spstage_start]
			-- if it happens that some zone has slight differences, we might have to extend this. For now, use zone and act.
			local campaignKey = mh.lvlttl .. "_act" .. tostring(mh.actnum)

			if pk.ringDecrDelay then
				pk.ringDecrDelay = $-1
				pk.newRingTotal  = (totalTbl[campaignKey] or 0)
				return
			end

			-- 1) init on first call: build a simple string key
			if not pk.ringDecrRemaining then
				-- seed our temp fields on pk
				pk.ringDecrRemaining = player.rings
				pk.newRingTotal      = (totalTbl[campaignKey] or 0)
				pk._ringsFilePath    = filePath
				pk.ringsTable        = totalTbl
				pk.campaignKey       = campaignKey
			end

			-- 2) each tick, move up to RING_INCR_RATE rings into the new total
			if pk.ringDecrRemaining > 0 then
				local d = min(pk.ringDecrRemaining, RING_INCR_RATE)
				pk.ringDecrRemaining = pk.ringDecrRemaining - d
				pk.newRingTotal      = pk.newRingTotal + d
			end

			-- 3) when we've drained all rings, persist and return true
			if pk.ringDecrRemaining == 0 then
				-- write back into the Lua table under our string key
				pk.ringsTable[pk.campaignKey] = pk.newRingTotal
				-- mirror it onto kombi for runtime access
				player.kombi.totalrings = pk._ringsTable
				-- save to disk
				saveTableToFile(pk._ringsFilePath, pk.ringsTable)
				player.totalTreasure = ($ or 0) + player.wl4score
				-- phase is now “ready”: timer will start
				return true
			end
		end,

---@param v videolib
---@param player player_t
        hud = function(v, player)
			local pk = player.kombi
			local campaignKey = mapheaderinfo[spstage_start].lvlttl .. "_act" .. tostring(mapheaderinfo[spstage_start].actnum)
            v.draw(160, 100, cachePatch(v, "SABRINGS"), V_50TRANS)
			v.drawScaled(103*FRACUNIT, 106*FRACUNIT, FRACUNIT/2, v.getSpritePatch(SPR_RING, A, 0), V_HUDTRANS) -- move this right by 11 for accuracy; current position just looks better
			CustomFontString(v, 119, 94, -- same here
					":", "S2FNT", V_HUDTRANS, "right", nil, SKINCOLOR_SILVER)
			CustomFontString(  -- same here too but move it left
					  v,
					  226 * FRACUNIT,
					  91 * FRACUNIT,
					  tostring(pk.newRingTotal or (pk.ringsTable and pk.ringsTable[campaignKey] or 0)),
					  "SA1NM",
					  V_HUDTRANS,
					  "right",
					  FRACUNIT/2,
					  SKINCOLOR_SILVER
					)
        end
    },

	[3] = { -- Mission C Complete Screen
---@param player player_t
        think = function(player)
			local pk = player.kombi
			local isspec = K_IsSpecialStage(player)

			local pos = clamp(((pk.missionClock or 0) * 36) + 96 , 96, 192)
			if player.awayviewmobj and player.awayviewmobj.type == MT_ALTVIEWMAN then
				P_MoveOrigin(player.awayviewmobj, player.mo.x + cos(player.kombi.victangle) * pos, player.mo.y + sin(player.kombi.victangle) * pos, player.kombi.viccamzpos)
			end
			if not pk.missionClock and kombi.victoryQuotes[player.mo.skin] then
				local quote = kombi.victoryQuotes[player.mo.skin]
				-- TODO: If has guard bonus, have clearbest quote play at no-hit, clearbad quote play at > 3 hits, and normal clear quote play otherwise
				if mapheaderinfo[gamemap].bonustype == 1 then
					if player.timeshit == 0 then
						S_StartSound(player.mo, quote.best)
					elseif player.timeshit <= 3 then
						S_StartSound(player.mo, quote.good)
					else
						S_StartSound(player.mo, quote.bad)
					end
				elseif isspec then
					if stagefailed then
						S_StartSound(player.mo, quote.bad)
					else
						S_StartSound(player.mo, quote.best)
					end
				else
					S_StartSound(player.mo, quote.good)
				end
			end
			pk.missionClock = $ + 1
			if pk.missionClock == missionIconStretchInTime + missionIconWaitToFadeTime + missionIconFadeTime then return true end
		end,

---@param v videolib
---@param player player_t
        hud = function(v, player)
			local pk = player.kombi
			local isspec = K_IsSpecialStage(player)

			v.draw(160, 100, cachePatch(v, "SABLEVELX"), V_50TRANS)

			local stretchNorm = FixedDiv(
				min(pk.missionClock or 0, missionIconStretchInTime),
				missionIconStretchInTime
			)
			local missionStretch = ease.linear(stretchNorm, 0, FRACUNIT)

			local mk         = pk.missionClock or 0
			local fadeStart  = missionIconStretchInTime + missionIconWaitToFadeTime
			local intoFade   = mk - fadeStart

			local fadeNorm = FixedDiv(
				min(max(intoFade, 0), missionIconFadeTime),
				missionIconFadeTime
			)

			local alphaLvl = ease.linear(fadeNorm, 10, 0)

			if not isspec then
				CustomFontString(v, 160, 131, -- same here
						"LEVEL C COMPLETE", "S2FNT", V_HUDTRANS, "center", nil, SKINCOLOR_SILVER)

				if alphaLvl <= 0 then
					return
				end
				local truealpha
				if alphaLvl >= 10 then
					truealpha = 0
				else
					truealpha = (10 - alphaLvl) << V_ALPHASHIFT -- Somehow this gets flipped, so... don't
				end

				-- 6) Final draw
				v.drawStretched(
					160*FRACUNIT, 100*FRACUNIT,
					FRACUNIT, missionStretch,
					cachePatch(v, "SABMISSION1"),
					truealpha
				)
			else
				local lastEmer = highestbit(emeralds)
				local display = emeralds
				if alphaLvl >= 1 and alphaLvl < 10 then
					if leveltime % 2 then
						display = $ & ~lastEmer
					end
				elseif alphaLvl >= 10 then
					display = $ & ~lastEmer
				end
				drawCurrentEmeralds(v, player, display)

				if stagefailed then
					CustomFontString(v, 160, 131, -- same here
							"SPECIAL STAGE FAILED", "S2FNT", V_HUDTRANS, "center", nil, SKINCOLOR_SILVER)
				else
					CustomFontString(v, 160, 131, -- same here
							"SPECIAL STAGE COMPLETE", "S2FNT", V_HUDTRANS, "center", nil, SKINCOLOR_SILVER)
				end
			end
		end
    },
}

/*
Results have 5 phases:
1. scoring
2. adding rings to the total
3. sometimes a mission graphic ("Yeah, not bad." - Sonic)
4. fade-in(?)
5. emblem screen (add based on completions)
*/

local function Y_GetTimeBonus(time)
	local secs = time/TICRATE
	local result

	    if (secs <  30) then result = 50000
	elseif (secs <  60) then result = 10000
	elseif (secs <  90) then result = 5000
	elseif (secs < 120) then result = 4000
	elseif (secs < 180) then result = 3000
	elseif (secs < 240) then result = 2000
	elseif (secs < 300) then result = 1000
	elseif (secs < 360) then result = 500
	elseif (secs < 420) then result = 400
	elseif (secs < 480) then result = 300
	elseif (secs < 540) then result = 200
	elseif (secs < 600) then result = 100
	else result = 0 -- TIME: SUCKS
	end

	return result
end

local function Y_GetGuardBonus(guardtime)
	local guardscoretype = {[0] = 10000, [1] = 5000, [2] = 1000, [3] = 500, [4] = 100}
	return (guardscoretype[guardtime] and guardscoretype[guardtime] or 0)
end

local categorymaps    = {
	[-1] = "none",
	[0] = "normal",
	[1] = "boss",
	[2] = "erz3",
	[3] = "nights",
	[4] = "nightslink",
}

local function buildStatsForCategory(category, includeTreasure)
    local baseStats = {
        none     = {"enemysc"},
        normal   = {"enemysc", "timesc", "ringsc"},
        boss     = {"bosssc", "guardsc", "ringsc"},
        erz3     = {"enemysc", "bosssc", "timesc", "ringsc"},
        nights   = {"nightsc","lapsc"},
        nightslink = {"linksc","lapsc"},
    }
    
    local stats = baseStats[category] or baseStats.normal
    
    if includeTreasure and (category == "normal" or category == "erz3") then
        -- Insert treasure before the total score
        local newStats = {}
        for i, stat in ipairs(stats) do
            newStats[i] = stat
        end
        newStats[#newStats + 1] = "treasure"
        return newStats
    end
    
    return stats
end

---@param player player_t
addHook("PlayerThink", function(player)
	if PSO then return end
	if not player.exiting then return end
    local pk = player.kombi

    -- fake‑intermission exit clock logic
    if kombi.getGameID(player.realmo.skin) and not Style_Pack_Active then
        if player.exiting>100 then player.exiting=player.exiting-1 end
        if player.exiting>0 then
			if Nines_InProgress then player.alreadyextended = true return end
			if not player.alreadyextended then
				player.alreadyextended=true
				player.exiting = kombi.trueExiting
				if (player.powers[pw_carry] == CR_NIGHTSMODE or player.powers[pw_carry] == CR_NIGHTSFALL) then
					player.exiting = $ - (kombi.resultsDelays.winVoice + 1)
					S_ChangeMusic("sacler",false,player)
				end
				player.kombi.recordedExiting = player.exiting
				player.kombi.dontholdusup = false
				pk.currentPhase = nil
				G_SetCustomExitVars(nil,1)
			end
		else
			pk.hasResultsOpen = nil
        end
        if player.alreadyextended
        and kombi.trueExiting - player.exiting == kombi.resultsDelays.winVoice
        then
			player.kombi.victstate = true
			player.kombi.victclock = 0
            S_ChangeMusic("sacler",false,player)
			if not player.awayviewmobj then
				player.kombi.victangle = player.drawangle
				player.kombi.viccamzpos = player.mo.z + FRACUNIT*20
				player.awayviewmobj = P_SpawnMobjFromMobj(player.mo, cos(player.kombi.victangle) * 96, sin(player.kombi.victangle) * 96, 28*FRACUNIT, MT_ALTVIEWMAN)
				player.awayviewmobj.flags = $|MF_NOCLIP|MF_NOCLIPHEIGHT
				player.awayviewmobj.angle = player.kombi.victangle - ANGLE_180
				player.awayviewtics = INT32_MAX
			else
				player.kombi.forceangle = camera.angle - ANGLE_180
				player.kombi.viccamzpos = player.mo.z + FRACUNIT*20
			end
        end
        if player.alreadyextended
        and kombi.trueExiting - player.exiting == kombi.resultsDelays.resultScreen
        then
            pk.hasResultsOpen = true
        end
    end
/*
	if mapheaderinfo[gamemap].nextlevel > 1100 then
		G_SetCustomExitVars(743, 1)
	end
*/
	if player.kombi.forceangle then
		player.drawangle = player.kombi.forceangle
	end


	if player.awayviewmobj and player.awayviewmobj.type == MT_ALTVIEWMAN then
		local verticalDist = (player.mo.z + 20 * FRACUNIT) - player.kombi.viccamzpos
		player.kombi.viccamzpos = $ + FixedMul(player.mo.momz, FRACUNIT * 3 / 6) + FixedMul(verticalDist, FRACUNIT * 2 / 5)

		if not player.kombi.victangle then player.kombi.victangle = player.drawangle end
		local intendedDist = (pk.currentPhase or 0) >= 3 and 192 or 96
		P_MoveOrigin(player.awayviewmobj, player.mo.x + cos(player.kombi.victangle) * intendedDist, player.mo.y + sin(player.kombi.victangle) * intendedDist, player.kombi.viccamzpos)

		local horizontalDist = R_PointToDist2(player.awayviewmobj.x, player.awayviewmobj.y, player.mo.x, player.mo.y)
		player.awayviewaiming = R_PointToAngle2(0, 0, horizontalDist, verticalDist)
	end

    if not pk.hasResultsOpen then return end
	if player.kombi.dontholdusup then return end

    -- first‐tick initialization
    if not pk.currentPhase then
        pk.currentPhase       = 1
		local category        = ((player.powers[pw_carry] == CR_NIGHTSMODE or player.powers[pw_carry] == CR_NIGHTSFALL) and mapheaderinfo[gamemap].bonustype == 0 and "nights") or categorymaps[mapheaderinfo[gamemap].bonustype] or "normal"
		local includeTreasure = K_GetSetting(player, "treasureScore")
		local stats = buildStatsForCategory(category, includeTreasure)
		
		-- Build keysList
		local keysList = {}
		for _, h in ipairs(header) do keysList[#keysList + 1] = h end
		for _, s in ipairs(stats) do keysList[#keysList + 1] = s end
		keysList[#keysList + 1] = footerKey
		
		pk.keysList = keysList
		pk.statCount = #stats
		pk.totalCount = #keysList
        pk.currentRevealCount = 0
        pk.lastRevealCount    = 0
		pk.missionClock       = 0
        pk.isDecrementing     = false
        pk.decrIndex          = #header + 1
		pk.ringDecrDelay      = TICRATE

        -- build raw and zero‑out total slot
        local raw = {
          time     = player.realtime,
          rings    = player.rings,
          treasure = player.wl4score or 0,
          enemysc  = pk.enemysc or player.enemysc or 0,
          timesc   = Y_GetTimeBonus(player.realtime),
          ringsc   = pk.ringsc  or player.rings*100,
          bosssc   = pk.bosssc  or player.bosssc   or 0,
		  lapsc    = player.totalmarebonuslap*1000 or 0,
          guardsc  = Y_GetGuardBonus(player.timeshit or 0),
          nightsc  = player.totalmarescore or 0,
		  linksc   = (player.maxlink - 1) * 100 or 0,
          totalsc  = pk[footerKey] or player[footerKey] or 0,
        }
        pk.valuesList = {}
        for i,k in ipairs(keysList) do
            pk.valuesList[i] = (k==footerKey) and 0 or raw[k]
        end

        return
    end

    local phase = pk.currentPhase
    local logic = phaseLogic[phase]

    -- If we haven’t yet triggered this phase, call its thinker as a TRIGGER
    if not pk.phaseTimer then
        if logic and logic.think then
            -- thinker should now return `true` when it’s ready to begin the timed part
            local ready = logic.think(player)
            if ready then
                pk.phaseTimer = resultsPhaseWaits[phase]
            end
        else
            -- no thinker? start immediately
            pk.phaseTimer = resultsPhaseWaits[phase]
        end
        return
    end

	local function forceExit(player)
		player.kombi.missionClock = 0
		player.kombi.currentPhase = nil
		player.kombi.dontholdusup = true
		player.kombi.hasResultsOpen = false
		if mapheaderinfo[gamemap].nextlevel > 1100 then
			player.exiting = 1
		else
			G_ExitLevel()
		end
	end

    -- Once the current phase returns TRUE, start counting down
	pk.phaseTimer = pk.phaseTimer - 1
	if pk.phaseTimer <= 0 then
		local cond = phaseTransCondits[phase]
		local okToAdvance = (not cond) or cond(player)

		if okToAdvance then
			-- Try to find a valid next phase with logic
			local nextPh = phase + 1
			while resultsPhaseWaits[nextPh] do
				local nextLogic = phaseLogic[nextPh]
				if nextLogic and (nextLogic.think or nextLogic.hud) then
					pk.currentPhase = nextPh
					pk.phaseTimer   = nil -- reset to run next phase's thinker
					return
				end
				nextPh = $ + 1
			end
		end

		-- If we couldn’t advance, or no valid phase was found
		forceExit(player)
	end
end)

---@param v videolib
---@param player player_t
local function SA1ResultsScreen(v, player)
    local pk = player.kombi
    if not pk.hasResultsOpen or not pk.currentPhase then return end

    -- call the HUD portion of the active phase
   phaseLogic[pk.currentPhase].hud(v, player)
end
customhud.AddItem("sa1intermission", "GeneralSA1", SA1ResultsScreen, "game", 10)