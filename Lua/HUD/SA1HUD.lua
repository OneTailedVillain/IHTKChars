kombi.SA1HUD = {
	scale = FRACUNIT * 1 / 2,
	smallFontSpacing = 19 * FRACUNIT,
}

local function scaledOffset(pixels, scale)
	scale = $ or kombi.SA1HUD.scale
	return FixedMul(pixels, scale)
end

-- Helper: draw a single digit/char patch and return the x-offset used and the trueScale used.
local function drawDigit(v, xpos, ypos, scale, digit, color, flags, translation, forcescale)
	local patch = v.cachePatch("DCNUM" .. digit)
	scale = scale or 1
	if not patch then return 0, scale end

	local trueScale = FixedMul(scale * FRACUNIT, kombi.SA1HUD.scale)
	local trueTranslation
	if type(translation) == "string" then
		trueTranslation = v.getColormap(nil, color, translation)
	else
		trueTranslation = translation
	end

	v.drawScaled(xpos, ypos, trueScale, patch, flags, trueTranslation)

	local patchWidth = patch.width or 8 -- fallback if width isn't defined
	local offset = FixedMul(patchWidth * FRACUNIT, trueScale)
	return offset, trueScale
end

-- Helper: draw a numeric string (time/score/rings). Accepts either world coordinates or FRACUNIT-scaled positions.
-- Returns the final x position after drawing and the last used scale.
local function drawTimerDigits(v, xpos_in, ypos_in, timeValue, color, size, flags, translation, forcescale)
	local xpos = (xpos_in < FRACUNIT) and (xpos_in * FRACUNIT) or xpos_in
	local ypos = (ypos_in < FRACUNIT) and (ypos_in * FRACUNIT) or ypos_in
	local timeStr = tostring(timeValue)
	local curFlags = flags or (V_SNAPTOTOP | V_PERPLAYER)
	local offset, finalSize
	for i = 1, #timeStr do
		local char = timeStr:sub(i, i)
		offset, finalSize = drawDigit(v, xpos, ypos, size, char, color, curFlags, translation, forcescale)
		xpos = xpos + offset
	end
	return xpos, finalSize
end

local function drawNumberWithLeadingTranslation(v, xpos_in, ypos_in, numberStr, color, size, flags, translation, leadTranslation, forcescale)
	local xpos = (xpos_in < FRACUNIT) and (xpos_in * FRACUNIT) or xpos_in
	local ypos = (ypos_in < FRACUNIT) and (ypos_in * FRACUNIT) or ypos_in
	local curFlags = flags or (V_SNAPTOTOP | V_PERPLAYER)
	local offset, finalSize

	-- find first non-zero digit
	local firstNonZero = nil
	for i = 1, #numberStr do
		if numberStr:sub(i,i) ~= "0" then
			firstNonZero = i
			break
		end
	end
	-- If all zeros, treat the last digit as the "actual" place (ones place).
	if not firstNonZero then
		firstNonZero = #numberStr
	end

	for i = 1, #numberStr do
		local char = numberStr:sub(i, i)
		local useTranslation = nil
		if i < firstNonZero and leadTranslation then
			-- this is a leading place left of the actual number place
			useTranslation = leadTranslation
		else
			useTranslation = translation
		end
		offset, finalSize = drawDigit(v, xpos, ypos, size, char, color, curFlags, useTranslation, forcescale)
		xpos = xpos + offset
	end
	return xpos, finalSize
end

local clocktype = CV_FindVar("timerres")

-- Helper: common base positions & spacing
local function getBasePositions()
	local spacing = FixedMul(kombi.SA1HUD.smallFontSpacing, kombi.SA1HUD.scale)
	local baseXPos = 10 * FRACUNIT
	return baseXPos, spacing, kombi.SA1HUD.scale
end

---@param v videolib
---@param player player_t
local function SA1Score(v, player)
	if K_IsSpecialStage(player) then return end
	local baseXPos, spacing = getBasePositions()
	local score = string.format("%08d", player.score or 0)
	--v.drawScaled(baseXPos, 10 * FRACUNIT, kombi.SA1HUD.scale, v.cachePatch("SA1HUDSCORE"), V_SNAPTOTOP|V_SNAPTOLEFT)
	drawNumberWithLeadingTranslation(v, baseXPos, 10 * FRACUNIT, score, nil, nil, V_SNAPTOTOP|V_SNAPTOLEFT, nil, "HalfBrightnessBWMap")
end

---@param v videolib
---@param player player_t
local function SA1Time(v, player)
	if K_IsSpecialStage(player) then return end
	local baseXPos, spacing = getBasePositions()
	-- TODO: Add this to the menu!!

	local timeStr
	if clocktype.value == 0 then
		-- Classic
		timeStr = string.format("%02d", G_TicsToMinutes(player.realtime)) .. "C" .. string.format("%02d", G_TicsToSeconds(player.realtime))
	elseif clocktype.value == 3 then
		-- Tics (use leading-place translation)
		timeStr = string.format("%06d", player.realtime)
	else
		-- Mania/Centiseconds
		timeStr = string.format("%02d", G_TicsToMinutes(player.realtime)) .. "C" .. string.format("%02d", G_TicsToSeconds(player.realtime)) .. "C" .. string.format("%02d", G_TicsToCentiseconds(player.realtime))
	end

	v.drawScaled(baseXPos, 10 * FRACUNIT + spacing, kombi.SA1HUD.scale, v.cachePatch("SA1HUDTIME"), V_SNAPTOTOP|V_SNAPTOLEFT)

	-- Draw numeric part:
	local drawX = baseXPos + scaledOffset(FRACUNIT * 48)
	local drawY = 10 * FRACUNIT + spacing

	if clocktype.value == 3 then
		drawNumberWithLeadingTranslation(v, drawX, drawY, timeStr, nil, nil, V_SNAPTOTOP|V_SNAPTOLEFT, nil, "HalfBrightnessBWMap")
	else
		drawTimerDigits(v, drawX, drawY, timeStr, 0, 1, V_SNAPTOTOP|V_SNAPTOLEFT)
	end
end

---@param v videolib
---@param player player_t
local function SA1Rings(v, player)
	if K_IsSpecialStage(player) then return end
	local baseXPos, spacing = getBasePositions()

	-- do red flashing effect when no rings
	local translation
	if player.rings <= 0 then
		local s = sin(leveltime * 8 * ANG1)
		local redfade = 1 + (((s + FRACUNIT) * 9) / (2 * FRACUNIT))
		redfade = max(1, min(redfade, 10))
		translation = v.getColormap(nil, nil, "REDFADE" .. redfade)
	end

	local rings = string.format("%03d", player.rings or 0)
	v.drawScaled(baseXPos, 10 * FRACUNIT + spacing, kombi.SA1HUD.scale, v.cachePatch("SA1HUDRINGS"), V_SNAPTOTOP|V_SNAPTOLEFT)

	if clocktype.value == 2 then
		baseXPos = $ + scaledOffset(FRACUNIT * 48)
	end

	drawTimerDigits(v, baseXPos + scaledOffset(FRACUNIT * 63 / 2), 10 * FRACUNIT + (spacing * 2), rings, 0, 1, V_SNAPTOTOP|V_SNAPTOLEFT, translation)
end

local REF_ICON_PX = 32

---@param v videolib
---@param player player_t
local function SA1Lives(v, player)
	if K_IsSpecialStage(player) then return end
    local baseXPos, spacing, scale = getBasePositions()

    -- get the sprite patch
    local patch = v.getSprite2Patch(player.realmo.skin, SPR2_XTRA, false, A)
    if not patch then return end

	local lifeTranslation = v.getColormap(player.realmo.skin, player.realmo.color or SKINCOLOR_GREEN)

    local iconW, iconH = patch.width, patch.height

    local drawScale = scale

    if REF_ICON_PX and iconH > 0 then
        local ref_fp = REF_ICON_PX * FRACUNIT
        local icon_h_fp = iconH * FRACUNIT
        local normFactor = FixedDiv(ref_fp, icon_h_fp)
        drawScale = FixedMul(scale, normFactor)
    end

    -- compute vertical position: center the icon on the intended baseline (190)
    local baseline_y = 180 * FRACUNIT

    local half_h = iconH * FRACUNIT / 2
    local y_offset = scaledOffset(half_h, drawScale)

    local draw_y = baseline_y - y_offset

    -- compute draw x (use your existing baseXPos and any horizontal offset logic)
    local draw_x = baseXPos

    v.drawScaled(draw_x, draw_y, drawScale, patch, V_SNAPTOBOTTOM|V_SNAPTOLEFT, lifeTranslation)

    -- draw the lives digits to the right of the icon
    local digits_x = draw_x + scaledOffset((iconW + 4) * FRACUNIT, scale)
    local lives = string.format("%02d", abs(player.lives or 0))

    drawTimerDigits(v,
        digits_x,
        baseline_y,
        lives,
		0,
		1,
		V_SNAPTOBOTTOM|V_SNAPTOLEFT)
end

local function SA1EmeraldHunt(v, player)
	if K_IsSpecialStage(player) then return end
    local baseXPos, spacing = getBasePositions()
	v.drawScaled(baseXPos, 160 * FRACUNIT, kombi.SA1HUD.scale, v.cachePatch("emerader0"), V_SNAPTOBOTTOM)
end

customhud.AddItem("score", "GenericSA1", SA1Score, "game", 2)
customhud.AddItem("time",  "GenericSA1", SA1Time,  "game", 2)
customhud.AddItem("rings", "GenericSA1", SA1Rings, "game", 2)
customhud.AddItem("lives", "GenericSA1", SA1Lives, "game", 2)
-- Stupid... item hunt field... being hardcoded to always be on for no reason...
-- customhud.AddItem("itemhunt", "GenericSA1", SA1EmeraldHunt, "game", 2)

local SA2Bonuses = {
	{"Good!", SKINCOLOR_SAPPHIRE},
	{"Nice!", SKINCOLOR_SKY},
	{"Great!", SKINCOLOR_AQUA},
	{"Jammin'!", SKINCOLOR_PERIDOT},
	{"Cool!", SKINCOLOR_YELLOW},
	{"Radical!", SKINCOLOR_SUNSET},
	{"Tight!", SKINCOLOR_ORANGE},
	{"Awesome!", SKINCOLOR_FLAME},
	{"Extreme!", SKINCOLOR_MAGENTA},
	{"Perfect!", true},
}

local perfectColors = {
	SKINCOLOR_SAPPHIRE,
	SKINCOLOR_AQUA,
	SKINCOLOR_SKY,
	SKINCOLOR_PERIDOT,
	SKINCOLOR_YELLOW,
	SKINCOLOR_SUNSET,
	SKINCOLOR_ORANGE,
	SKINCOLOR_FLAME,
	SKINCOLOR_MAGENTA,
	SKINCOLOR_GREEN, -- still haven't done these lmao
	SKINCOLOR_GREEN
};

local coolBonuses = {100,200,300,400,500,600,800,1000,1500,2000}

---@param v videolib
---@param player player_t
hud.add(function(v, player)
    if not player.mo then return end
    
    local baseXPos, spacing = getBasePositions()
    local kmbibonusypos = 10
    
    -- Helper function to draw a bonus string
    local function drawBonusString(text, xpos, ypos, bonusType, rainbow)
        for i = 1, text:len() do
            local patch = cachePatch(v, "GMSFT"..text:byte(i,i))
            local flags = V_SNAPTOLEFT|V_SNAPTOTOP|V_PERPLAYER
            
            if rainbow then
                local colorIndex = ((i + (leveltime/4)) % 11) + 1
                v.draw(xpos, ypos, patch, flags, v.getColormap(nil, perfectColors[colorIndex]))
            else
                v.draw(xpos, ypos, patch, flags, v.getColormap(nil, SA2Bonuses[bonusType][2]))
            end
            
            xpos = xpos + patch.width
        end
        return xpos
    end
    
    -- Process each bonus
    for k, b in ipairs(player.kombi.bonuses or {}) do
        local bonusType = b.btype
        local isRainbow = SA2Bonuses[bonusType][2] == true
        local yPosition = kmbibonusypos + (spacing * 3 / FRACUNIT)
        
        if b.bclock > TICRATE then
            local bonusText = tostring(coolBonuses[bonusType])
            drawBonusString(bonusText, 10, yPosition, bonusType, isRainbow)
        else
            local bonusText = SA2Bonuses[bonusType][1]
            local xOffset = (10 + (TICRATE/2)*8) - (min(b.bclock, TICRATE/2) * 8)
            drawBonusString(bonusText, xOffset, yPosition, bonusType, isRainbow)
        end
        
        kmbibonusypos = kmbibonusypos + 8
    end
end)