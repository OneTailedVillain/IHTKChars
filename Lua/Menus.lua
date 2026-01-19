---@diagnostic disable: inject-field
-- Default settings
local defaultKombiOptions = {
	enablePeeloutAnimation = 1,
	pauseTimerOnHurryUp = 1,
	startHealthWL4 = 0,
	useCustomBuildFX = 0,
	treasureOn = 1,
	maxRingDrop = 20,
	treasureScore = 1,
	tynkerUsesGusst = 1,
	enableBonking = 0,
	shaydeAbilitySet = -1,
	springBehavior = 3,
	treasureLifetime = 30,
	enableShoulderBash = 1,
	enableTransformations = 1,
	instantWallKick = 0,
	sa1SpringBehavior = 1,
	enableHealthSystem = 1,
	cdTwirl = 1,
	cdStyleFX = 0,
	treasureDropAmount = 400,
	enableLightSpeedDash = 1,
	sonicAdventureTracks = 1,
	jingleStyle = -1,
	buttonPromptToggles = 15,
	superThemeStyle = -1,
	spindashBehavior = 1,
	disableNotifier = 0,
	maxHealthWL4 = 8,
	maxHealthWLSI = 5,
	enableFrogSwitch = 0,
}

local KOMBI_OPTION_KEYS = {}
for k in pairs(defaultKombiOptions) do
	table.insert(KOMBI_OPTION_KEYS, k)
end
table.sort(KOMBI_OPTION_KEYS)

local function splitCSV(s)
	if not s or s == "" then return {} end
	local t = {}
	for token in s:gmatch("([^,]*),?") do
		-- gmatch above returns one extra empty capture at end?? why
		-- deal with that and break if string empty and last char was not comma
		if token == "" and #t >= #KOMBI_OPTION_KEYS then break end
		table.insert(t, token)
	end
	return t
end

local function serializeOptions(tbl)
	local out = {}
	for _, key in ipairs(KOMBI_OPTION_KEYS) do
		local v = tbl and tbl[key]
		if v == nil then
			v = defaultKombiOptions[key]
		end
		-- encode nil as empty string so positions remain aligned
		if v == nil then
			out[#out+1] = ""
		else
			out[#out+1] = tostring(v)
		end
	end
	return table.concat(out, ",")
end

local function deserializeOptions(payload)
	local parts = splitCSV(payload)
	local out = {}
	for i, key in ipairs(KOMBI_OPTION_KEYS) do
		local part = parts[i]
		if part ~= nil and part ~= "" then
			-- attempt to coerce to number if default is a number
			local defaultVal = defaultKombiOptions[key]
			if type(defaultVal) == "number" then
				local attempt = tonumber(part)
				print(key)
				print(type(defaultVal), type(part), attempt)
				if attempt == nil then
					print("Attempt to coerce " .. part .. " into number failed!")
					attempt = defaultVal
				end
				out[key] = attempt
			else
				out[key] = part
			end
		else
			out[key] = defaultKombiOptions[key]
		end
	end
	return out
end

local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end
SafeFreeSlot(
"sfx_kmenu1", "sfx_kmenu2", "sfx_kmenu3"
)

local function valid(mo)
	return mo and mo.valid
end

-- Global file path constant
local KOMBI_OPTIONS_FILE = "client/kombioptions.dat"

-- Load/save wrapper
rawset(_G, "loadOptions", function(player)
	if not player then return end
	if player != consoleplayer then return end
	return loadTableFromFile(KOMBI_OPTIONS_FILE, defaultKombiOptions)
end)

rawset(_G, "saveOptions", function(player)
	if not player or not player.kombioptions then return end
	if player != consoleplayer then return end
	saveTableToFile(KOMBI_OPTIONS_FILE, player.kombioptions, player)
end)

COM_AddCommand("ko", function(player, payload)
	-- $ is the command-arg placeholder in this environment
	payload = $ or ""
	if payload == "" then
		-- nothing to do
		return
	end

	-- parse and assign to this player's kombioptions
	player.kombioptions = deserializeOptions(payload)

	-- Only consoleplayer writes to disk
	if player == consoleplayer then
		saveOptions(player)
	end
end)

-- Hook to load options on start
addHook("PlayerThink", function(player)
	if not valid(player) then return end
	if player ~= consoleplayer then return end
	if player.kombioptions then return end
	if player._kombiOptionsTried then return end

	player._kombiOptionsTried = true

	local options = loadOptions(player)
	if not options then return end

	if multiplayer then
		-- We are in MULTIPLAYER, which entails resynchs up the ass if we don't
		-- load our options through NetXCmd
		COM_BufInsertText(player, "ko " .. serializeOptions(options))
	else
		player.kombioptions = options
	end
end)

-- Sets a single option directly
rawset(_G, "K_SetOption", function(player, optionName, value)
	if not player.kombioptions then
		if multiplayer then
			print("TODO: NETSAFE ON-DEMAND OPTION LOADING!")
		else
			player.kombioptions = loadTableFromFile(KOMBI_OPTIONS_FILE, defaultKombiOptions)
		end
	end
	player.kombioptions[optionName] = value
	saveOptions(player)
end)

-- Sets a skin-specific option within a table of options
rawset(_G, "K_SetCharOption", function(player, optionName, value)
	if not player.kombioptions then
		if multiplayer then
			print("TODO: NETSAFE ON-DEMAND OPTION LOADING!")
		else
			player.kombioptions = loadTableFromFile(KOMBI_OPTIONS_FILE, defaultKombiOptions)
		end
	end

	local skin = player.mo and player.mo.skin
	if not skin then return end

	player.kombioptions[optionName] = type(player.kombioptions[optionName]) == "table" and player.kombioptions[optionName] or {}
	player.kombioptions[optionName][skin] = value

	saveOptions(player)
end)

local sasounds = true

COM_AddCommand("k_menu", function(player)
	if not player then
		return
	end
	player.inkombimenu = $ != true
	if player.inkombimenu then
		if sasounds then
			S_ChangeMusic("sa1opt", true, player)
		else
			S_ChangeMusic("_s2opt", true, player)
		end
		K_PauseMomentum(player)
		if sasounds then
			S_StartSound(nil, sfx_kmenu1, player)
		end
	else
		COM_BufInsertText(player, "tunes -default")
		K_ResumeMomentum(player)
		if sasounds then
			S_StartSound(nil, sfx_kmenu3, player)
		end
	end
end)

COM_AddCommand("k_illyourself", function(player)
	if not (player and player.mo) then
		CONS_Printf(player,"Can't do that right now.")
		return
	end
	P_KillMobj(player.mo, player.mo, player.mo, DMG_SPECTATOR|DMG_CANHURTSELF)
end)

local revealedChars = {
	kombi = true,
	avaryce = true,
}

local unlockHints = {
	-- Sonic 1
	kombi = "A wandering soul still seeks his place in this world.",
	-- Sonic 2
	tynker = "Some gears are still turning... It's not quite ready yet.",
	-- Sonic CD
	thorne = "A steady heart waits for the right moment to strike.",
	bionik = "The brainiac is yet to finish his prized creation.",
	-- Sonic 3 (& Knuckles)
	stryke = "A warrior's fists remain clenched, waiting for the right fight.",
	-- Sonic Adventure
	brik = "A gentle giant bides his time, unshaken by the wait.",
	aegis = "A machine calculates the odds, waiting for a prime opportunity.",
	-- Sonic Adventure 2
	slye = "The clues haven't lined up just yet.",
	shayde = "A shadow watches from the edges of the unknown.",
	brayne = "The mastermind's web is still being spun.",
	-- Misc.
	["???"] = {
		"Maybe the right hero hasn't shown up yet.",
		"...Or is it that you obscured a bit too much?"
	},
	avaryce = "Somewhere out there, a brawler is looking for trouble.",
}

local function getTooltipText(baseText, charName)
	if revealedChars[charName:lower()] then
		return {text = baseText, isUnlockHint = false}  -- Wrap baseText in a table for consistency
	else
		local hint = unlockHints[charName:lower()]
		return {text = hint or "Maybe the right hero hasn't shown up yet.", isUnlockHint = true}  -- Ensure text is a table
	end
end

local function getCharacterName(name)
	if revealedChars[name:lower()] then
		return name
	else
		return "???"
	end
end

kombi.menu_options = {
	{
		header = '"The Important Stuff"',
		tooltip = "Options for reminders and stability.",
		{
			label = "Disable Notifier",
			option = "disableNotifier",
			type = "boolean",
			tooltip = {
				"Sets if the notifier for the menu command happens at first map load.",
				"This is the permanent reminder to check out the other options as well."
			}
		},
		{
			label = "Treasure Lifetime",
			option = "treasureLifetime",
			serversetting = true,
			type = "integer",
			min = -1,
			max = 5*60,
			tooltip = {
				"How many seconds treasure lasts until they disappear.",
				"This setting gets overruled by the server."
			}
		},
		{
			label = "Button Prompt Toggles",
			option = "buttonPromptToggles",
			type = "enum",
			choices = {
				[0]  = "Disabled",
				[1]  = "JUMP",
				[2]  = "SPIN",
				[3]  = "JUMP + SPIN",
				[4]  = "CUSTOM 1",
				[5]  = "JUMP + CUSTOM 1",
				[6]  = "SPIN + CUSTOM 1",
				[7]  = "JUMP + SPIN + CUSTOM 1",
				[8]  = "CUSTOM 2",
				[9]  = "JUMP + CUSTOM 2",
				[10] = "SPIN + CUSTOM 2",
				[11] = "JUMP + SPIN + CUSTOM 2",
				[12] = "CUSTOM 1 + CUSTOM 2",
				[13] = "JUMP + CUSTOM 1 + CUSTOM 2",
				[14] = "SPIN + CUSTOM 1 + CUSTOM 2",
				[15] = "All",
			},
			tooltip = getTooltipText({
				'"Flags" for toggling ' .. getCharacterName("Kombi") .. "'s button hints.",
				"It's... a bit awkward to set this, at the moment. Sorry."
			}, "Kombi")
		},
		{
			label = "Peelout Animation",
			option = "enablePeeloutAnimation",
			type = "boolean",
			tooltip = {
				"Toggles Papersprite Peelout FX for supported characters.",
				"Disabling defaults them to running animations.",
				"Does not affect " .. getCharacterName("Shayde") .. "'s Super Peelout."
			}
		},
	},
	{
		header = "Gameplay Settings",
		tooltip = "Settings for how the gameplay feels.",
		{
			label = "Pause Timer on Hurry Up!!",
			option = "pauseTimerOnHurryUp",
			type = "boolean",
			tooltip = {
				"Toggles if hitting the Frog Switch pauses the timer.",
				"This setting gets overruled in Race."
			}
		},
		{
			label = "Use Frog Switch",
			option = "enableFrogSwitch",
			serversetting = true,
			type = "boolean",
			tooltip = {
				"If enabled, the Frog Switch replaces the End-of-Level sign.",
				"Frog Switches are overruled by the server,",
				"Or by map setting."
			}
		},
		{
			label = "Enable Transformations",
			option = "enableTransformations",
			type = "boolean",
			tooltip = "Allows " .. getCharacterName("Kombi") .. " and co. to get transformed by the environment.",
		},
		{
			label = "Enable Bonking",
			option = "enableBonking",
			type = "boolean",
			tooltip = "Allows " .. getCharacterName("Kombi") .. " and co. to bonk on ceilings and walls.",
		},
		{
			label = "Enable Health System",
			option = "enableHealthSystem",
			type = "boolean",
			tooltip = "Activates special health systems.",
		},
		{
			label = "Maximum Ring Drop",
			option = "maxRingDrop",
			type = "integer",
			min = 0,
			max = 32,
			tooltip = {"How many rings you can recollect.",
				"No, this doesn't go higher than 32. I see you people."},
		},
		{
			label = "Treasure Dropped on Hit",
			option = "treasureDropAmount",
			type = "integer",
			serversetting = true,
			step = 10,
			min = 0,
			max = 310000,
			tooltip = {"Determines the total treasure dropped when hit.",
			"Setting this less than 100 labels you as a certified pussy.",
			"Set it to a comically high number instead. For \"the funny.\"",
			"Anyways this setting is overruled by the server."},
		},
	},
	{
		header = "Character Abilities",
		tooltip = "Toggles for characters' special moves.",
		{
			label = "Light Speed Dash",
			option = "enableLightSpeedDash",
			type = "boolean",
			tooltip = getTooltipText({
				"Allows " .. getCharacterName("Kombi") .. " to charge the Light Speed Dash.",
				'"Hold your Spindash for a few seconds, then release!"'
			}, "Kombi")
		},
		{
			label = "Use Shoulder Bash",
			option = "enableShoulderBash",
			type = "boolean",
			tooltip = getTooltipText({"If disabled, CUSTOM 1 instead brings you into the Dash Attack.",
			"The Dash Attack will start with half its extra speed, however."}, "Kombi")
		},
		{
		  label   = "Spindash Behavior",
		  option  = "spindashBehavior",
		  type    = "enum",
		  choices = {
			[0] = "SRB2",  -- fixed-pace charge; no spindash steering but higher max spindash speed
			[1] = "SA1",   -- full charge in ⅓ second; spindash steering but lower max spindash speed
		  },
		  tooltip = getTooltipText({
		  "Choose how " .. getCharacterName("Kombi") .. " charges their spindash:",
		  "SRB2 offers a consistent pace and higher top speed, but no steering.",
		  "SA1 charges faster and allows steering, though at a lower max speed.",
		  "This doesn't impact Spamdash functionality."
		  }, "Kombi")
		},
		{
			label = getCharacterName("Shayde") .. " Ability Set",
			option = "shaydeAbilitySet",
			type = "enum",
			choices = {
				[-1] = "Full",
				[0] = "Auto", -- Auto == choose, based on map
				[1] = "Sonic 1",
				[2] = "Sonic 2",
				[3] = "Sonic CD",
				[4] = "Sonic 3",
			},
			tooltip = getTooltipText("Sets ability limitations for " .. getCharacterName("Shayde") .. " to 'emulate' Classic Sonic Games.", "Shayde"),
		},
		{
			label = getCharacterName("Tynker") .. " Uses G.U.S.S.T.",
			option = "tynkerGUSST",
			type = "enum",
			choices = {
				[-1] = "Full",
				[0] = "Auto", -- Auto == choose, based on map
				[1] = "Sonic 1",
				[2] = "Sonic 2",
				[3] = "Sonic CD",
				[4] = "Sonic 3",
			},
			tooltip = getTooltipText({"Toggles if " .. getCharacterName("Tynker") .. " can use G.U.S.S.T.",
			"Forces her alternate moveset if disabled."}, "Tynker"),
		},
		{
			label = "Instant Wall Kick",
			option = "instantWallKick",
			type = "boolean",
			tooltip = "Removes sliding before a wall kick.",
		},
	},
	{
		header = "Scoring System Stuff",
		tooltip = "Settings for changing how scoring is done.",
		{
			label = "Treasure Counts as Score",
			option = "treasureScore",
			type = "boolean",
			serversetting = true,
			tooltip = {"Determines if total treasure counts toward the end scoring.",
			"This setting can be overruled by the server."},
		},
		{
			label = "RINGS: Use SA1 Scoring",
			option = "ringsSA1Score",
			type = "boolean",
			serversetting = true,
			tooltip = {"Determines if scoring should use SA1's logic for *ring counts.*",
			"This setting can be overruled by the server."},
		},
		{
			label = "TIME: Use SA1 Scoring",
			option = "timeSA1Score",
			type = "boolean",
			serversetting = true,
			tooltip = {"Determines if scoring should use SA1's logic for *time taken.*",
			"This setting can be overruled by the server."},
		},
		{
			label = "ENEMIES: Use SA1 Scoring",
			option = "enemiesSA1Score",
			type = "boolean",
			serversetting = true,
			tooltip = {"Determines if scoring should use SA1's logic for *enemy score.*",
			"This setting can be overruled by the server."},
		},
	},
	{
		header = "Visual & Sound Options",
		tooltip = "Settings for some special fluff packaged in.",
		{
			label = "CD Twirl",
			option = "cdTwirl",
			type = "enum",
			choices = {
				[0] = "Never",     -- No CD behavior.
				[1] = "Sometimes", -- CD behavior happens under certain conditions.
				[2] = "Always",    -- CD behavior happens every time a spring is used.
			},
			tooltip = "Determines when characters twirl off of springs."
		},
		{
			label = "Always Show Treasure",
			option = "treasureOn",
			type = "enum",
			choices = {
				[0] = "No",
				[1] = "Yes",
			},
			tooltip = {
				"Toggles if the treasure counter should always be ON.",
				"Overridden by either running out of time in the escape sequence,",
				"Hub levels, completing the level, or making treasure not count",
				"In the results screen."
			}
		},
		{
			label = "SA1 Spring Behavior",
			option = "sa1SpringBehavior",
			type = "enum",
			choices = {
				[0] = "None",    -- No SA1 effect.
				[1] = "Enabled", -- SA1 behavior is applied.
			},
			tooltip = {
				"If enabled, the character's angle adjusts",
				"To point in the launch direction of the spring.",
				"Requires a custom build that supports 3D rotation",
				"To make this effect look good."
			}
		},
		{
			label = "CD-Style FX",
			option = "cdStyleFX",
			type = "enum",
			choices = {
				[-1] = "False",
				[0] = "Auto", -- Auto == choose, based on ability set
				[1] = "True",
			},
			tooltip = getTooltipText({
				"Toggles Sonic CD-style visual effects for certain mechanics.",
				"Also enables CD Spindash, if active."
			}, "Shayde")
		},
		{
			label = "Jingle Style",
			option = "jingleStyle",
			type = "enum",
			choices = {
				[-1] = "Auto", -- Auto == choose, based on character
				[0] = "SRB2",
				[1] = "SA1",
				[2] = "SA2",
			},
			tooltip = "Changes what game jingles are sourced from.",
		},
		{
			label = "Super Theme Style",
			option = "superThemeStyle",
			type = "enum",
			choices = {
				[-1] = "Auto", -- Auto == choose, based on character
				[0] = "SA1",
				[1] = "SA2",
				[2] = "SH",
			},
			tooltip = "Selects the theme used during Super transformations.",
		},
		{
			label = "Sonic Adventure Tracks",
			option = "sonicAdventureTracks",
			type = "boolean",
			tooltip = "Toggles if Sonic Adventure 1 tracks play over the default music.",
		},
	},
}

-- Preprocess kombi.menu_options to turn implications into their true value
for _, page in ipairs(kombi.menu_options) do
		for _, option in ipairs(page) do
		-- VSCode is tricking itself into believing "option" is a string somehow!!
		-- Great fun for all
		if option.type == "boolean" then
			option.type = "enum"
			option.choices = {
				[0] = "False",
				[1] = "True"
			}
			option.min = 0
			option.max = 1
		elseif option.type == "skincolor" then
			option.type = "integer"
			option.useSkincolorNames = true
			option.min = 0
			option.max = INT32_MAX
		end
	end
end

local function printTable(data, prefix)
	prefix = prefix or ""
	if type(data) == "table" then
		for k, v in pairs(data or {}) do
			local key = prefix .. k
			if type(v) == "table" then
				print("key " .. key .. " = a table:")
				printTable(v, key .. ".")
			else
				print("key " .. key .. " = " .. tostring(v))
			end
		end
	else
		print(data)
	end
end

local dedicatedServerVars = {fart = true}

if isdedicatedserver then
	print("Initializing dedicated server options...")
	local toLoad = loadOptions()

	print("Checking settings...")
	printTable(toLoad)

	if not toLoad or next(toLoad) == nil then
		print("Warning! Settings seem to be missing! Loading default options...")
		toLoad = defaultKombiOptions
	end
	dedicatedServerVars = toLoad

	print("Checking settings...")
	printTable(toLoad)
end

addHook("NetVars", function(network)
	dedicatedServerVars = network($ or {})
end)

rawset(_G, "K_GetSetting", function(player, setting)
	-- Determine if this setting should be read from the host's settings.
	local useServer = false
	for _, page in ipairs(kombi.menu_options) do
		for _, option in ipairs(page) do
			if option.option == setting and option.serversetting then
				useServer = true
				break
			end
		end
		if useServer then break end
	end

	local opts

	if useServer then
		if isdedicatedserver then
			-- Dedicated server: use dedicatedServerVars if available
			opts = dedicatedServerVars
		else
			-- Listen server: use server.kombioptions if available
			opts = server and server.kombioptions
		end
	else
		-- If it's not a server setting, player must be valid to access their options
		if not (player and player.valid) then
			error("Bad argument #1 to 'K_GetSetting' (PLAYER_T* expected, got " ..
				(type(player) == "userdata" and userdataType(player) or type(player)) .. ")", 2)
		end
		if not player.kombioptions then
			if multiplayer then
				print("TODO: NETSAFE ON-DEMAND OPTION LOADING!")
			else
				player.kombioptions = loadTableFromFile(KOMBI_OPTIONS_FILE, defaultKombiOptions)
			end
		end

		opts = player.kombioptions
	end

	local value = opts and opts[setting]
	if value == nil then
		value = defaultKombiOptions[setting] or 0
	end
	if type(value) == "table" then
		-- Use skin if we have a player and a mo
		local skin = (player and player.mo and player.mo.skin)
		value = skin and value[skin]
	end

	return tonumber(value) or 0
end)

local function contains(mainStr, subStr)
	return string.find(mainStr, subStr) ~= nil
end

local function clamp(a, wishmin, wishmax)
	return min(max(a, wishmin), wishmax)
end

local interpolatedOffset = 0
local tooltip_interpolatedOffset = 164*FRACUNIT -- Resting 1-line == 164*FRACUNIT
local previous_tooltip_line_count = nil
local menutype = 0
local tooltipPush = 0

local function renderPage(v, player)
	-- The current page (active for options) is stored here.
	local page = player.kombimenupage or 1
	local cursorIndex = player.kombimenucursors and player.kombimenucursors[page]
	if cursorIndex == nil then
		cursorIndex = 1
	end

	local data = kombi.menu_options[page]
	local isOptions = not data.isBio

	local line_height = 10
	local index_height = line_height * 2
	local tooltip_padding = 8
	local base_y = (line_height + tooltip_padding) * 2
	local viewport_height = 200 - base_y
	local tooltip_y = 192
	local alignment = data.alignment or "center"
	local text_xPos

	if alignment == "left" then
	  text_xPos = 0
	elseif alignment == "right" then
	  text_xPos = 320
	else
	  text_xPos = 160
	end

	interpolatedOffset = interpolatedOffset or 0
	tooltip_interpolatedOffset = tooltip_interpolatedOffset or 0

	local menu_height = #data * index_height

	local entry = data[cursorIndex] or {}
	local tooltipData
	if cursorIndex > 0 then
		tooltipData = isOptions and (entry.tooltip or "") or (entry.info or "")
	else
		tooltipData = data.tooltip or ""
	end

	-- Check if the player's skin is in the worksfor list
	local isValidSkin = entry.worksfor and entry.worksfor[player.mo.skin]

	if entry.worksfor and not isValidSkin then
		tooltipData = "This option is unavailable for your character."
	end

	local tooltipText = type(tooltipData) == "table" and tooltipData.text or tooltipData

	local isUnlockHint = (type(tooltipData) == "table" and tooltipData.isUnlockHint) or false

	local tooltip_height = 0
	if tooltipText then
		tooltip_height = (type(tooltipText) == "table" and #tooltipText or 1) * line_height
	end
	tooltip_height = tooltip_height + tooltip_padding

	-- local max_offset = menu_height - viewport_height + tooltip_height + line_height / 2

	local desired_offset = ((cursorIndex or 1) - 1) * index_height - (viewport_height / 2 - index_height / 2)
	local interpolation_divisor = 4

	local desiredTooltipPush = tooltip_height + line_height / 2
	local tooltipPushDiff = desiredTooltipPush - tooltipPush
	tooltipPush = tooltipPush + tooltipPushDiff / interpolation_divisor

	local max_offset = menu_height - viewport_height + tooltipPush

	local currentOffset = interpolatedOffset
	local diff = min(desired_offset, max_offset) - currentOffset
	local newOffset = currentOffset + diff / interpolation_divisor
	local offset = max(0, min(newOffset, max_offset))
	-- interpolatedOffset = newOffset

	interpolatedOffset = newOffset
	interpolatedOffset = max(0, min(interpolatedOffset, max_offset))

	local tooltip_scroll_max = (tooltip_y - tooltip_height) * FRACUNIT
	local currentTooltipOffset = tooltip_interpolatedOffset
	local tooltip_diff = tooltip_scroll_max - currentTooltipOffset
	local newTooltipOffset = currentTooltipOffset + tooltip_diff / interpolation_divisor
	tooltip_interpolatedOffset = newTooltipOffset

	-- Draw list entries.
	for i, item in ipairs(data) do
		local y_position = base_y + (i - 1) * index_height - offset
		local color = (i == cursorIndex) and V_YELLOWMAP or 0

		if isOptions then
			if item.label then
				v.drawString(text_xPos, y_position, item.label, color | V_SNAPTOTOP, alignment)
			end

			if item.option then
				local current_value = player.kombioptions and player.kombioptions[item.option]

				-- Check if the player's skin is in the worksfor list
				local isValidSkin = item.worksfor and item.worksfor[player.mo.skin]

				if item.worksfor and not isValidSkin then
					color = V_GRAYMAP -- Disable the option visually
					current_value = "Unavailable" -- Display as not available
				end

				if item.serversetting and (not isdedicatedserver) and (server and server ~= player) then
					current_value = server.kombioptions and server.kombioptions[item.option]
					color = V_GRAYMAP
				elseif item.serversetting and isdedicatedserver then
					current_value = dedicatedServerVars and dedicatedServerVars[item.option]
					color = V_GRAYMAP
				end

				if type(current_value) == "table" then
					current_value = (item.serversetting and (server and server ~= player) and server.kombioptions[item.option][server.mo.skin]) or player.kombioptions[item.option][player.mo.skin]
				end

				local display_value = tostring(current_value)
				if item.type == "enum" and item.choices then
					display_value = type(current_value) == "string" and current_value or (item.choices[tonumber(current_value)] or "Unknown")
				elseif item.useSkincolorNames then
					display_value = type(current_value) == "string" and current_value or (not current_value and "None" or skincolors[current_value or 1].name)
				end

				v.drawString(text_xPos, y_position + line_height, display_value, color | V_SNAPTOTOP, alignment)
			end
		else
			v.drawString(text_xPos, y_position, item.name, color | V_SNAPTOTOP, alignment)
		end
	end

	-- Draw tooltip/info background and text.
	local scroll = player.kombimenutimer
	local scrollpatch = v.cachePatch("KMBIOPTIONS")
	local bgypos = tooltip_interpolatedOffset / FRACUNIT

	v.draw(scroll % 224, bgypos, scrollpatch, V_SNAPTOBOTTOM)
	v.draw((scroll % 224) - 224, bgypos, scrollpatch, V_SNAPTOBOTTOM)
	v.draw((scroll % 224) + 224, bgypos, scrollpatch, V_SNAPTOBOTTOM)

	local tooltip_start_y = tooltip_y
	if type(tooltipText) == "table" then
		local num_lines = #tooltipText
		tooltip_start_y = tooltip_y - (num_lines - 1) * line_height
	end

	local textColor = isUnlockHint and V_GRAYMAP or V_YELLOWMAP
	if type(tooltipText) == "table" then
		for i, line in ipairs(tooltipText) do
			v.drawString(160, tooltip_start_y + (i - 1) * line_height, line, textColor | V_SNAPTOBOTTOM | V_ALLOWLOWERCASE, "thin-center")
		end
	else
		v.drawString(160, tooltip_y, tooltipText, textColor | V_SNAPTOBOTTOM | V_ALLOWLOWERCASE, "thin-center")
	end

	local scroll2 = -player.kombimenutimer
	local scrollpatch2 = v.cachePatch("KMBIOPTIONS2")
	v.draw(scroll2 % 224, base_y, scrollpatch2, V_SNAPTOTOP)
	v.draw((scroll2 % 224) + 224, base_y, scrollpatch2, V_SNAPTOTOP)
	v.draw((scroll2 % 224) + 448, base_y, scrollpatch2, V_SNAPTOTOP)

	-- Draw the pages row at the top.
	local spacing = 10
	local pageNames = {}
	local totalWidth = 0

	-- Measure side labels.
	local prevText = "STRAFE_L"
	local nextText = "STRAFE_R"
	local prevWidth = v.stringWidth(prevText, V_ALLOWLOWERCASE, "thin")
	local nextWidth = v.stringWidth(nextText, V_ALLOWLOWERCASE, "thin")

	-- Build list of page names and calculate total width.
	for i = 1, #kombi.menu_options do
		local name = kombi.menu_options[i].header or ("Page " .. i)
		pageNames[i] = name
		local width = v.stringWidth(name, V_ALLOWLOWERCASE, "thin")
		totalWidth = totalWidth + width
		if i < #kombi.menu_options then
			totalWidth = totalWidth + spacing
		end
	end

	-- Reserve space for side labels.
	local reservedSpace = prevWidth + nextWidth + spacing * 3
	local availableWidth = 320 - reservedSpace

	-- Calculate horizontal scrolling.
	local selectedPageCenter = 0
	for i = 1, page do
		if i < page then
			selectedPageCenter = selectedPageCenter + v.stringWidth(pageNames[i], V_ALLOWLOWERCASE, "thin") + spacing
		else
			selectedPageCenter = selectedPageCenter + v.stringWidth(pageNames[i], V_ALLOWLOWERCASE, "thin") / 2
		end
	end

	local scrollOffset = selectedPageCenter - (availableWidth / 2)
	local maxScroll = max(0, totalWidth - availableWidth)
	if totalWidth < availableWidth then
		scrollOffset = (totalWidth / 2) - (availableWidth / 2)
	else
		scrollOffset = max(0, min(scrollOffset, maxScroll))
	end

	local page_drawer_y = 8
	local currentX = 4 + prevWidth + spacing - scrollOffset  -- Start after the left label.
	for i = 1, #pageNames do
		local name = pageNames[i]
		local width = v.stringWidth(name, V_ALLOWLOWERCASE, "thin")
		local drawColor
		-- If the pages row is active (cursorIndex==0), mark the current page yellow and others white.
		-- Otherwise, Current page is white and others gray.
		if cursorIndex == 0 then
			drawColor = (i == page) and V_YELLOWMAP or 0
		else
			drawColor = (i != page) and V_GRAYMAP or 0
		end
		v.drawString(currentX + width / 2, page_drawer_y, name, drawColor | V_SNAPTOTOP | V_ALLOWLOWERCASE, "thin-center")
		currentX = currentX + width + spacing
	end

	-- Draw side navigation labels.
	local prevColor, nextColor

	if cursorIndex != 0 then
		-- Cursor is inside the menu options, dim both labels
		prevColor = V_GRAYMAP
		nextColor = V_GRAYMAP
	else
		-- Cursor is on the page row, check individual conditions
		prevColor = (page <= 1) and V_GRAYMAP or 0 -- Gray when at first page, else white
		nextColor = (page >= #kombi.menu_options) and V_GRAYMAP or 0 -- Gray when at last page, else white
	end

	v.drawFill(306-nextWidth, page_drawer_y, 1000, 8, 254 | V_SNAPTOTOP)
	v.drawFill(0, page_drawer_y, prevWidth+15, 8, 254 | V_SNAPTOTOP)
	v.drawString(10, page_drawer_y, prevText, prevColor | V_SNAPTOTOP | V_SNAPTOLEFT | V_ALLOWLOWERCASE, "thin")
	v.drawString(310, page_drawer_y, nextText, nextColor | V_SNAPTOTOP | V_SNAPTORIGHT | V_ALLOWLOWERCASE, "thin-right")
end

hud.add(function(v, player)
	-- Unfinished warning.
	local charDef = kombi.charDefs and kombi.charDefs[player.realmo.skin]
	if charDef and not K_IsSpecialStage(player) then
		local whatName = tostring((charDef and charDef.realName) or " This guy ")
		v.drawString(320, 0, "Mind the recolor! " .. whatName .. " has a design", V_20TRANS|V_REDMAP|V_ALLOWLOWERCASE|V_SNAPTOTOP|V_SNAPTORIGHT, "thin-right")
		local text = "I just dont have spriters (or even animations)"
		if player.realmo.skin == "avaryce" then
			text = "That's not this on-the-nose pinkie promise"
		end
		v.drawString(320, 8, text, V_20TRANS|V_REDMAP|V_ALLOWLOWERCASE|V_SNAPTOTOP|V_SNAPTORIGHT, "thin-right")
	end

	if not player.inkombimenu then return end

	local alphalevel = 10 - min((player.kombimenutimer or 0) / 4, 8)
	local truealpha = (alphalevel > 0 and alphalevel < 10) and (alphalevel << V_ALPHASHIFT) or 0
	if truealpha == 0 then return end

	if menutype then
		v.drawScaled(0, 0, FRACUNIT/5, v.cachePatch("SAMENUBG"), truealpha | V_SNAPTOLEFT | V_SNAPTOTOP) -- intended to be used with https://web.archive.org/web/20240506174818if_/https://cdn.discordapp.com/attachments/186426836744404992/848602443448451132/ad_back_c.png?ex=663a5a1c&is=6639089c&hm=d31e5c90d669eb1cd24b67da9e83eadd0a7b3454ebda9561545e053d70929566&
	else
		local width, height = v.width(), v.height()
		local graphic = v.cachePatch("SRB2BACK")
		local gwidth, gheight = graphic.width, graphic.height
		local repeatx, repeaty = width / gwidth, height / gheight

		for y = 0, repeaty do
			for x = 0, repeatx do
				v.draw(x * graphic.width, y * graphic.height, graphic, truealpha | V_SNAPTOLEFT | V_SNAPTOTOP)
			end
		end
	end

	renderPage(v, player)
end, "game")

addHook("PlayerThink", function(player)
	if player.inkombimenu then
		if hud.enabled("lives") then
			player.kombi.livesEnabled = true
			hud.disable("lives")
		end
		if hud.enabled("rings") then
			player.kombi.ringsEnabled = true
			hud.disable("rings")
		end
		if hud.enabled("score") then
			player.kombi.scoreEnabled = true
			hud.disable("score")
		end
		if hud.enabled("time") then
			player.kombi.timeEnabled = true
			hud.disable("time")
		end
		player.kombimenutimer = ($ or 0) + 1
	else
		if not hud.enabled("lives") and player.kombi.livesEnabled then
			player.kombi.livesEnabled = false
			hud.enable("lives")
		end
		if not hud.enabled("rings") and player.kombi.ringsEnabled then
			player.kombi.ringsEnabled = false
			hud.enable("rings")
		end
		if not hud.enabled("score") and player.kombi.scoreEnabled then
			player.kombi.scoreEnabled = false
			hud.enable("score")
		end
		if not hud.enabled("time") and player.kombi.timeEnabled then
			player.kombi.timeEnabled = false
			hud.enable("time")
		end
		player.kombimenutimer = nil
	end
end)

-- Helper function to find the next accessible skin color.
local function getAccessibleSkincolor(value, direction)
	local total = #skincolors
	if total == 0 then return 0 end -- Fallback if no colors

	-- Allow 0 as a valid input that's considered no skincolor
	value = (value % (total + 1))

	local start = value
	print(value)
	repeat
		-- Ensure the index is valid before accessing skincolors
		if value == 0 then
			return 0
		elseif value >= 1 and value <= total then  -- Check before accessing the table
			if skincolors[value] and skincolors[value].accessible then
				return value
			end
		end

		-- Move in the specified direction, wrapping around properly
		value = ((value + direction + total + 1) % (total + 1))

	until value == start  -- Stop if we loop back to the start

	error("Impossible situation given to getAccessibleSkincolor!")
	return start -- Fallback to original value if no accessible skincolor is found
end

COM_AddCommand("k_setoption", function(player, ...)
	if not valid(player) then return end
	local args = {...}

	-- If no arguments, list available options
	if #args == 0 then
		CONS_Printf(player, "Available Kombi options:")
		for pageIndex, page in ipairs(kombi.menu_options) do
			local header = page.header or ("Page " .. pageIndex)
			CONS_Printf(player, "=== " .. header .. " ===")
			for _, option in ipairs(page) do
				if option.option then
					local line = option.option .. ": " .. (option.label or "Unnamed")
					if option.type == "enum" and option.choices then
						local choicesList = {}
						for k, v in pairs(option.choices) do
							table.insert(choicesList, k .. "=" .. v)
						end
						line = line .. " [Enum: " .. table.concat(choicesList, ", ") .. "]"
					elseif option.type == "integer" then
						line = line .. " [Integer: " .. (option.min or "-") .. " to " .. (option.max or "-") .. "]"
					end
					CONS_Printf(player, line)
				end
			end
		end
		CONS_Printf(player, "Usage: k_cmdoptionset <option> <value>")
		return
	end

	-- Require at least option name + value
	local optionName = args[1]
	local valueArg = args[2]
	if not (optionName and valueArg) then return end

	-- Find the option in kombi.menu_options
	local foundOption
	for _, page in ipairs(kombi.menu_options) do
		for _, option in ipairs(page) do
			if option.option and option.option:lower() == optionName:lower() then
				foundOption = option
				break
			end
		end
		if foundOption then break end
	end

	if not foundOption then
		CONS_Printf(player, "Option '" .. optionName .. "' not found.")
		return
	end

	-- Validate value
	local newValue
	local optionType = foundOption.type

	if optionType == "integer" then
		newValue = tonumber(valueArg)
		if newValue == nil then
			CONS_Printf(player, "Value must be a number for option '" .. optionName .. "'.")
			return
		end
		if foundOption.min and newValue < foundOption.min then
			CONS_Printf(player, "Value too low (min: " .. foundOption.min .. ").")
			return
		end
		if foundOption.max and newValue > foundOption.max then
			CONS_Printf(player, "Value too high (max: " .. foundOption.max .. ").")
			return
		end
	elseif optionType == "enum" then
		-- first try numeric key
		local numKey = tonumber(valueArg)
		if numKey ~= nil and foundOption.choices[numKey] ~= nil then
			newValue = numKey
		else
			-- try matching the label (case-insensitive)
			local matched = false
			for k,v in pairs(foundOption.choices) do
				if tostring(v):lower() == valueArg:lower() then
					newValue = k
					matched = true
					break
				end
			end
			if not matched then
				CONS_Printf(player, "Invalid enum value for '" .. optionName .. "'. Choices are:")
				for k,v in pairs(foundOption.choices) do
					CONS_Printf(player, tostring(k) .. " = " .. tostring(v))
				end
				return
			end
		end
	else
		-- fallback for string or other types
		newValue = valueArg
	end

	-- Apply to this player's kombioptions
	if not player.kombioptions then
		if multiplayer then
			print("TODO: NETSAFE ON-DEMAND OPTION LOADING!")
		else
			player.kombioptions = loadTableFromFile(KOMBI_OPTIONS_FILE, defaultKombiOptions)
		end
	end

	player.kombioptions[foundOption.option] = newValue

	-- If consoleplayer, broadcast via NetXCmd
	if player == consoleplayer then
		COM_BufInsertText(player, "ko " .. serializeOptions(player.kombioptions))
		saveOptions(player)
	end

	CONS_Printf(player, "Set option '" .. optionName .. "' to " .. tostring(newValue))
end)

addHook("PreThinkFrame", function()
	for player in players.iterate() do
		if modeattacking or metalrecording or marathonmode then continue end
		if not player.inkombimenu and player == consoleplayer then
			tooltip_interpolatedOffset = 320 * FRACUNIT
			continue
		end

		player.old_forwardmove = player.old_forwardmove or 0
		player.old_sidemove = player.old_sidemove or 0
		player.menulastbuttons = player.menulastbuttons or 0

		local input = player.cmd.forwardmove
		local sideinput = player.cmd.sidemove
		local buttons = player.cmd.buttons
		player.kombioptions = player.kombioptions or {}

		player.kombimenupage = player.kombimenupage or 1
		local page = player.kombimenupage

		player.kombimenucursors = player.kombimenucursors or {}
		player.kombimenucursors[page] = player.kombimenucursors[page] or 0

		local optionsForPage = kombi.menu_options[page]
		if not optionsForPage then return end

		if input > 25 and player.old_forwardmove <= 25 then
			if player.kombimenucursors[page] > 0 then
				player.kombimenucursors[page] = player.kombimenucursors[page] - 1
				if sasounds then
					S_StartSound(nil, sfx_kmenu2, player)
				else
					S_StartSound(nil, sfx_menu1, player)
				end
			end
		elseif input < -25 and player.old_forwardmove >= -25 then
			player.kombimenucursors[page] = player.kombimenucursors[page] + 1
			if sasounds then
				S_StartSound(nil, sfx_kmenu2, player)
			else
				S_StartSound(nil, sfx_menu1, player)
			end
		end
		local cursorIndex = player.kombimenucursors[page]

		if cursorIndex == 0 then
			if sideinput > 25 and player.old_sidemove <= 25 then
				local newPage = page + 1
				if kombi.menu_options[newPage] then
					player.kombimenupage = newPage
					player.kombimenucursors[newPage] = 0
					if sasounds then
						S_StartSound(nil, sfx_kmenu2, player)
					else
						S_StartSound(nil, sfx_menu1, player)
					end
				end
			elseif sideinput < -25 and player.old_sidemove >= -25 then
				local newPage = page - 1
				if newPage >= 1 and kombi.menu_options[newPage] then
					player.kombimenupage = newPage
					player.kombimenucursors[newPage] = 0
					if sasounds then
						S_StartSound(nil, sfx_kmenu2, player)
					else
						S_StartSound(nil, sfx_menu1, player)
					end
				end
			end
		else
			local option = optionsForPage[cursorIndex]
			if option and option.option then
				local newValue = nil
				local currentValue = player.kombioptions and player.kombioptions[option.option]
				if type(currentValue) == "table" then
					currentValue = player.kombioptions[option.option][player.mo.skin]
				end
				currentValue = tonumber(currentValue) or 0

				local max = type(option.max) == "function" and option.max() or option.max

				if (sideinput > 25 and player.old_sidemove <= 25) or
				   (buttons & BT_JUMP) and not (player.menulastbuttons & BT_JUMP) then
					if option.type == "enum" and option.choices then
						local keys = {}
						for k in pairs(option.choices) do table.insert(keys, k) end
						table.sort(keys, function(a, b) return a < b end)
						for i = 1, #keys do
							if keys[i] == currentValue and i < #keys then
								newValue = keys[i + 1]
								break
							end
						end
					elseif option.type == "integer" and currentValue + (option.step or 1) <= max then
						newValue = currentValue + (option.step or 1)
					end
				end

				if (sideinput < -25 and player.old_sidemove >= -25) then
					if option.type == "enum" and option.choices then
						local keys = {}
						for k in pairs(option.choices) do table.insert(keys, k) end
						table.sort(keys, function(a, b) return a < b end)
						for i = 1, #keys do
							if keys[i] == currentValue and i > 1 then
								newValue = keys[i - 1]
								break
							end
						end
					elseif option.type == "integer" and currentValue - (option.step or 1) >= option.min then
						newValue = currentValue - (option.step or 1)
					end
				end

				-- Check for server setting restrictions.
					if newValue ~= nil and newValue ~= currentValue then
					-- Check the 'worksfor' tag if it exists.
					if option.worksfor and not option.worksfor[player.mo.skin] then
						CONS_Printf(player, "This option is not available for your character!")
						newValue = nil
					end

					if newValue ~= nil and option.serversetting then
						-- Only allow change if on a dedicated server OR if the current player is the host.
						if (not isdedicatedserver) and (not (server and server == player)) then
							local hostValue = server and server.kombioptions and server.kombioptions[option.option] or "unknown"
							CONS_Printf(player, "This is a server setting!")
							newValue = nil
						end
					end

					if newValue ~= nil then
						if option.isCharacterUnique then
							K_SetCharOption(player, option.option, newValue)
						else
							K_SetOption(player, option.option, newValue)
						end
						if sasounds then
							S_StartSound(nil, sfx_kmenu2, player)
						else
							S_StartSound(nil, sfx_menu1, player)
						end
					end
				end
			end
		end

		if buttons & BT_SPIN then
			COM_BufInsertText(player, "k_menu")
		end

		player.old_forwardmove = input
		player.old_sidemove = sideinput
		player.menulastbuttons = buttons
	end
end)

COM_AddCommand("k_cmdoptionset", function(player, ...)
	if not isdedicatedserver then CONS_Printf(player, "Command is meant for dedicated servers! Use k_menu instead.") return end
	if player ~= server then CONS_Printf(player, "Command is meant for the dedicated server host! Use k_menu instead.") return end
	local args = {...}

	-- If no arguments, list available options grouped by page.
	if #args == 0 then
		CONS_Printf(server, "Listing available options:")
		for pageIndex, page in ipairs(kombi.menu_options) do
			local header = page.header or ("Page " .. pageIndex)
			CONS_Printf(server, "=== " .. header .. " ===")
			for _, option in ipairs(page) do
				if option.option then
					local optionLine = option.option .. ": " .. (option.label or "Unnamed")
					if option.type == "enum" and option.choices then
						optionLine = optionLine .. " [Enum: "
						local choicesList = {}
						for k, v in pairs(option.choices) do
							table.insert(choicesList, k .. "=" .. v)
						end
						optionLine = optionLine .. table.concat(choicesList, ", ") .. "]"
					elseif option.type == "integer" then
						optionLine = optionLine .. " [Integer: " .. (option.min ~= nil and option.min or "-") .. " to " .. (option.max ~= nil and option.max or "-") .. "]"
					end
					CONS_Printf(server, optionLine)
				end
			end
		end
		CONS_Printf(server, "You may need to scroll up to see all available options.")
		CONS_Printf(server, "Usage: k_cmdoptionset <option> <value>")
		return
	end

	-- Expecting at least two arguments: option name and new value.
	local optionName = args[1]
	local valueArg = args[2]
	if not (optionName and valueArg) then
		return
	end

	-- Find the matching option in the kombi.menu_options table.
	local foundOption = nil
	for _, page in ipairs(kombi.menu_options) do
		for _, option in ipairs(page) do
			if option.option and option.option:lower() == optionName:lower() then
				foundOption = option
				break
			end
		end
		if foundOption then break end
	end

	if not foundOption then
		CONS_Printf(server, "Option '" .. optionName .. "' not found.")
		return
	end

	if not valueArg then
		CONS_Printf(server, "Option" .. optionName .. "is set to integer " .. dedicatedServerVars[foundOption.option])
	end

	local newValue
	local optionType = foundOption.type

	if optionType == "enum" or optionType == "integer" then
		newValue = tonumber(valueArg)
		if newValue == nil then
			CONS_Printf(server, "Value must be a number for option '" .. optionName .. "'.")
			return
		end

		-- Check for range limits if defined.
		if foundOption.min and newValue < foundOption.min then
			CONS_Printf(server, "Value too low (min: " .. foundOption.min .. ").")
			return
		end
		if foundOption.max and newValue > foundOption.max then
			CONS_Printf(server, "Value too high (max: " .. foundOption.max .. ").")
			return
		end

		-- For enums, also check if the provided value exists among the choices.
		if optionType == "enum" and foundOption.choices then
			if not foundOption.choices[newValue] then
				CONS_Printf(server, "Invalid value. Available choices for '" .. optionName .. "':")
				for k, v in pairs(foundOption.choices) do
					CONS_Printf(server, k .. " = " .. v)
				end
				CONS_Printf(server, "Due to system limitations, you have to use numbers to set these values. Sorry.")
				return
			end
		end
	end

	-- Save the option for the dedicated server.
	dedicatedServerVars[foundOption.option] = newValue
	CONS_Printf(server, "Set option '" .. optionName .. "' to " .. tostring(newValue))
end)