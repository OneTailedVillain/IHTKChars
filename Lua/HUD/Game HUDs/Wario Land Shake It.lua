-- WLSI HUD (Shake It style hearts)
-- requires: shared_helpers.lua

local cachePatch = _K_HELPERS.cachePatch

local spacing = 10

---@param v videolib
---@param player player_t
local function WLShakeItHUD(v, player)
    local hearts = player.kombi.maxhealth
    local xpos = 302 - (hearts * spacing)
    local ypos = hudinfo[HUD_SCORE].y + 12

    if not player or not player.kombi then return end

    for i = 1, hearts do
        local healthbar
        if (player.kombi.health or 0) / 2 >= i then
            healthbar = cachePatch(v, "SHAKEHP2")
        else
            if (player.kombi.health or 0) % 2 == 1 and (((player.kombi.health or 0) / 2) + 1) >= i then
                healthbar = cachePatch(v, "SHAKEHP1")
            else
                healthbar = cachePatch(v, "SHAKEHP0")
            end
        end
        v.draw(xpos + i * spacing, ypos, healthbar, V_40TRANS|V_SNAPTOLEFT|V_SNAPTOTOP|V_PERPLAYER)
    end
end

customhud.SetupItem("kombihealth", "StrykeWLSI", WLShakeItHUD, "game", 3)