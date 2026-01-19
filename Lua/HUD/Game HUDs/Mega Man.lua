-- MegaMan-style HUD (BionikMM) + Ammo HUD (separate)
-- requires: shared_helpers.lua

local cachePatch = _K_HELPERS.cachePatch
local RenderMMBar = _K_HELPERS.RenderMMBar

-- Bionik main MM HUD
---@param v videolib
---@param player player_t
local function MManHUD(v, player)
    if not player or not player.kombimm then return end
    local mm = player.kombimm
    local wep = mm.weapon or "buster"
    local curpips = mm.curpips or 0

    local pipgraphic = cachePatch(v, "KMBIXTICK1")
    local nopipgraphic = cachePatch(v, "KMBIXTICK0")

    local healthCMap = v.getColormap(player.realmo and player.realmo.skin or nil, SKINCOLOR_GOLDENROD)

    local xpos, ypos = 302, hudinfo[HUD_SCORE].y + 72

    xpos = xpos - 16
    RenderMMBar(v, xpos, ypos, curpips, mm.maxpips or 1, 28, pipgraphic, nopipgraphic, healthCMap)
end

customhud.SetupItem("kombihealth", "BionikMM", MManHUD, "game", 3)

-- Bionik Ammo HUD (separate)
---@param v videolib
---@param player player_t
local function MManHUDAmmo(v, player)
    if not player or not player.kombimm then return end
    local mm = player.kombimm
    local pipgraphic = cachePatch(v, "KMBIXTICK1")
    local nopipgraphic = cachePatch(v, "KMBIXTICK0")

    local hoverBarCMap = v.getColormap(player.realmo and player.realmo.skin or nil, SKINCOLOR_SALMON)

    local xpos, ypos = 302, hudinfo[HUD_SCORE].y + 72

    -- Hover bar
    if mm.hovering or (mm.hovertime and mm.hovertime ~= kombi.maxHoverTime) then
        RenderMMBar(v, xpos - 16, ypos, mm.hovertime or 0, kombi.maxHoverTime, 18, pipgraphic, nopipgraphic, hoverBarCMap)
    end

    -- Weapon energy bar (if the weapon uses energy)
    local wepStats = KMM_WpnStats and KMM_WpnStats[mm.weapon or "buster"]
    if not wepStats or not wepStats.energy then return end

    local weaponColorMap = v.getColormap(player.realmo and player.realmo.skin or nil, wepStats.weaponcolor)
    local ammoPips = mm.ammo and mm.ammo[mm.weapon or "buster"] or 0

    xpos = xpos - 16
    RenderMMBar(v, xpos, ypos, ammoPips, wepStats.energy, 28, pipgraphic, nopipgraphic, weaponColorMap)
end

customhud.SetupItem("kombimmammo", "BionikMM", MManHUDAmmo, "game", 3)