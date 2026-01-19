-- shared_helpers.lua
-- Shared helpers / caching / font setup used by the game HUDs.
-- Load this first.

local cache = {
    patches = {},
    colormaps = {}
}

local function cachePatch(v, patch)
    if not cache.patches[patch] then
        cache.patches[patch] = v.cachePatch(patch)
    end
    return cache.patches[patch]
end

local function getColormap(v, cmap)
    if not cache.colormaps[cmap] then
        cache.colormaps[cmap] = v.getColormap(nil, nil, cmap)
    end
    return cache.colormaps[cmap]
end

-- Generic "Mega Man" style vertical pip bar renderer (uses fixed-point helpers).
local function RenderMMBar(v, x, y, curpips, maxpips, totalpips, pipgraphic, nopipgraphic, colormap)
    -- draw top/bottom markers
    v.draw(x, y, cachePatch(v, "KMBIXSTART"), V_HUDTRANS)
    v.draw(x, y - totalpips * 2, cachePatch(v, "KMBIXEND"), V_HUDTRANS)

    local curFixed   = curpips * FRACUNIT
    local maxFixed   = maxpips * FRACUNIT
    local totalFixed = totalpips * FRACUNIT

    local ratio = FixedDiv(curFixed, maxFixed)
    local fillFixed = FixedMul(ratio, totalFixed)
    local fillCount = ((fillFixed + (FRACUNIT / 2)) / FRACUNIT) -- rounding to nearest

    for i = 1, totalpips do
        local graphic = (i <= fillCount) and pipgraphic or nopipgraphic
        v.draw(x, y - (i * 2), graphic, V_HUDTRANS, colormap)
    end
end

-- Font helpers (kept backward-compatible with the original usage)
if not customhud then rawset(_G, "customhud", {}) end
if not customhud.fonts then customhud.fonts = {} end

local function CreateNewFont(fontName, kerning, space, mono)
    if (type(kerning) ~= "number") then kerning = 0 end
    if (type(space) ~= "number") then space = 4 end

    local newFont = {
        name = fontName,
        kerning = kerning,
        space = space,
        mono = nil,
        patches = {},
        number = false
    }

    if (type(mono) == "number") then
        newFont.mono = mono
    end

    return newFont
end

-- compatibility: ensure SetupItem/AddItem are present
if not customhud.AddItem then
    customhud.AddItem = customhud.SetupItem
end

-- expose helpers
rawset(_G, "_K_HELPERS", {
    cachePatch = cachePatch,
    getColormap = getColormap,
    RenderMMBar = RenderMMBar
})