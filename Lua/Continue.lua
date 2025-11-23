-- Sonic 1-styled Continue screen; made by IHTK.

local top, bottom, vpad, hpad = 15, 180, 5, 2
local timeleft

hud.add(function(v, player, x, y, scale, skin, sprite2, frame, rotation, color, ticker, continuing)
	local time = (11 * TICRATE) + 8 - ticker
	local cache = v.cachePatch
	local cmap = function(...) return v.getColormap(...) end

	v.drawFill()
	S_ChangeMusic("s1cont")
	v.draw(160, bottom, cache("CONTSPOTGREEN"), nil, cmap(nil, SKINCOLOR_PURPLE))

	if not continuing then
		local patch, ypos
		if time < TICRATE * 2 / 3 then
			-- THIS PHASE is used for the "falling phase"!! Remove this conditional if that aint your jam
			patch = v.getSprite2Patch(skin, SPR2_FALL, false, A, ((ticker / 2) % 8) + 1)
			ypos = ease.linear(FixedDiv(time, TICRATE * 2 / 3), 0, bottom * FRACUNIT)
		else
			patch = v.getSprite2Patch(skin, sprite2, false, frame, rotation)
			ypos = bottom * FRACUNIT
		end
		timeleft = ticker / TICRATE -- Constantly set this every tic in the event that we actually continue
		v.drawScaled(x, ypos, scale, patch, nil, cmap(skin, color))
	else
		local patch, flip, xpos = nil, nil, x
		if ticker <= 2 then
			patch, flip = v.getSprite2Patch(skin, SPR2_FALL, false, A, 7)
		elseif ticker <= TICRATE / 2 then
			patch, flip = v.getSprite2Patch(skin, SPR2_WALK, false, ticker / 2 % skins[skin].sprites[SPR2_WALK].numframes, 7)
		else
			patch, flip = v.getSprite2Patch(skin, SPR2_RUN_, false, ticker / 2 % skins[skin].sprites[SPR2_RUN_].numframes, 7)
			if ticker > TICRATE * 2 then
				xpos = ease.linear(FixedDiv(ticker - TICRATE * 2, 104 - TICRATE * 2), 160 * FRACUNIT, (320 + (patch.width + patch.leftoffset) * 3 / 2) * FRACUNIT)
			end
		end
		v.drawScaled(xpos, bottom * FRACUNIT, scale, patch, flip and V_FLIP or nil, cmap(skin, color))
	end

	local yp = top
	v.draw(160, yp, cache("S1CONTINUETEXT"))
	yp = yp + cache("S1CONTINUETEXT").height + vpad

	local contpatch = v.getSprite2Patch(skin, SPR2_XTRA, false, C, 0)
	local start_x = 160 - ((player.continues - 1) * (contpatch.width + hpad) / 2)
	for i = 0, player.continues - 1 do
		if i > 0 or not continuing or (ticker % 2 == 1) then
			v.draw(start_x + i * (contpatch.width + hpad), yp + contpatch.topoffset, contpatch, nil, cmap(skin, color))
		end
	end

	yp = yp + contpatch.height + vpad
	v.draw(136, yp, cache("S1CONTINUENUMS"))
	for i = 0, 1 do
		local frame = (timeleft or 0) / (10 ^ i) % 10
		v.draw(160 - (i * 8), yp, cache("S1CONTINUENUM" .. frame))
	end
	v.draw(168, yp, cache("S1CONTINUENUMS"))

	return true
end, "continue")