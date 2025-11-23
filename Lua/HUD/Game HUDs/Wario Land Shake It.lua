-- WLSI HUD (Shake It style hearts)
-- requires: shared_helpers.lua

local cachePatch = _K_HELPERS.cachePatch

local function WLShakeItHUD(v, player)
    local xpos = 20
    local ypos = hudinfo[HUD_SCORE].y + 12
    local hearts = cv_kombiwlsihearts and cv_kombiwlsihearts.value or 8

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
        v.draw(xpos + i * 10, ypos, healthbar, V_40TRANS | V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
    end
end

customhud.SetupItem("kombihealth", "StrykeWLSI", WLShakeItHUD, "game", 3)