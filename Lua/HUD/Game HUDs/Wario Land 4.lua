-- WL4 HUD (Wario Land 4 style)
-- requires: shared_helpers.lua

local helpers = _K_HELPERS
local cachePatch = helpers.cachePatch

---@param v videolib
---@param player player_t
local function WL4HUD(v, player)
    -- Constants
    local MAX_HEARTS_PER_ROW = 8
    local WARNING_BLINK_RATE = 53
    local WARNING_BLINK_THRESHOLD = 24
    local BASE_XPOS = 254
    local TICKBAR_Y_OFFSET = 7

    if not player or not player.kombi then return end

    -- Calculate actual health including shields
    local actualhealth = 0
    if player.kombi.health then
        local shield = player.powers and player.powers[pw_shield] or 0
        local fireflower = (shield & SH_FIREFLOWER) >> 9
        local force = (shield & SH_FORCE) >> 8
        local forceHP = (shield & SH_FORCEHP) + ((shield & SH_FORCE) >> 8)
        local whirlwind = (shield & SH_WHIRLWIND) >> 1
        local pity = (shield & SH_PITY)

        -- Combine shields / extras. keep it conservative and nil-safe.
        actualhealth = player.kombi.health + (fireflower or 0) + ((force and forceHP) or whirlwind or pity or 0)
    end

    local xpos = BASE_XPOS
    local ypos = hudinfo[HUD_SCORE].y + 12

    -- local maxHealth = max(actualhealth, player.kombi.maxhealth or 0)
	local maxHealth = (actualhealth - player.kombi.health) + player.kombi.maxhealth

    -- Offset so rows are centered when not full
    local offset = (MAX_HEARTS_PER_ROW - min(max(maxHealth, MAX_HEARTS_PER_ROW), MAX_HEARTS_PER_ROW)) * 4
    xpos = xpos + offset

    local combinedTime = (leveltime or 0) + (player.leveltimeadd or 0)
    local minihearts = player.kombi.minihearts or 0

    local tickbar
    if player.kombi.health ~= nil and minihearts > -10 then
        tickbar = cachePatch(v, "TICKBAR" .. tostring(minihearts))
    end

    -- Pre-cache patches
    local warningPatch = cachePatch(v, "WARIOHPW")
    local fullPatch = cachePatch(v, "WARIOHPF")
    local emptyPatch = cachePatch(v, "WARIOHPE")

    for i = 1, maxHealth do
        local currentX = xpos + (8 * ((i - 1) % MAX_HEARTS_PER_ROW))
        local currentY = ypos - (((i - 1) / MAX_HEARTS_PER_ROW) * -8)
        local patchToUse

        if player.kombi.health and player.kombi.health >= i then
            if actualhealth == 1 and ((combinedTime % WARNING_BLINK_RATE) <= WARNING_BLINK_THRESHOLD) then
                patchToUse = warningPatch
                if (combinedTime % WARNING_BLINK_RATE) == 0 then
                    S_StartSound(player.mo, sfx_wllowh)
                end
            else
                patchToUse = fullPatch
            end
        else
            if actualhealth >= i then
                -- blinking shield health
                patchToUse = (leveltime % 2 == 0) and fullPatch or emptyPatch
            else
                patchToUse = emptyPatch
            end
        end

        v.draw(currentX, currentY, patchToUse, V_HUDTRANS | V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
    end

    if tickbar then
        xpos = xpos - offset
        ypos = ypos + TICKBAR_Y_OFFSET + ((((max(maxHealth, K_GetSetting(player, "maxHealthWL4")) - 1) / MAX_HEARTS_PER_ROW)) * 8)
        v.draw(xpos, ypos, tickbar, V_HUDTRANS | V_SNAPTORIGHT | V_SNAPTOTOP | V_PERPLAYER)
    end
end

customhud.SetupItem("kombihealth", "KombiWL4", WL4HUD, "game", 3)