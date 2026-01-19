-- TynkerSMS HUD (Super Mario Sunshine life HUD)
-- requires: shared_helpers.lua

local cachePatch = _K_HELPERS.cachePatch
local getColormap = _K_HELPERS.getColormap

-- Stupid hack to make v.drawScaled scaling not fuck itself
local smsoffsets = {
    [8] = {18, 36},
    [7] = {12, 61},
    [6] = {19, 83},
    [5] = {37, 98},
    [4] = {63, 95},
    [3] = {81, 82},
    [2] = {83, 57},
    [1] = {78, 34},
    [9] = {48, 60},
    [10] = {49, 16},
}

---@param v videolib
---@param player player_t
local function SMSunshineHUD(v, player)
    local xpos = 265
    local ypos = hudinfo[HUD_SCORE].y + 10
    local size = FRACUNIT / 2
    local gain = (((leveltime or 0) % 35) / 23 % 2) * FRACUNIT / 6

    v.drawScaled((xpos + 2) * FRACUNIT, (ypos + 5) * FRACUNIT, FRACUNIT / 2,
        cachePatch(v, "SMSLIFEBG"),
        (min(V_40TRANS + v.localTransFlag(), V_90TRANS) << V_ALPHASHIFT) | V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER,
        getColormap(v, SKINCOLOR_ORANGE)
    )

    -- main life icon (animated)
    local baseX = (xpos + (smsoffsets[9][1] / 2)) * FRACUNIT + ((smsoffsets[9][1] % 2) * (FRACUNIT / 2))
    local baseY = (ypos + (smsoffsets[9][2] / 2)) * FRACUNIT + ((smsoffsets[9][2] % 2) * (FRACUNIT / 2))
    v.drawScaled(baseX, baseY, size + (gain / 3), cachePatch(v, "SMSLIFEMAINE"), V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)

    if player and player.kombi and player.kombi.health then
        v.drawScaled(baseX, baseY, size + (gain / 3), cachePatch(v, "SMSLIFEMAIN"), V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
        if player.kombi.health < 8 then
            local alpha = min(((player.kombi.health + 2) << V_ALPHASHIFT) + v.localTransFlag(), V_90TRANS)
            v.drawScaled(baseX, baseY, size + (gain / 3), cachePatch(v, "SMSLIFEMAIN"),
                         (alpha) | V_REVERSESUBTRACT | V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
        end
    end

    for i = 1, 8 do
        local tickPatch = cachePatch(v, string.format("SMSLIFETICK%d", i))
        local tickX = (xpos + (smsoffsets[i][1] / 2)) * FRACUNIT + ((smsoffsets[i][1] % 2) * (FRACUNIT / 2))
        local tickY = (ypos + (smsoffsets[i][2] / 2)) * FRACUNIT + ((smsoffsets[i][2] % 2) * (FRACUNIT / 2))
        v.drawScaled(tickX, tickY, size + gain, tickPatch, V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)

        if player and player.kombi and (player.kombi.health or 0) >= i then
            local tickPatchFilled = cachePatch(v, string.format("SMSLIFETICK%d", i)) -- same patch name convention
            v.drawScaled(tickX, tickY, size + gain, tickPatchFilled, V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
        end
    end

    v.drawScaled((xpos + (smsoffsets[10][1] / 2)) * FRACUNIT + ((smsoffsets[10][1] % 2) * (FRACUNIT / 2)),
                 (ypos + (smsoffsets[10][2] / 2)) * FRACUNIT + ((smsoffsets[10][2] % 2) * (FRACUNIT / 2)),
                 FRACUNIT / 2, cachePatch(v, "SMSLIFETEXT"), V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)

    if player and player.kombi and player.kombi.health and player.kombi.health < 8 then
        local alpha = min(((player.kombi.health + 2) << V_ALPHASHIFT) + v.localTransFlag(), V_90TRANS)
        v.drawScaled((xpos + (smsoffsets[10][1] / 2)) * FRACUNIT + ((smsoffsets[10][1] % 2) * (FRACUNIT / 2)),
                     (ypos + (smsoffsets[10][2] / 2)) * FRACUNIT + ((smsoffsets[10][2] % 2) * (FRACUNIT / 2)),
                     FRACUNIT / 2, cachePatch(v, "SMSLIFETEXT"), (alpha) | V_REVERSESUBTRACT | V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
    end

    -- water meter (bottom set)
    xpos = 265
    ypos = hudinfo[HUD_LIVES].y - 40
    v.drawScaled((xpos + 2) * FRACUNIT, (ypos + 5) * FRACUNIT, FRACUNIT / 2, cachePatch(v, "SMSLIFEBG"),
                 (min(V_40TRANS + v.localTransFlag(), V_90TRANS) << V_ALPHASHIFT) | V_SNAPTORIGHT | V_SNAPTOBOTTOM | V_PERPLAYER,
                 getColormap(v, SKINCOLOR_COBALT))

    if player and player.smswater then
        local filled = (player.smswater * 30) / (100 * FRACUNIT)
        v.drawFill((xpos + 11), (ypos + 40) - filled, 5, filled, 131)
        v.drawFill((xpos + 16), (ypos + 40) - filled, 16, filled, 133)
    end
end

customhud.SetupItem("kombihealth", "TynkerSMS", SMSunshineHUD, "game", 3)