local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end

SafeFreeSlot("SPR2_VICT", "S_PLAY_KOMBI_VICTLAND", "S_PLAY_KOMBI_VICTPOSE", "S_PLAY_KOMBI_VICTPOSE_HOLD")

states[S_PLAY_KOMBI_VICTLAND] = {
	sprite = SPR_PLAY,
	frame = SPR2_VICT,
	tics = TICRATE/2,
	nextstate = S_PLAY_KOMBI_VICTPOSE
	
}

states[S_PLAY_KOMBI_VICTPOSE] = {
	sprite = SPR_PLAY,
	frame = SPR2_VICT|FF_ANIMATE,
	tics = (2*3) - 1,
	var1 = 1,
	var2 = 3,
	nextstate = S_PLAY_KOMBI_VICTPOSE_HOLD
	
}

states[S_PLAY_KOMBI_VICTPOSE_HOLD] = {
	sprite = SPR_PLAY,
	frame = SPR2_VICT,
	tics = -1,
	nextstate = S_PLAY_KOMBI_VICTPOSE
	
}

/*
Kombi:
	Frame 0 = landing
	Frame ... = SSBB Sonic's pose
*/

local function getWords(str)
    local words = {}
    local i = 1
    local len = #str

    while i <= len do
        -- Skip any leading whitespace
        while i <= len and str:sub(i, i):match("%s") do
            i = i + 1
        end
        if i > len then break end

        local c = str:sub(i, i)
        if c == '"' or c == "'" then
            -- Quoted word
            local quoteChar = c
            local j = i + 1
            -- Find the next matching quote
            while j <= len and str:sub(j, j) ~= quoteChar do
                j = j + 1
            end
            -- Extract everything inside the quotes (excluding the quote characters themselves)
            local word = str:sub(i + 1, j - 1)
            table.insert(words, word)
            -- Move index past the closing quote
            i = j + 1
        else
            -- Unquoted word: read until the next whitespace
            local j = i
            while j <= len and not str:sub(j, j):match("%s") do
                j = j + 1
            end
            local word = str:sub(i, j - 1)
            table.insert(words, word)
            i = j
        end
    end

    return words
end

local baseCmds = {
	-- Roblox "/e[mote]"
	["/e"] = function(player, emote)
		if not emote then return end
		if not player then return end
		local emotes = {
			victory = function(player)
				player.kombi.victstate = true
				player.kombi.victclock = 0
			end,
			emote = function(player)
				player.kombi.victstate = true
				player.kombi.victclock = 0
			end,
		}
		if not emotes then return end
		if not emotes[emote] then return end
		emotes[emote](player)
		return true
	end
}

addHook("PlayerMsg", function(player, _, _, msg)
	local command = getWords(msg)
	if not command[1] then return end

	local cmdName = command[1]
	local handler = baseCmds[cmdName]

	if handler then
		-- Pass player and all arguments after the command itself
		return handler(player, unpack(command, 2))
	end
end)

kombi.victoryThinkers = $ or {}

kombi.victoryThinkers.kombi = {
	onLand = function(player)
		player.mo.state = S_PLAY_KOMBI_VICTLAND
		player.panim = PA_IDLE
		player.kombi.victstate = false
	end,
	[3] = function(player)
		P_SetObjectMomZ(player.mo, 8*FRACUNIT)
		player.kombi.forceHover = true
		player.kombi.hoverframes = TICRATE
		player.mo.state = S_PLAY_JUMP
	end,
	[12] = function(player)
		player.mo.state = S_PLAY_KMBI_COOLPOSE
		player.mo.frame = F
	end
}

---@param player player_t
addHook("PlayerThink", function(player)
	if not player.kombi then return end
	if not player.kombi.victstate then return end

	local curFunc
	if (player.mo.eflags & MFE_JUSTHITFLOOR) then
		curFunc = kombi.victoryThinkers[player.mo.skin].onLand
	else
		curFunc = kombi.victoryThinkers[player.mo.skin][player.kombi.victclock]
	end

	if player.kombi.victclock == 0 then
		local bt = mapheaderinfo[gamemap].bonustype
		local sound = (bt==1) and kombi.victoryQuotes[player.mo.skin].bvic or kombi.victoryQuotes[player.mo.skin].vict
		if sound then
			S_StartSound(player.realmo, sound)
		end
	end

	if curFunc then
		curFunc(player)
	end

	player.kombi.victclock = $ + 1
end)