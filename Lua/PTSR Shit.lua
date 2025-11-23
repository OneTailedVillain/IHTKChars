/*	local clocktype = CV_FindVar("timerres") -- Get the ConVar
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

		local clockScale = getClockSize(kombi.animationClock)

		local yoffset = 0
		if kombi.outtatimegong then
			yoffset = coinTics * -7 * FRACUNIT
		elseif kombi.animationClock >= letgoby - hurryuptimermoveoffset
			yoffset = ease.linear(min(FixedDiv(kombi.animationClock - (letgoby - hurryuptimermoveoffset), hurryuptimermoveoffset), FRACUNIT), ((100 - 8) * FRACUNIT) - baseY, 0)
		else
			yoffset = ((100 * FRACUNIT) - baseY) + (-8 * clockScale)
		end
		local frame   = ((player.wl4kombitime) / 3) % 6 or 0
		local clr     = getTimeColor(kombi.disptime)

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

	customhud.SetupItem("PTSR:DEFAULT:BAR", "KombiWL4", WL4HUD_KeroClock)*/