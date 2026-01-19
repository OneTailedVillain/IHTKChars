-- Roblox-style HUD (MiscRBLX) — genericized bar drawing
-- requires: shared_helpers.lua

local cachePatch = _K_HELPERS.cachePatch
local getColormap = _K_HELPERS.getColormap

---@param v videolib
---@param xpos integer
---@param ypos integer
---@param width integer
---@param curhp integer
---@param maxhp integer
---@param ouch integer
---@param ouchclock integer
---@param showText boolean
local function drawRobloxBar(v, xpos, ypos, width, curhp, maxhp, ouch, ouchclock, showText)
    local flagsBase = V_SNAPTOBOTTOM | V_PERPLAYER
    local leftEdgeFlags = flagsBase | V_FLIP
    local rightEdgeFlags = flagsBase

    -- Left edge (flipped)
    v.draw(xpos, ypos, cachePatch(v, "RBLXEDGE"), leftEdgeFlags)

    -- compute hp ratio in same style as original code
    local hpRatio = 0
    if (maxhp and maxhp * FRACUNIT ~= 0) and curhp then
        hpRatio = (curhp * width) / (maxhp * FRACUNIT)
    end

    -- draw ticks
    for i = 1, width do
        local dx = xpos + (width - i)

        -- background tick
        v.draw(dx, ypos, cachePatch(v, "RBLXBACK"), flagsBase)

        -- full/filled tick
        if hpRatio >= i then
            -- original low-HP check: red if <= 25% (hp * 4 <= maxhp * FRACUNIT)
            if (curhp or 0) * 4 <= (maxhp or 0) * FRACUNIT then
                v.draw(dx, ypos, cachePatch(v, "RBLXTICK"), flagsBase, getColormap(v, nil, SKINCOLOR_RED))
            else
                v.draw(dx, ypos, cachePatch(v, "RBLXTICK"), flagsBase, getColormap(v, nil, SKINCOLOR_GREEN))
            end

        -- ouch / flash effect (keeps original math and fades)
        elseif ouch and ouchclock and (ouch * width) / ((maxhp or 1) * FRACUNIT) >= i then
            local whitefade = ouchclock - 15
            local redfade = 9 - math.min(ouchclock, 9)

            -- red part (alpha scaled)
            v.draw(
                dx, ypos, cachePatch(v, "RBLXOUCHTICK"),
                math.min((redfade << V_ALPHASHIFT) + v.localTransFlag(), V_90TRANS) << V_ALPHASHIFT | flagsBase,
                getColormap(v, nil, SKINCOLOR_RED)
            )

            -- white part (alpha scaled)
            v.draw(
                dx, ypos, cachePatch(v, "RBLXOUCHTICK"),
                math.min((whitefade << V_ALPHASHIFT) + v.localTransFlag(), V_90TRANS) | flagsBase,
                getColormap(v, nil, SKINCOLOR_WHITE)
            )
        end
    end

    -- Right edge and optional text patch (keeps original behavior)
    v.draw(xpos + width, ypos, cachePatch(v, "RBLXEDGE"), rightEdgeFlags)
    if showText then
        v.draw(xpos + width - 1, ypos, cachePatch(v, "RBLXTEXT"), rightEdgeFlags)
    end
end

---@param v videolib
---@param player player_t
local function RobloxHUD(v, player)
    local xpos = 117
    local ypos = 170
    if not player then return end

    drawRobloxBar(
        v, xpos, ypos, 86,
        player.rblxhp or 0,
        player.rblxmaxhp or 0,
        player.rblxouch or 0,
        player.rblxouchclock,
        true
    )
end

customhud.SetupItem("kombihealth", "MiscRBLX", RobloxHUD, "game", 3)