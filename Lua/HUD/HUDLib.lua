-- Some cache stuff so that SRB2 doesn't immediately forget what we just cachePatch'ed

-- cacheShit documented in init.lua
local cacheShit = {
	colormaps = {},
	patches = {},
	fonts = {},
	lastwarned = {
		flag = {
			typemismatch = {}
		}
	}
}

---@param category string
---@param key string
---@param message string
local function warnOnce(category, key, message)
	cacheShit.lastwarned[category] = cacheShit.lastwarned[category] or {}
    if not cacheShit.lastwarned[category][key] then
        print(message)
        cacheShit.lastwarned[category][key] = true
    end
end

-- localizing these gives performance benefits, or so i heard
local FixedMul = FixedMul
local FixedDiv = FixedDiv
local tostring = tostring
local tonumber = tonumber
local type = type
local FRACUNIT = FRACUNIT
local table = table
local ipairs = ipairs
local pairs = pairs
local string = string

-- Either get or create a colormap
-- Actually remembers what it created, however I don't really think this
-- Boosts performance like the proprietary cachePatch function does
rawset(_G, "getColormap", function(v, skin, color, cmap)
	-- Coerce keys to strings to avoid nil indexes
	-- Can't believe i #forgotthis... #AWKWARD!
	if skin == nil and color == nil and cmap == nil then return nil end
	local skinStr  = tostring(skin)
	local colorStr = tostring(color)
	local cmapStr  = tostring(cmap)

	-- Ensure nested tables exist
	if not cacheShit.colormaps[skinStr] then
		cacheShit.colormaps[skinStr] = {}
	end
	if color == nil then
		return v.getColormap(skin, color, cmap)
	end
	if not cacheShit.colormaps[skinStr][colorStr] then
		cacheShit.colormaps[skinStr][colorStr] = {}
	end
	if not cacheShit.colormaps[skinStr][colorStr][cmapStr] then
		cacheShit.colormaps[skinStr][colorStr][cmapStr] = v.getColormap(skin, color, cmap)
	end

	return cacheShit.colormaps[skinStr][colorStr][cmapStr]
end)

-- Variant of v.cachePatch which actually remembers what it just cached
-- Preferrably you should use this if you're concerned of the amount of patches
-- You cache each frame, as from my non-existent testing using this instead
-- Seems to have boosted performance
---@param v videolib
---@param patch string
---@return patch_t
rawset(_G, "cachePatch", function(v, patch)
    if not patch then return v.cachePatch("nil") end
    if not cacheShit.patches[patch] then
        cacheShit.patches[patch] = v.cachePatch(patch)
    end
    return cacheShit.patches[patch]
end)

rawset(_G, "patchExists", function(v, patch)
	if not cacheShit.patches[patch] then
		-- Not in our database, use the vanilla function and add it to our cache
		if v.patchExists(patch) then
			cacheShit.patches[patch] = v.cachePatch(patch)
			return true
		end
	else
		return true
	end
	return false
end)

local function glyph(ftable, code)
    return ftable.patches and ftable.patches[code] or ftable[code]
end

rawset(_G, "K_SetupFont", function(fontName, kerning, space, mono, spaceWidth)
    if cacheShit.fonts[fontName] then return cacheShit.fonts[fontName] end
	if (type(kerning) ~= "number") then kerning = 0 end
    if (type(space) ~= "number") then space = 4 end
    if (type(spaceWidth) ~= "number") then spaceWidth = space end

    -- Create font configuration table without actually caching the font data yet
    local fontTable = {}
    
    -- Store the parameters for when cacheFont is called later
    fontTable.name = fontName
    fontTable.kerning = kerning
    fontTable.space = space
    fontTable.mono = nil
    fontTable.patches = {} -- Will be populated by cacheFont later
    fontTable.number = false
    fontTable._params = { -- Store raw parameters for cacheFont to use
        kerning = kerning,
        space = space,
        mono = mono,
        spaceWidth = spaceWidth
    }

    if (type(mono) == "number") then
        fontTable.mono = mono
    end

    -- Mark this as a configured but not yet cached font
    fontTable._configured = true
    fontTable._cached = false

	cacheShit.fonts[fontName] = fontTable
    return fontTable    
end)

rawset(_G, "cacheFont", function(v, font)
    local fontTable = cacheShit.fonts[font]
    
    -- If this font was configured with K_SetupFont but not cached yet
    if fontTable and fontTable._configured and not fontTable._cached then
        -- Extract parameters from the configuration
        local mono = fontTable.mono
        local spaceWidth = fontTable._params.spaceWidth or fontTable._params.space or 4
        
        -- Clear the temporary configuration data
        fontTable._params = nil
        fontTable._configured = nil
        
        -- Now actually load the font patches
        fontTable.patches = {}
        for code = 0, 255 do
            -- Also try zero-pad for fonts that use it for some reason
            local patch_name       = font .. code
            local patch_name_zpad  = font .. string.format("%03d", code)

            local patch
            local patchname
            if patchExists(v, patch_name) then
                patch = cachePatch(v, patch_name)
                patchname = patch_name
            elseif patchExists(v, patch_name_zpad) then
                patch = cachePatch(v, patch_name_zpad)
                patchname = patch_name_zpad
            end

            if patch then
                fontTable.patches[code] = {
                    patch = patch,
                    patchname = patchname,
                    width = patch.width,
                }
                -- Also store in patch cache in case it's raw-cached later
                cacheShit.patches[patch_name]      = patch
                cacheShit.patches[patch_name_zpad] = patch
            elseif tostring(code) == "32" then
                fontTable.patches[code] = {
                    width = mono or spaceWidth,
                }
            end
        end
        
        fontTable._cached = true
        
    -- If font doesn't exist in cache at all, create it with default parameters
    elseif not fontTable then
        fontTable = {patches = {}}
        for code = 0, 255 do
            -- Also try zero-pad for fonts that use it for some reason
            local patch_name       = font .. code
            local patch_name_zpad  = font .. string.format("%03d", code)

            local patch
            local patchname
            if patchExists(v, patch_name) then
                patch = cachePatch(v, patch_name)
                patchname = patch_name
            elseif patchExists(v, patch_name_zpad) then
                patch = cachePatch(v, patch_name_zpad)
                patchname = patch_name_zpad
            end

            if patch then
                fontTable.patches[code] = {
                    patch = patch,
                    patchname = patchname,
                    width = patch.width,
                }
                -- Also store in patch cache in case it's raw-cached later
                cacheShit.patches[patch_name]      = patch
                cacheShit.patches[patch_name_zpad] = patch
            elseif tostring(code) == "32" then
                fontTable.patches[code] = {
                    width = 4,
                }
            end
        end
        cacheShit.fonts[font] = fontTable
    end
    
    return cacheShit.fonts[font]
end)

rawset(_G, "getFontWidth", function(v, font, scale, str)
	local ftable = cacheFont(v, font)
	local w = 0
	str = tostring(str)

	for i = 1, #str do
		local charCode = str:byte(i)
		-- Check both the patches table and direct access for backward compatibility
		local info = ftable.patches and ftable.patches[charCode] or ftable[charCode]
		local lastChar = i == #str
		if info then
			local offset = ftable.mono or info.width
			if not lastChar and not ftable.mono then
				offset = $ + (ftable.kerning or 0)
			end
			w = w + (offset * scale)
		end
	end

	return w
end)

-- TODO: maybe extend this a bit?
-- Modified drawInFont with per-letter effects
rawset(_G, "drawInFont", function(v, x, y, scale, font, str, flags, alignment, cmap, maxChars, lineHeight, effectFunc)
	str = tostring(str)
	if type(flags) ~= "number" then
		warnOnce("flag.typemismatch", tostring(flags), 
			"\x82WARNING:\x80 Flag type mismatch! (number expected, got " .. type(flags))
		flags = 0
	end

	if not ((flags or 0) & V_ALLOWLOWERCASE) then
		str = str:upper()
	end
	flags = flags & ~V_ALLOWLOWERCASE

	-- Grab the relevant info (or build if new)
	local ftable = cacheFont(v, font)

	-- Find maximum character height for line stepping
	if not lineHeight then
		lineHeight = 0
		-- Iterate through all characters in patches table
		for _, info in pairs(ftable.patches or ftable) do
			if info and type(info) == "table" and info.patch then
				lineHeight = max(lineHeight, info.patch.height * FRACUNIT)
			elseif type(info) != "table" then
				warnOnce("info.typemismatch", tostring(info), "\x82WARNING:\x80 Info type mismatch! (number expected, got " .. type(info) .. " of value " .. tostring(info) .. ")")
			end
		end
	else
		lineHeight = $ * scale
	end

	local maxWidth = 320*FRACUNIT

	-- Split into lines, preserving empty lines and trailing newline
	local lines = {}
	local pos = 1
	while true do
		local s, e = str:find("\n", pos, true)
		if not s then
			table.insert(lines, str:sub(pos))
			break
		end
		table.insert(lines, str:sub(pos, s - 1)) -- may be "" for blank line
		pos = e + 1
	end

	local wrappedLines = {}

	-- Function to measure string width
	local function getWidth(str)
		return getFontWidth(v, font, scale, str)
	end

	for _, line in ipairs(lines) do
		-- if line is empty, preserve it as an empty wrapped line
		if line == "" then
			table.insert(wrappedLines, "")
		else
			local words = {}
			for w in line:gmatch("%S+") do
				table.insert(words, w)
			end

			local current = ""
			for _, w in ipairs(words) do
				local test = (current == "" and w) or (current .. " " .. w)
				if getFontWidth(v, font, scale, test) <= maxWidth then
					current = test
				else
					table.insert(wrappedLines, current)
					current = w
				end
			end

			if current ~= "" then
				table.insert(wrappedLines, current)
			end
		end
	end

	-- Apply maxChars limit if specified
	if maxChars and maxChars > 0 then
		local charCount = 0
		local newWrapped = {}
		local done = false

		for _, line in ipairs(wrappedLines) do
			if done then break end
			local keep = ""
			for i = 1, #line do
				if charCount >= maxChars then
					done = true
					break
				end
				keep = keep .. line:sub(i, i)
				charCount = charCount + 1
			end

			if #keep > 0 then
				table.insert(newWrapped, keep)
			elseif not done then
				table.insert(newWrapped, "")
			end
		end
		wrappedLines = newWrapped
	end

	-- Draw all wrapped lines
	for lineIndex, line in ipairs(wrappedLines) do
		-- compute total width for alignment
		local totalWidth = 0
		for i = 1, #line do
			local charCode = line:byte(i)
			-- Check both the patches table and direct access for backward compatibility
			local info = ftable.patches and ftable.patches[charCode] or ftable[charCode]
			if info then
				totalWidth = totalWidth + FixedMul(info.width * FRACUNIT, scale)
			end
		end

		-- adjust x for alignment
		local xpos = x
		if alignment == "center" then
			xpos = xpos - totalWidth / 2
		elseif alignment == "right" then
			xpos = xpos - totalWidth
		end

		-- draw each char with potential effects
		for i = 1, #line do
			local code = line:byte(i)
			-- Check both the patches table and direct access for backward compatibility
			local info = ftable.patches and ftable.patches[code] or ftable[code]
			if info then
				local pname = info.patchname
				if pname and patchExists(v, tostring(pname)) then
					-- Default properties for this character
					local charProps = {
						x = xpos,
						y = y,
						scale = scale,
						patch = info.patch,
						flags = flags,
						cmap = cmap,
						char = string.char(code),
						charIndex = i,
						lineIndex = lineIndex,
						totalChars = #line
					}
					
					-- Apply effect function if provided
					if effectFunc and type(effectFunc) == "function" then
						charProps = effectFunc(charProps, v) or charProps
					end
					
					-- Draw with potentially modified properties
					v.drawScaled(charProps.x, charProps.y, charProps.scale, 
								charProps.patch, charProps.flags, charProps.cmap)
				end
				local offset = ftable.mono or (info.width + (ftable.kerning or 0))
				xpos = xpos + (offset * scale)
				
				-- DOOM-style: stop if we hit screen edge
				if xpos > maxWidth then
					break
				end
			end
		end

		-- Move to next line
		y = y + FixedMul(lineHeight, scale)
	end
end)

rawset(_G, "minimapDrawLine", function(v, x1, y1, x2, y2, color, flags, scale)
	color = color or 8
	flags = flags or 0
	scale = scale or FRACUNIT

	local sx1 = (x1 / scale)
	local sy1 = (y1 / scale)
	local sx2 = (x2 / scale)
	local sy2 = (y2 / scale)

	local dx = abs(sx2 - sx1)
	local dy = abs(sy2 - sy1)
	local sx = (sx1 < sx2) and 1 or -1
	local sy = (sy1 < sy2) and 1 or -1
	local err = dx - dy

	while true do
		v.drawFill(sx1, sy1, 1, 1, color|flags)
		
		if sx1 == sx2 and sy1 == sy2 then
			break
		end
		
		local e2 = err * 2
		
		if e2 > -dy then
			err = err - dy
			sx1 = sx1 + sx
		end
		
		if e2 < dx then
			err = err + dx
			sy1 = sy1 + sy
		end
	end
end)

rawset(_G, "cacheSprite", function(v, sprite, frame, rotation)
	local key = sprite .. "|" .. tostring(frame) .. "|" .. tostring(rotation)
	if not cacheShit.sprites then cacheShit.sprites = {} end
	
	if not cacheShit.sprites[key] then
		cacheShit.sprites[key] = v.cachePatch(sprite, frame, rotation)
	end
	return cacheShit.sprites[key]
end)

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

-- helper: convert a token to number/string/nil
local function parseToken(tok)
	if not tok or tok == "" then return nil end
	tok = tostring(tok)
	local low = tok:lower()
	if low == "nil" then return nil end
	-- hex like 0x... or #RRGGBB
	if tok:match("^0[xX][0-9a-fA-F]+$") then
		return tonumber(tok)
	end
	-- decimal number
	local n = tonumber(tok)
	if n then return n end
	-- otherwise return raw string
	return tok
end

-- build a colormap object (or nil) from raw code-value (string)
-- rules:
--  - empty / "nil" => nil
--  - "a,b,c" => v.getColormap(a,b,c) (empty entries become nil)
--  - single token: if numeric -> skin, else -> translation (third)
local function makeColormap(v, raw)
	if not raw or raw == "" then return nil end
	raw = tostring(raw)

	-- quick nil token
	if raw:lower() == "nil" then return nil end

	-- if contains comma -> parse CSV style (allow empty fields)
	if raw:find(",") then
		local parts = {}
		for s in raw:gmatch("([^,]*)") do
			table.insert(parts, s)
		end
		-- ensure at least 3 slots
		while #parts < 3 do table.insert(parts, "") end

		local skin = parseToken(parts[1])
		local color = parseToken(parts[2])
		local translation = parts[3] ~= "" and parts[3] or nil

		-- call v.getColormap with up to three args
		-- (pass nil for omitted ones)
		return v.getColormap(skin, color, translation)
	end

	-- no comma: single token
	-- numeric -> skin; otherwise treat as translation (third arg)
	local t = parseToken(raw)
	if type(t) == "number" then
		return v.getColormap(t)		   -- skin only
	else
		return v.getColormap(nil, nil, raw) -- translation only
	end
end

local function waveEffect(charProps, v)
	local offset = FixedMul(sin(FixedAngle(((leveltime + charProps.charIndex*7)*FRACUNIT)*5) or 0)*3, charProps.scale)
	charProps.y = charProps.y + offset
	return charProps
end

local function circleEffect(charProps, v)
	local yoffset = FixedMul(sin(FixedAngle(((leveltime + charProps.charIndex*7)*FRACUNIT)*5) or 0)*3, charProps.scale)
	local xoffset = FixedMul(cos(FixedAngle(((leveltime + charProps.charIndex*7)*FRACUNIT)*5) or 0)*3, charProps.scale)
	charProps.y = $ + yoffset
	charProps.x = $ + xoffset
	return charProps
end

local function shakeEffect(charProps, v)
	charProps.y = $ + v.RandomRange(-1, 1) * FRACUNIT
	charProps.x = $ + v.RandomRange(-1, 1) * FRACUNIT
	return charProps
end

kombi.effects = {
	wave = waveEffect,
	shake = shakeEffect,
	circle = circleEffect,
}

rawset(_G, 'L_DecimalFixed', function(str)
	if str == nil then return nil end
	local dec_offset = string.find(str,'%.')
	if dec_offset == nil then
		return (tonumber(str) or 0)*FRACUNIT
	end
	local whole = tonumber(string.sub(str,0,dec_offset-1)) or 0
	local decstr = string.sub(str,dec_offset+1)
	local decimal = tonumber(decstr) or 0

	if(decimal==0) then
		decstr = "0"
	end

	whole = $ * FRACUNIT
	local dec_len = string.len(decstr)
	decimal = $ * FRACUNIT / (10^dec_len)
	return whole + decimal
end)

rawset(_G, "drawFormattedText", function(v, x, y, scale, font, str, flags, alignment, cmap, lineHeight)
	-- Parse formatted segments
	local segments = {}
	local current = {text = "", color = cmap, flags = flags, effect = nil, font = font, scale = scale}
	
	-- Track previous font base height for &L scaling
	local previousFontBaseHeight = nil
	local currentFont = font

	local pos = 1
	for start, code, after in str:gmatch("()(&.-;)()") do
		if start > pos then
			local chunk = str:sub(pos, start - 1)
			if chunk ~= "" then
				table.insert(segments, {text = chunk, color = current.color, flags = current.flags, effect = current.effect, font = current.font, scale = current.scale})
			end
		end

		local codeType = code:sub(2,2)
		local codeValue = code:sub(3, #code - 1)

		if codeType == "C" then
			local raw = codeValue
			if raw == "" or raw:lower() == "nil" then
				current.color = nil
			else
				current.color = makeColormap(v, raw)
			end
		elseif codeType == "F" then
			current.flags = tonumber(codeValue) or flags
		elseif codeType == "I" then
			table.insert(segments, {icon = codeValue, color = current.color, flags = current.flags, effect = current.effect, font = current.font, scale = current.scale})
		elseif codeType == "E" then
			if codeValue == "" or codeValue:lower() == "nil" then
				current.effect = nil
			else
				current.effect = kombi.effects[codeValue]
				if not current.effect or type(current.effect) ~= "function" then
					warnOnce("effect.notfound", codeValue, 
						"\x82WARNING:\x80 Effect function '" .. codeValue .. "' not found or not a function! You may need to add it under 'kombi.effects'")
					current.effect = nil
				end
			end
		elseif codeType == "L" then
			-- Store current font base height before changing fonts
			if currentFont ~= codeValue then
				local currentFontTable = cacheFont(v, currentFont)
				local currentBaseHeight = 0
				for _, info in pairs(currentFontTable) do
					if info.patch then
						currentBaseHeight = max(currentBaseHeight, info.patch.height + 1)
					end
				end
				previousFontBaseHeight = currentBaseHeight
			end
			
			if codeValue == "" or codeValue:lower() == "nil" then
				current.font = font
				currentFont = font
				current.scale = scale  -- Reset to default scale
			else
				current.font = codeValue
				currentFont = codeValue
				
				-- Auto-adjust scale to maintain previous font height if we have a previous base height
				if previousFontBaseHeight then
					local newFontTable = cacheFont(v, codeValue)
					local newFontBaseHeight = 0
					for _, info in pairs(newFontTable) do
						if info.patch then
							newFontBaseHeight = max(newFontBaseHeight, info.patch.height + 1)
						end
					end
					
					if newFontBaseHeight > 0 then
						-- Calculate scale ratio based on base heights
						-- This maintains the visual height regardless of font size differences
						current.scale = FixedDiv(previousFontBaseHeight * scale, newFontBaseHeight * (current.scale or scale))
					else
						current.scale = scale  -- Fallback to default scale
					end
				else
					current.scale = scale  -- No previous height, use default scale
				end
			end
		elseif codeType == "S" then
			if codeValue == "" or codeValue:lower() == "nil" then
				current.scale = scale
			else
				current.scale = L_DecimalFixed(codeValue)
			end
		end

		pos = after
	end

	if pos <= #str then
		local tail = str:sub(pos)
		if tail ~= "" then
			table.insert(segments, {text = tail, color = current.color, flags = current.flags, effect = current.effect, font = current.font, scale = current.scale})
		end
	end

	-- Process newlines into multiple "render lines"
	local lines = { { } }
	local currentLine = lines[1]

	for _, seg in ipairs(segments) do
		if seg.text and seg.text:find("\n") then
			for part, nl in seg.text:gmatch("([^\n]*)(\n?)") do
				if part ~= "" then
					table.insert(currentLine, {
						text = part,
						color = seg.color,
						flags = seg.flags,
						effect = seg.effect,
						font = seg.font,
						scale = seg.scale,
						icon = nil
					})
				end
				if nl == "\n" then
					currentLine = {}
					table.insert(lines, currentLine)
				end
			end
		else
			table.insert(currentLine, seg)
		end
	end

	-- Calculate line widths for alignment
	local lineWidths = {}
	for li, line in ipairs(lines) do
		local w = 0
		for _, seg in ipairs(line) do
			local segScale = seg.scale or scale
			if seg.icon then
				local patch = cachePatch(v, seg.icon)
				w = $ + FixedMul(patch.width * FRACUNIT, segScale)
			elseif seg.text then
				w = $ + getFontWidth(v, seg.font or font, segScale, seg.text)
			end
		end
		lineWidths[li] = w
	end

	-- NEW: Calculate line heights for EACH line individually
	local lineHeights = {}
	for li, line in ipairs(lines) do
		local maxLineHeight = 0
		
		-- Calculate maximum height for this specific line
		for _, seg in ipairs(line) do
			if seg.text then
				local segFont = seg.font or font
				local segScale = seg.scale or scale
				local ftable = cacheFont(v, segFont)
				for _, info in pairs(ftable.patches) do
					if info.patch then
						maxLineHeight = max(maxLineHeight, (info.patch.height + 1) * segScale)
					end
				end
			elseif seg.icon then
				local segScale = seg.scale or scale
				local patch = cachePatch(v, seg.icon)
				maxLineHeight = max(maxLineHeight, (patch.height + 1) * segScale)
			end
		end
		
		-- Use provided lineHeight or calculated maximum for this line
		if not lineHeight then
			lineHeights[li] = maxLineHeight
		else
			lineHeights[li] = max(lineHeight * scale, maxLineHeight)
		end
	end

	-- Render each line with its own height
	local lineY = y
	for li, line in ipairs(lines) do
		local curX = x
		local currentLineHeight = lineHeights[li] -- Get height for this specific line

		-- alignment handling
		if alignment == "right" then
			curX = x - lineWidths[li]
		elseif alignment == "center" then
			curX = x - lineWidths[li]/2
		end

		for _, seg in ipairs(line) do
			local segScale = seg.scale or scale
			if seg.icon then
				local patch = cachePatch(v, seg.icon)
				-- Align icon to bottom of current line using currentLineHeight
				local iconY = lineY + (currentLineHeight - FixedMul(patch.height * FRACUNIT, segScale))
				v.drawScaled(curX, iconY, segScale, patch, seg.flags, seg.color)
				curX = $ + FixedMul(patch.width * FRACUNIT, segScale)
			elseif seg.text then
				local segFont = seg.font or font
				local ftable = cacheFont(v, segFont)
				local segHeight = 0
				
				-- Find the tallest character in this font segment
				for _, info in pairs(ftable.patches) do
					if info.patch then
						segHeight = max(segHeight, info.patch.height * segScale)
					end
				end
				
				-- Position text at bottom of current line using currentLineHeight
				local textY = lineY + (currentLineHeight - segHeight)
				
				drawInFont(v, curX, textY, segScale, segFont, seg.text, seg.flags, "left", seg.color, nil, nil, seg.effect)
				curX = $ + getFontWidth(v, segFont, segScale, seg.text)
			end
		end

		-- Advance to next line using this line's height
		lineY = $ + currentLineHeight
	end
end)

rawset(_G, "createAnimation", function(v, sprite, frames, speed, flags)
	return {
		sprite = sprite,
		frames = frames,
		speed = speed,
		flags = flags or 0,
		startTime = leveltime,
		getCurrentFrame = function(self)
			local frameNum = ((leveltime - self.startTime) / self.speed) % #self.frames
			return self.frames[frameNum + 1]
		end
	}
end)