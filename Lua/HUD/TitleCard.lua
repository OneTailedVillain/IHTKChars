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

local function CustomFontStringWidth(v, str, fontName)
	return getFontWidth(v, fontName, 1, str)
end

customhud.SetupNumberFont("SALNUM", -1, 4);

local cardlength = (2*TICRATE) + (NUMTRANSMAPS*2)
local screenwidth = 320;
local screenheight = 200;

-- get around stupid "can only be used in a level" warnings
local function isFuckingSpecialStage(mapnum)
	if (mapnum == nil) then
		mapnum = gamemap;
	end

	if (modeattacking == ATTACKING_RECORD) then
		return false;
	end

	if (mapnum >= sstage_start and mapnum <= sstage_end) then
		return true;
	end

	if (mapnum >= smpstage_start and mapnum <= smpstage_end) then
		return true;
	end

	return false;
end

---@param v videolib
---@param player player_t
local function sadxTitle(v, player, tick, endtime)
	if (player.bot) then return; end
	if not (mapheaderinfo[gamemap].lvlttl) then return; end
	if (mapheaderinfo[gamemap].levelflags & LF_NOTITLECARD) then return; end
	if (tick < 0 or tick > cardlength) then return; end

	local startx = screenwidth/2;
	local starty = 3*screenheight/4;

	local cardnum = 1;

	local color = SKINCOLOR_BLUE;
	if (player and player.valid) then
		color = player.skincolor;

		if (player.charflags & SF_MACHINE) then
			-- Robots get a grey title (for Gamma)
			color = SKINCOLOR_SILVER;
		end
	end

	if (color == SKINCOLOR_YOGURT
	or color == SKINCOLOR_TAN
	or color == SKINCOLOR_PEACHY
	or color == SKINCOLOR_SUNSET
	or color == SKINCOLOR_APRICOT
	or color == SKINCOLOR_ORANGE
	or color == SKINCOLOR_GOLD
	or color == SKINCOLOR_YELLOW) then
		-- skincolors on the light orange/yellow ends of the spectrum get inverted shading!
		-- a tiny detail from sa1 tails that no one except me noticed!
		cardnum = $1+2;
	end

	local trans = 0;
	if (tick < NUMTRANSMAPS) then
		trans = (NUMTRANSMAPS-tick) << V_ALPHASHIFT;
	elseif (tick > cardlength-NUMTRANSMAPS) then
		trans = (tick - (cardlength-NUMTRANSMAPS)) << V_ALPHASHIFT;
	end

	if not (mapheaderinfo[gamemap].actnum) then
		cardnum = $1+1;
	end

	local sub = "ACTION STAGE";
	if (#(mapheaderinfo[gamemap].subttl) > 0) then
		sub = string.upper(mapheaderinfo[gamemap].subttl);
	elseif (mapheaderinfo[gamemap].levelflags & LF_WARNINGTITLE) then
		sub = "BOSS STAGE";
	elseif (isFuckingSpecialStage()) then
		sub = "SPECIAL STAGE";
	elseif (maptol & TOL_NIGHTS) then
		sub = "NiGHTS STAGE";
	elseif (circuitmap) then
		sub = "CIRCUIT STAGE";
	elseif K_IsHub(true) then
		sub = "ADVENTURE FIELD";
	end

	local card = v.cachePatch("SATCARD"..cardnum);

	v.draw(
		startx, starty,
		card,
		V_PERPLAYER|trans,
		v.getColormap(TC_DEFAULT, color)
	);

	if (mapheaderinfo[gamemap].actnum) then
		customhud.CustomNum(v,
			startx-88, starty-8,
			mapheaderinfo[gamemap].actnum,
			"SALNUM", nil,
			V_PERPLAYER|trans,
			"center"
		);

		local ttllength = CustomFontStringWidth(v,
			mapheaderinfo[gamemap].lvlttl,
			"SAFNT"
		);

		if (ttllength > 168) then
			if (ttllength > 212) then
				local diff = ttllength - (screenwidth-108);
				CustomFontString(v,
					startx-52-diff, starty-10,
					mapheaderinfo[gamemap].lvlttl,
					"SAFNT",
					V_PERPLAYER|trans,
					"left"
				);
			else
				CustomFontString(v,
					startx-52, starty-10,
					mapheaderinfo[gamemap].lvlttl,
					"SAFNT",
					V_PERPLAYER|trans,
					"left"
				);
			end
		else
			CustomFontString(v,
				startx+32, starty-10,
				mapheaderinfo[gamemap].lvlttl,
				"SAFNT",
				V_PERPLAYER|trans,
				"center"
			);
		end

		local sublength = CustomFontStringWidth(v,
			sub,
			"SASFT"
		);

		if (sublength > 120) then
			if (sublength > 214) then
				local diff = sublength - (screenwidth-106);
				CustomFontString(v,
					startx-54-diff, starty+6,
					sub,
					"SASFT",
					V_PERPLAYER|trans,
					"left"
				);
			else
				CustomFontString(v,
					startx-54, starty+6,
					sub,
					"SASFT",
					V_PERPLAYER|trans,
					"left"
				);
			end
		else
			CustomFontString(v,
				startx+5, starty+6,
				sub,
				"SASFT",
				V_PERPLAYER|trans,
				"center"
			);
		end
	else
		CustomFontString(v,
			startx, starty-10,
			mapheaderinfo[gamemap].lvlttl,
			"SAFNT",
			V_PERPLAYER|trans,
			"center"
		);
		CustomFontString(v,
			startx, starty+6,
			sub,
			"SASFT",
			V_PERPLAYER|trans,
			"center"
		);
	end
end

customhud.SetupItem("stagetitle", "GenericSA1", sadxTitle);