-- Zelda NES style HUD (ThorneZelda)
-- requires: shared_helpers.lua

local cachePatch = _K_HELPERS.cachePatch

---@param v videolib
---@param player player_t
local function ZeldaNESHUD(v, player)
    if not player or not player.kzelda then return end
    local heartParts = 2 -- half-heart system
    local heartsPerRow = 8

    local actualhealth = player.kzelda.health or 0
    local maxhearts = player.kzelda.maxhealth or 0
    local heartPrefix = player.kzelda.hearttheme or "NESZELD"

    local xpos = 251
    local ypos = hudinfo[HUD_SCORE].y + 12

    for i = 1, maxhearts do
        local heartValue = actualhealth - ((i - 1) * heartParts)
        local healthbar
        if heartValue >= heartParts then
            healthbar = cachePatch(v, heartPrefix .. tostring(heartParts))
        elseif heartValue > 0 then
            healthbar = cachePatch(v, heartPrefix .. tostring(heartValue))
        else
            healthbar = cachePatch(v, heartPrefix .. "0")
        end

        v.draw(xpos + (8 * ((i - 1) % heartsPerRow)),
               ypos - (((i - 1) / heartsPerRow) * -8),
               healthbar,
               V_HUDTRANS | V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
    end
end

customhud.SetupItem("kombihealth", "ThorneZelda", ZeldaNESHUD, "game", 3)