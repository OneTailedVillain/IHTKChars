-- Remove the old timing constants since we're handling timing differently now
-- kombi.initToIntendedPos = 6 -- OBSOLETE
kombi.contentHoldTime = TICRATE -- how long to hold after reaching target positions
kombi.contentFadeTime = TICRATE/2 -- "fade out" time
kombi.iconMoveSpeed = 8 -- pixels per tic for movement animation

kombi.addMonitorContentEntry = function(player, monitor)
	-- allow for arbitrary monitor stuffs
	local isTable = type(monitor) == "table"

	-- make sure it exists
	player.kombi.monitorContents = $ or {}
	local contents = player.kombi.monitorContents
	
	-- Calculate target positions for all existing icons
	-- New icons start off-screen to the right, old icons maintain current x but get new targetx
	for i, content in ipairs(contents) do
		-- Each icon's target x position (spaced out with some padding)
		content.targetx = 160 + (#contents) * 16 - (i - 1) * 32
		-- Keep current x position but ensure y is set
		content.x = content.x or 160
		content.y = content.y or 100
		content.clock = 0
	end

	-- Add the new item (starts off-screen to the right)
	table.insert(contents, {
		x = -32, -- start off-screen right
		y = 160,
		clock = 0,
		targetx = 160 + (#contents) * 16 - (#contents) * 32, -- position for the new icon
		sprite = isTable and monitor.sprite or monitor or SPR_TVRI,
		frame = isTable and monitor.frame or C
	})
end

kombi.SPRToPatch = {
	[SPR_TVAR] = "TVARDISP",
	[SPR_TVAT] = "TVATDISP",
	[SPR_TVBB] = "TVBBDISP",
	[SPR_TVEG] = "TVEGDISP",
	[SPR_TVEL] = "TVELDISP",
	[SPR_TVFL] = "TVFLDISP",
	[SPR_TVFO] = "TVFODISP",
	[SPR_TVGV] = "TVGVDISP",
	[SPR_TVIV] = "TVIVDISP",
	[SPR_TVMY] = "TVMYDISP",
	[SPR_TV1P] = "TV1PDISP",
	[SPR_TVPI] = "TVPIDISP",
	[SPR_TVRC] = "TVRCDISP",
	[SPR_TV1K] = "TV1KDISP",
	[SPR_TVRI] = "TVRIDISP",
	[SPR_TVSS] = "TVSSDISP",
	[SPR_TVMX] = "TVMXDISP",
	[SPR_TVZP] = "TVZPDISP",
	--[SPR_TVTU] = "TVTUDISP",
	[SPR_TVWW] = "TVWWDISP",
}

hud.add(function(v, player)
	if not player.kombi.monitorContents then return end
	if not player.kombi.monitorContents[1] then return end

	local contents = player.kombi.monitorContents
	for k, content in pairs(contents) do
		-- get icon patch
		local patch
		if kombi.SPRToPatch[content.sprite] then
			patch = v.cachePatch(kombi.SPRToPatch[content.sprite])
		else
			patch = v.getSpritePatch(content.sprite, content.frame, 0)
		end

		if not patch then
			print("WARNING: Sprite " .. content.sprite .. " Frame " .. content.frame .. " isn't valid!")
			return
		end

		-- get BG patch independently
		local bg = v.cachePatch("SA1MONITORBG")

		local scale = FRACUNIT
		if content.clock then
			if content.clock > kombi.contentHoldTime then
				local fadeProgress = ((content.clock - kombi.contentHoldTime) * FRACUNIT) / kombi.contentFadeTime
				scale = FRACUNIT - fadeProgress
				if scale < 0 then scale = 0 end
			end
		end

		if scale > 0 then
			local iconScale = scale
			local bgScale = scale * 3/8

			-- BG centers itself based on its OWN offsets
			local bgOffsetX = (bg.leftoffset - bg.width/2) * bgScale
			local bgOffsetY = (bg.topoffset  - bg.height/2) * bgScale

			v.drawScaled(
				(content.x * FRACUNIT) + bgOffsetX,
				(content.y * FRACUNIT) + bgOffsetY,
				bgScale,
				bg
			)

			-- Icon centers ITSELF independently from BG
			local iconOffsetX = (patch.leftoffset - patch.width*2/4) * iconScale
			local iconOffsetY = (patch.topoffset  - patch.height*2/4) * iconScale

			v.drawScaled(
				(content.x * FRACUNIT) - iconOffsetX,
				(content.y * FRACUNIT) + iconOffsetY,
				iconScale,
				patch
			)
		end
	end
end)

COM_AddCommand("k_monitorset", function(player, type)
	if not player then
		return
	end
	kombi.addMonitorContentEntry(player, {
		sprite = SPR_TVRI
	})
end)

addHook("PlayerThink", function(player)
	if not player.kombi.monitorContents then return end
	local contents = player.kombi.monitorContents
	
	-- Don't progress if there are no contents
	if not contents[1] then return end
	
	-- Track if all icons have reached their targets
	local allAtTarget = true
	
	-- Move each icon towards its target
	for k, content in pairs(contents) do
		-- Move horizontally towards target
		if content.x < content.targetx then
			content.x = min(content.x + kombi.iconMoveSpeed, content.targetx)
			allAtTarget = false
		elseif content.x > content.targetx then
			content.x = max(content.x - kombi.iconMoveSpeed, content.targetx)
			allAtTarget = false
		end
	end
	
	-- Only advance the clock when all icons are in position
	if allAtTarget then
		-- Initialize clock if it doesn't exist
		if contents[1].clock == nil then
			for k, content in pairs(contents) do
				content.clock = 0
			end
		else
			-- Advance all clocks together
			for k, content in pairs(contents) do
				content.clock = ($ or 0) + 1
			end
			
			-- Check if we should remove the oldest icon (after fade completes)
			local firstContent = contents[1]
			if firstContent.clock > kombi.contentHoldTime + kombi.contentFadeTime then
				table.remove(contents, 1)
				
				-- Recalculate target positions for remaining icons since one was removed
				for i, content in ipairs(contents) do
					content.targetx = 160 - (i - 1) * 32
				end
			end
		end
	end
end)