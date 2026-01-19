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

kombi.hints = {
	kombiTut = {
		jump = "Press {KJUMP} to jump! Press {KJUMP} to SPINJUMP!"
	}
}

---Function to resolve certain "key" strings
---@param str string
---@param player player_t
---@return string|boolean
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

---@param tbl table
---@param path string
---@return string
local function resolveHintPath(tbl, path)
	if not path then return "" end
	for key in path:gmatch("[^%.]+") do
		if type(tbl) ~= "table" then return tbl end
		tbl = rawget(tbl, key)
	end
	return tbl
end

---@param v videolib
---@param player player_t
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
	CustomFontString(v, FRACUNIT*160, -FRACUNIT, scoreText, "HLARL", V_SNAPTOTOP, "center", FRACUNIT/3, SKINCOLOR_SILVER)
end

customhud.AddItem("robloxhint", "GenericKombi", doSigmaROBLOXHint, "game", 2)