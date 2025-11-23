K_SetupFont("HLARL", 0, 4)

kombi.hints = {
	kombiTut = {
		jump = "Press {KJUMP} to jump! Press {KJUMP} to SPINJUMP!"
	}
}

local function resolveHintKeys(str, player)
	local commandToGC = {
		KFORWARD  = GC_FORWARD,
		KBACK     = GC_BACKWARD,
		KLEFT     = GC_STRAFELEFT,
		KRIGHT    = GC_STRAFERIGHT,
		KJUMP     = GC_JUMP,
		KFIRE     = GC_FIRE,
		KSPIN     = GC_SPIN,
		KCUSTOM1  = GC_CUSTOM1,
		KCUSTOM2  = GC_CUSTOM2,
		KCUSTOM3  = GC_CUSTOM3,
	}

	local function isButtonBind(keyname)
		for i = 0, NUM_GAMECONTROLS - 1 do
			if input.keyNumToName(input.gameControlToKeyNum(i)) == keyname then
				return true
			end
		end
		return false
	end

	return (str:gsub("{(.-)}", function(bindname)
		local gc = commandToGC[bindname]
		if gc then
			local keynum = input.gameControlToKeyNum(gc)
			local keyname = input.keyNumToName(keynum)
			if keyname and isButtonBind(keyname) then
				return string.upper(keyname)
			end
		end
		return "<UNBOUND>"
	end))
end

local function resolveHintPath(tbl, path)
	if not path then return nil end
	for key in path:gmatch("[^%.]+") do
		if type(tbl) ~= "table" then return tbl end
		tbl = rawget(tbl, key)
	end
	return tbl
end

local function doSigmaROBLOXHint(v, player)
	local scoreText = ""
/*
	if kombi.hurryup or kombi.metalTimer then
		local mins = kombi.timeleftmins
		local secs = kombi.timeleftsecs
		local cents = kombi.timeleftcents
		scoreText = "H-H-H-HURRY UP!!! Time left: " .. mins .. ":" .. secs .. "." .. cents
	else
*/
		scoreText = resolveHintPath(kombi.hints, player.kombi.hintPath)
		if scoreText then
			scoreText = resolveHintKeys(scoreText, player)
		end
	--end

	if scoreText == nil or scoreText == "" then return end

	v.drawFill(INT16_MIN, 0, UINT16_MAX, 8, 31|V_SNAPTOTOP)
	customhud.CustomFontString(v, FRACUNIT*160, -FRACUNIT, scoreText, "HLARL", V_SNAPTOTOP, "center", FRACUNIT/3, SKINCOLOR_SILVER)
end

customhud.AddItem("robloxhint", "GenericKombi", doSigmaROBLOXHint, "game", 2)