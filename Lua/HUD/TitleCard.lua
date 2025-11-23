customhud.SetupNumberFont("SALNUM", -1, 4);
customhud.SetupFont("SAFNT", -1, 4);
customhud.SetupFont("SASFT", 0, 4);

local cardlength = (2*TICRATE) + (NUMTRANSMAPS*2)
local screenwidth = 320;
local screenheight = 200;

-- get around stupid "can only be used in a level" warnings
local function isFuckingSpecialStage(mapnum)
	if (mapnum == nil)
		mapnum = gamemap;
	end

	if (modeattacking == ATTACKING_RECORD)
		return false;
	end

	if (mapnum >= sstage_start and mapnum <= sstage_end)
		return true;
	end

	if (mapnum >= smpstage_start and mapnum <= smpstage_end)
		return true;
	end

	return false;
end

local function sadxTitle(v, player, tick, endtime)
	if (player.bot) return; end
	if not (mapheaderinfo[gamemap].lvlttl) return; end
	if (mapheaderinfo[gamemap].levelflags & LF_NOTITLECARD) return; end
	if (tick < 0 or tick > cardlength) return; end

	local startx = screenwidth/2;
	local starty = 3*screenheight/4;

	local cardnum = 1;

	local color = SKINCOLOR_BLUE;
	if (player and player.valid)
		color = player.skincolor;

		if (player.charflags & SF_MACHINE)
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
	or color == SKINCOLOR_YELLOW)
		-- skincolors on the light orange/yellow ends of the spectrum get inverted shading!
		-- a tiny detail from sa1 tails that no one except me noticed!
		cardnum = $1+2;
	end

	local trans = 0;
	if (tick < NUMTRANSMAPS)
		trans = (NUMTRANSMAPS-tick) << V_ALPHASHIFT;
	elseif (tick > cardlength-NUMTRANSMAPS)
		trans = (tick - (cardlength-NUMTRANSMAPS)) << V_ALPHASHIFT;
	end

	if not (mapheaderinfo[gamemap].actnum)
		cardnum = $1+1;
	end

	local sub = "ACTION STAGE";
	if (#(mapheaderinfo[gamemap].subttl) > 0)
		sub = string.upper(mapheaderinfo[gamemap].subttl);
	elseif (mapheaderinfo[gamemap].levelflags & LF_WARNINGTITLE)
		sub = "BOSS STAGE";
	elseif (isFuckingSpecialStage())
		sub = "SPECIAL STAGE";
	elseif (maptol & TOL_NIGHTS)
		sub = "NiGHTS STAGE";
	elseif (circuitmap)
		sub = "CIRCUIT STAGE";
	elseif K_IsHub(true)
		sub = "ADVENTURE FIELD";
	end

	local card = v.cachePatch("SATCARD"..cardnum);

	v.draw(
		startx, starty,
		card,
		V_PERPLAYER|trans,
		v.getColormap(TC_DEFAULT, color)
	);

	if (mapheaderinfo[gamemap].actnum)
		customhud.CustomNum(v,
			startx-88, starty-8,
			mapheaderinfo[gamemap].actnum,
			"SALNUM", nil,
			V_PERPLAYER|trans,
			"center"
		);

		local ttllength = customhud.CustomFontStringWidth(v,
			mapheaderinfo[gamemap].lvlttl,
			"SAFNT"
		);

		if (ttllength > 168)
			if (ttllength > 212)
				local diff = ttllength - (screenwidth-108);
				customhud.CustomFontString(v,
					startx-52-diff, starty-10,
					mapheaderinfo[gamemap].lvlttl,
					"SAFNT",
					V_PERPLAYER|trans,
					"left"
				);
			else
				customhud.CustomFontString(v,
					startx-52, starty-10,
					mapheaderinfo[gamemap].lvlttl,
					"SAFNT",
					V_PERPLAYER|trans,
					"left"
				);
			end
		else
			customhud.CustomFontString(v,
				startx+32, starty-10,
				mapheaderinfo[gamemap].lvlttl,
				"SAFNT",
				V_PERPLAYER|trans,
				"center"
			);
		end

		local sublength = customhud.CustomFontStringWidth(v,
			sub,
			"SASFT"
		);

		if (sublength > 120)
			if (sublength > 214)
				local diff = sublength - (screenwidth-106);
				customhud.CustomFontString(v,
					startx-54-diff, starty+6,
					sub,
					"SASFT",
					V_PERPLAYER|trans,
					"left"
				);
			else
				customhud.CustomFontString(v,
					startx-54, starty+6,
					sub,
					"SASFT",
					V_PERPLAYER|trans,
					"left"
				);
			end
		else
			customhud.CustomFontString(v,
				startx+5, starty+6,
				sub,
				"SASFT",
				V_PERPLAYER|trans,
				"center"
			);
		end
	else
		customhud.CustomFontString(v,
			startx, starty-10,
			mapheaderinfo[gamemap].lvlttl,
			"SAFNT",
			V_PERPLAYER|trans,
			"center"
		);
		customhud.CustomFontString(v,
			startx, starty+6,
			sub,
			"SASFT",
			V_PERPLAYER|trans,
			"center"
		);
	end
end

customhud.SetupItem("stagetitle", "GenericSA1", sadxTitle);