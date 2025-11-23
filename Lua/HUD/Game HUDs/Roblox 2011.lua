-- Roblox-style HUD (MiscRBLX)
-- requires: shared_helpers.lua

local cachePatch = _K_HELPERS.cachePatch
local getColormap = _K_HELPERS.getColormap

local function RobloxHUD(v, player)
    local xpos = 117
    local ypos = 170
    if not player then return end

    v.draw(xpos, ypos, cachePatch(v, "RBLXEDGE"), V_SNAPTOBOTTOM | V_PERPLAYER | V_FLIP)

    for i = 1, 86 do
        v.draw(86 + xpos - i, ypos, cachePatch(v, "RBLXBACK"), V_SNAPTOBOTTOM | V_PERPLAYER)

        local hpRatio = 0
        if player.rblxmaxhp and player.rblxmaxhp * FRACUNIT ~= 0 then
            hpRatio = (player.rblxhp * 86) / (player.rblxmaxhp * FRACUNIT)
        end

        if hpRatio >= i then
            if (player.rblxhp or 0) * 4 <= (player.rblxmaxhp or 0) * FRACUNIT then
                v.draw(86 + xpos - i, ypos, cachePatch(v, "RBLXTICK"), V_SNAPTOBOTTOM | V_PERPLAYER, getColormap(v, SKINCOLOR_RED))
            else
                v.draw(86 + xpos - i, ypos, cachePatch(v, "RBLXTICK"), V_SNAPTOBOTTOM | V_PERPLAYER, getColormap(v, SKINCOLOR_GREEN))
            end
        elseif player.rblxouch and (player.rblxouch * 80) / ((player.rblxmaxhp or 1) * FRACUNIT) >= i and player.rblxouchclock then
            local whitefade = player.rblxouchclock - 15
            local redfade = 9 - min(player.rblxouchclock, 9)
            v.draw(86 + xpos - i, ypos, cachePatch(v, "RBLXOUCHTICK"),
                   min((redfade << V_ALPHASHIFT) + v.localTransFlag(), V_90TRANS) << V_ALPHASHIFT | V_SNAPTOBOTTOM | V_PERPLAYER,
                   getColormap(v, SKINCOLOR_RED))
            v.draw(86 + xpos - i, ypos, cachePatch(v, "RBLXOUCHTICK"),
                   min((whitefade << V_ALPHASHIFT) + v.localTransFlag(), V_90TRANS) | V_SNAPTOBOTTOM | V_PERPLAYER,
                   getColormap(v, SKINCOLOR_WHITE))
        end
    end

    v.draw(xpos + 86, ypos, cachePatch(v, "RBLXEDGE"), V_SNAPTOBOTTOM | V_PERPLAYER)
    v.draw(xpos + 85, ypos, cachePatch(v, "RBLXTEXT"), V_SNAPTOBOTTOM | V_PERPLAYER)
end

customhud.SetupItem("kombihealth", "MiscRBLX", RobloxHUD, "game", 3)