local shaydehud = {}

shaydehud.ShaydeSMW = {
    lives = function(v, player)
        local xpos, ypos = 36, 23
        if G_GametypeUsesLives() then
            local livesStr = (player.lives == INFLIVES) and "\22" or tostring(player.lives)
            local livesLen = #livesStr
            local lifeX = xpos - 12
            if livesLen > 2 then lifeX = lifeX - 8 end
            customhud.CustomFontString(v, lifeX, ypos, "*", "SMWHUDFONT", 0, "left", nil, SKINCOLOR_WHITE)
            if livesLen < 2 then lifeX = lifeX + 8 end
            customhud.CustomFontString(v, lifeX + 8, ypos, livesStr, "SMWHUDFONT", 0, "left", nil, SKINCOLOR_WHITE)
        end
    end,

    definitelynotlives = function(v, player)
        local xpos, ypos = 36, 16
        local hudname = skins[player.mo.skin].hudname
        local lifeWidth = customhud.CustomFontStringWidth(v, hudname, "SMWLIFEFONT", 1)
        customhud.CustomFontString(v, xpos - lifeWidth/2, ypos, hudname, "SMWLIFEFONT", 0, "left", nil, player.skincolor)
    end,

    treasure = function(v, player)
        local xpos, ypos = 136, 23
        local scoreStr = tostring(player.wl4score or 0)
        for i = 0, #scoreStr - 1 do
            local digit = (player.wl4score or 0) / (10^i) % 10
            if digit == 1 and i ~= (#scoreStr - 1) then digit = "1A" end
            local patchName = "SMWSTAR" .. tostring(digit)
            v.draw(xpos - (i * 8), ypos - 8, cachePatch(v, patchName))
        end
    end,

    time = function(v, player)
        local xpos, ypos = 208, 23
        local clockStr, clockpalette
        if kombi.hurryup then
            clockStr = tostring((FixedMul(kombi.disptime, 5 * FRACUNIT / 2)) / TICRATE)
            clockpalette = ((leveltime / 4) % 2 == 0) and SKINCOLOR_BRONZE or SKINCOLOR_RED
        else
            clockStr = tostring((FixedMul(player.realtime, 5 * FRACUNIT / 2)) / TICRATE)
            clockpalette = SKINCOLOR_BRONZE
        end
        v.draw(152, 16, cachePatch(v, "SMWTIME"))
        local timeWidth = customhud.CustomFontStringWidth(v, clockStr, "SMWHUDFONT", nil)
        customhud.CustomFontString(v, xpos - timeWidth, ypos, clockStr, "SMWHUDFONT", 0, "left", nil, clockpalette)
    end,

    score = function(v, player)
        local xpos, ypos = 304, 23
        local scoreText = tostring(player.score)
        local scoreWidth = customhud.CustomFontStringWidth(v, scoreText, "SMWHUDFONT", nil)
        customhud.CustomFontString(v, xpos - scoreWidth, ypos, scoreText, "SMWHUDFONT", 0, "left", nil, SKINCOLOR_WHITE)
    end,

    rings = function(v, player)
        local baseX = 304
        local ringsStr = tostring(player.rings)
        local adjust = max(0, #ringsStr - 2) * 8
        local xpos, ypos = baseX - adjust, 15
        customhud.CustomFontString(v, xpos - 40, ypos, "$", "SMWHUDFONT", 0, "left", nil, SKINCOLOR_BRONZE)
        customhud.CustomFontString(v, xpos - 32, ypos, "*", "SMWHUDFONT", 0, "left", nil, SKINCOLOR_WHITE)
        local coinpalette = (player.rings <= minrings) and (((leveltime / 8) % 2 == 0) and SKINCOLOR_WHITE or SKINCOLOR_RED) or SKINCOLOR_WHITE
        local xshift = min(0, #ringsStr - 2) * 8
        customhud.CustomFontString(v, xpos - 16 - xshift, ypos, ringsStr, "SMWHUDFONT", 0, "left", nil, coinpalette)
    end,

    reserve = function(v, player)
        local xpos, ypos = 152, 16
        v.draw(xpos, ypos, cachePatch(v, "SMWRESERVEBOX"))
        local curreserve = kombiSMWItems[player.kombismwreserveitem]
        if curreserve and curreserve.hudgraphic then
            v.draw(xpos, ypos, cachePatch(v, curreserve.hudgraphic))
        end
    end,
}

local globalOffset = 16

K_SetupFont("NSMBNUM",0,8)
shaydehud.ShaydeNSMB = {
    lives = function(v, player)
        local xpos, ypos = 56 - globalOffset, 8

        if G_GametypeUsesLives() then
            local livesStr = (player.lives == INFLIVES) and "\22" or tostring(player.lives)
            customhud.CustomFontString(v, xpos + 13, ypos, "*" .. string.format("%02d", livesStr), "NSMBNUM", 0, "left", nil, SKINCOLOR_WHITE)
        end
    end,

    treasure = function(v, player)
        local xpos, ypos = 136 - globalOffset, 16
        local scoreStr = tostring(player.wl4score or 0)
        customhud.CustomFontString(v, xpos, ypos, scoreStr, "NSMBNUM", 0, "right", nil, SKINCOLOR_WHITE)
    end,

    time = function(v, player)
        local xpos, ypos = 272 - globalOffset, 16
        local clockStr, clockpalette
        if kombi.hurryup then
            clockStr = tostring((FixedMul(kombi.disptime, 5 * FRACUNIT / 2)) / TICRATE)
            clockpalette = ((kombi.disptime / 4) % 2 == 0) and SKINCOLOR_SILVER or SKINCOLOR_RED
        else
            clockStr = tostring((FixedMul(player.realtime, 5 * FRACUNIT / 2)) / TICRATE)
            clockpalette = SKINCOLOR_SILVER
        end
        customhud.CustomFontString(v, xpos, ypos, "&" .. string.format("%03d", clockStr), "NSMBNUM", 0, "left", nil, clockpalette)
    end,

    score = function(v, player)
        local xpos, ypos = 256 - globalOffset, 16
        local scoreStr = tostring(player.score)
        customhud.CustomFontString(v, xpos, ypos, string.format("%09d", scoreStr), "NSMBNUM", 0, "right", nil, SKINCOLOR_WHITE)
    end,

    rings = function(v, player)
        local xpos = 56 - globalOffset
        local ringsStr = string.format("%02d", tostring(player.rings))
        local adjust = (#ringsStr - 2) * 8
        local ypos = 24
        customhud.CustomFontString(v, xpos, ypos, "$*", "NSMBNUM", 0, "left", nil, SKINCOLOR_WHITE)
        local coinpalette = (player.rings <= minrings) and (((leveltime / 8) % 2 == 0) and SKINCOLOR_WHITE or SKINCOLOR_RED) or SKINCOLOR_WHITE
        customhud.CustomFontString(v, xpos + 27 - adjust, ypos, string.format("%02d", ringsStr), "NSMBNUM", 0, "left", nil, coinpalette)
    end,

    reserve = function(v, player)
        local xpos, ypos = 152 - globalOffset, 16
        v.draw(xpos, ypos, cachePatch(v, "SMWRESERVEBOX"))
        local curreserve = kombiSMWItems[player.kombismwreserveitem]
        if curreserve and curreserve.hudgraphic then -- we do a bit of patch offsetting trickery with the reserve box to get this to look "proper"
            v.draw(xpos, ypos, cachePatch(v, curreserve.hudgraphic))
        end
    end,
}

local function drawShaydeHUD(item, v, player)
    local t = player.kombi.shaydehudtype or "ShaydeSMW" -- or ShaydeNSMB
	if player.mo.skin != "shayde" then return end
	if not hud.enabled("lives") then
		if K_IsHub() then return end
	end
    local hudtype = shaydehud[t]
    if hudtype and hudtype[item] then
        hudtype[item](v, player)
    end
end

COM_AddCommand("k_setshaydehud", function(player, type)
	if not player
		return
	end
	player.kombi = $ or {}
	player.kombi.shaydehudtype = shaydehud[type] and type or $
end)

-- Register all HUD items with a generic dispatcher
local items = { "lives", "definitelynotlives", "treasure", "time", "score", "rings", "reserve" }
for _, item in ipairs(items) do
    customhud.AddItem(item, "ShaydeMario", function(v, player)
        drawShaydeHUD(item, v, player)
    end, "game", 3)
end