local function SafeFreeSlot(...)
	for _,slot in ipairs({...})
		if not rawget(_G, slot) freeslot(slot) end -- overlapping = wasting, how do we not waste (as many of) them? don't do it in the first place!
	end
end

SafeFreeSlot(
"SPR_KOMBIMMBUSTER","S_KOMBI_BUSTERPELLET","MT_KMM_BUSTERBULL","S_KOMBI_CHARGEDBUSTERPELLET","S_KOMBI_CHARGEDBUSTERPELLETBOOM","MT_KMM_BUSTERBULL2",
"sfx_kmmbus","sfx_kmmbcs","sfx_kmmbcl","sfx_kmmbcf",
"SPR_KOMBIMMCUTTER","S_KOMBI_ROLLINGCUTTER","MT_KMM_ROLLINGCUTTER","sfx_kmmcut",
"SPR_KOMBIMMSLASHER","S_KOMBI_ICESLASHER","MT_KMM_ICESLASHER","SKINCOLOR_KMM_ICESLASHER",
"SPR_KOMBIMMSTORM","S_KOMBI_FIRESTORM","MT_KMM_FIRESTORM","SKINCOLOR_KMM_FIRESTORM",
"SPR_KOMBIMMBOMB","S_KOMBI_HYPERBOMB","S_KOMBI_HYPERBOMBBOOM","S_KOMBI_HYPERBOMBBOOM2","MT_KMM_HYPERBOMB"
)

/*
Metal Blade: When thrown, it can pass through bricks -destroying them when touched- until it hits the edge of the screen, it can also do it to enemies, but only if it kills them. It also has high ammo and can be aimed in all eight directions.
Hard Knuckle: Very high damage, but can only hit one thing before it breaks. It can also be slightly aimed upwards or downwards.
Pharaoh Shot: This one is quite unique. It creates an orb above your head that you hurl at enemies. But not only is it a charge shot, but if you keep holding down the button, you can use it to damage enemies above you and break bricks with it!
Charge Kick: This allows you to do damage while dashing. It can also be toggled on and of to be able to dash normals
Flame Blast: When fired, you shoot a ball of fire. When it hits an enemy or brick, it turns into a wall of fire that is about as tall as Mega Man. The wall jabs upward twice
Super Arm: This nifty ability allows you to pick up bricks and use them as weapons. Get near a normal brick and press special. Once you have a brick in hand, press special again to launch it in a forwards arc in front of you. Plus, when the brick hits an enemy or another brick/block, it shatters and it's shrapnel can damage enemies, and break other bricks (only the debris of the thrown brick) only if it lands on them.
Screw Crusher: Fires a screw in an upwards arc. Can be used to hit airborne enemies.
Water Shield: Projects a shield made up of eight bubbles to protect you. Can also be launched at enemies.
Rush Coil: Mega Man's robot dog "Rush" will warp in. If you jump on Rush's back, you will get launched in the air.
Dr. Light's Hard Knuckle has been re-skinned to the Hornet Chaser,
	and his Bubble Shield has been re-skinned to be the Jewel Sattelite. The attacks act the same however.
Cut Man's Hard Knuckle has been re-skinned to the Drill Bomb,
	and his Bubble Shield has been re-skinned to the Star Crasher. The attacks act the same however.
Fire Man's Pharaoh Shot has been re-skinned to the Atomic Fire,
	his Bubble Shield has been re-skinned to the Scorch Wheel,
	and his Screw Crusher has been re-skinned to the Tackle Fire Enemy. The attacks act the same however.
Ice Man's Metal Blade has been re-skinned to the Ice Cracker,
	and his Flame Burst has been re-skinned to the Chill Spike. The attacks act the same however.
Also require:
Rolling Cutter (DONE)
Fire Storm
Ice Slasher
*/

states[S_KOMBI_BUSTERPELLET] = {
	sprite = SPR_KOMBIMMBUSTER,
	frame = A,
	tics = -1,
	var1 = 0,
	var2 = 0,
	nextstate = S_KOMBI_BUSTERPELLET
}

states[S_KOMBI_FIRESTORM] = {
	sprite = SPR_KOMBIMMSTORM,
	frame = A,
	tics = -1,
	var1 = 2,
	var2 = 2,
	nextstate = S_KOMBI_BUSTERPELLET
}

states[S_KOMBI_CHARGEDBUSTERPELLET] = {
	sprite = SPR_KOMBIMMBUSTER,
	frame = FF_ANIMATE|1,
	tics = -1,
	var1 = 3,
	var2 = 1,
	nextstate = S_KOMBI_CHARGEDBUSTERPELLET
}

states[S_KOMBI_CHARGEDBUSTERPELLETBOOM] = {
	sprite = SPR_KOMBIMMBUSTER,
	frame = FF_ANIMATE|5,
	tics = 3,
	var1 = 2,
	var2 = 1,
	nextstate = S_NULL
}

states[S_KOMBI_ROLLINGCUTTER] = {
	sprite = SPR_KOMBIMMCUTTER,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 3,
	var2 = 4,
	nextstate = S_KOMBI_ROLLINGCUTTER
}

states[S_KOMBI_ICESLASHER] = {
	sprite = SPR_KOMBIMMCUTTER,
	frame = FF_ANIMATE|A,
	tics = -1,
	var1 = 3,
	var2 = 4,
	nextstate = S_KOMBI_ROLLINGCUTTER
}

states[S_KOMBI_HYPERBOMB] = {
	sprite = SPR_KOMBIMMBOMB,
	frame = A,
	tics = -1,
	nextstate = S_KOMBI_ROLLINGCUTTER
}

states[S_KOMBI_HYPERBOMBBOOM] = {
	sprite = SPR_KOMBIMMBOMB,
	frame = B,
	action = A_HLExplode,
	tics = 0,
	var1 = 180*FRACUNIT, -- range
	var2 = 14, -- damage
	nextstate = S_KOMBI_HYPERBOMBBOOM2
}

states[S_KOMBI_HYPERBOMBBOOM2] = {
	sprite = SPR_KOMBIMMBOMB,
	frame = FF_ANIMATE|B,
	tics = 12,
	var1 = 12,
	var2 = 1,
	nextstate = S_NULL
}

mobjinfo[MT_KMM_BUSTERBULL] = {
spawnstate = S_KOMBI_BUSTERPELLET,
spawnhealth = 100,
deathstate = S_NULL,
speed = 35*FRACUNIT,
radius = 10*FRACUNIT,
height = 5*FRACUNIT,
dispoffset = 4,
flags = MF_NOGRAVITY|MF_MISSILE,
}

mobjinfo[MT_KMM_FIRESTORM] = {
spawnstate = S_KOMBI_FIRESTORM,
spawnhealth = 100,
deathstate = S_NULL,
speed = 40*FRACUNIT,
radius = 6*FRACUNIT,
height = 7*FRACUNIT,
dispoffset = 4,
flags = MF_NOGRAVITY|MF_MISSILE,
}

mobjinfo[MT_KMM_BUSTERBULL2] = {
spawnstate = S_KOMBI_CHARGEDBUSTERPELLET,
spawnhealth = 100,
deathstate = S_KOMBI_CHARGEDBUSTERPELLETBOOM,
speed = 50*FRACUNIT,
radius = 10*FRACUNIT,
height = 5*FRACUNIT,
dispoffset = 4,
flags = MF_NOGRAVITY|MF_MISSILE,
}

mobjinfo[MT_KMM_ROLLINGCUTTER] = {
spawnstate = S_KOMBI_ROLLINGCUTTER,
spawnhealth = 100,
deathstate = S_NULL,
speed = 22*FRACUNIT,
radius = 16*FRACUNIT,
height = 16*FRACUNIT,
dispoffset = 4,
flags = MF_NOGRAVITY|MF_BOUNCE|MF_GRENADEBOUNCE,
}

mobjinfo[MT_KMM_ICESLASHER] = {
spawnstate = S_KOMBI_ROLLINGCUTTER,
spawnhealth = 100,
deathstate = S_NULL,
speed = 22*FRACUNIT,
radius = 16*FRACUNIT,
height = 16*FRACUNIT,
dispoffset = 4,
flags = MF_NOGRAVITY|MF_MISSILE,
}

if not duke_roboinfo then rawset(_G, "duke_roboinfo", {}) end
duke_roboinfo[MT_KMM_BUSTERBULL] = { unshrinkable = true, damage = 9001, ringslingerdamage = true }

local SECUNIT = 1000 -- alternate version of FRACUNIT to better deal with 0.4

-- Helper function: converts a numeric string into a fixed-point integer.
-- It always checks for a decimal point. If none is found, the value is treated as whole.
local function parseFixed(numstr)
    if string.find(numstr, "%.") then
        -- Split into integer and fractional parts
        local intPart = tonumber(string.match(numstr, "^(.-)%.")) or 0
        local fracPartStr = string.match(numstr, "%.(.*)$") or "0"
        local fracPart = tonumber(fracPartStr) or 0
        local divisor = 10 ^ (#fracPartStr)
        return intPart * SECUNIT + (fracPart * SECUNIT) / divisor
    else
        return tonumber(numstr) * SECUNIT
    end
end

-- Main function: converts a time string (formats like "1.5", "2:30", "9:59:59.99", etc.)
-- into a tic count based on TICRATE.
local function timeToTics(timeStr)
    local totalFixedSeconds = 0
    local parts = {}

    -- Split the string on ':' (supports H:M:S, M:S, or just seconds)
    for part in string.gmatch(timeStr, "[^:]+") do
        table.insert(parts, part)
    end

    if #parts > 1 then
        -- Process seconds (always using parseFixed to check for decimals)
        local secondsFixed = parseFixed(parts[#parts])
        totalFixedSeconds = totalFixedSeconds + secondsFixed

        if #parts >= 2 then
            -- Process minutes: if a dot is found, handle it as a fractional minute; otherwise treat as whole.
            local minutesFixed = parseFixed(parts[#parts - 1])
            totalFixedSeconds = totalFixedSeconds + minutesFixed * 60
        end

        if #parts >= 3 then
            -- Process hours similarly.
            local hoursFixed = parseFixed(parts[#parts - 2])
            totalFixedSeconds = totalFixedSeconds + hoursFixed * 3600
        end
    else
        -- If there's no colon, treat the entire string as seconds.
        totalFixedSeconds = parseFixed(timeStr)
    end

    -- Multiply by TICRATE to convert fixed seconds into tics.
    -- Dividing by SECUNIT reverses the fixed-point multiplication.
    return (totalFixedSeconds * TICRATE) / SECUNIT
end

mobjinfo[MT_KMM_HYPERBOMB] = {
spawnstate = S_KOMBI_HYPERBOMB,
spawnhealth = 100,
xdeathstate = S_KOMBI_HYPERBOMBBOOM,
speed = 13*FRACUNIT,
radius = 16*FRACUNIT,
height = 16*FRACUNIT,
dispoffset = 4,
flags = MF_GRENADEBOUNCE,
}

skincolors[SKINCOLOR_KMM_ICESLASHER] = {
	name = "KMM_IceMan",
	ramp = {0,144,145,146,147,147,148,149,149,150,150,166,154,168,253,31},
	invcolor = SKINCOLOR_MINT,
	invshade = 8,
	accessible = false
}

skincolors[SKINCOLOR_KMM_FIRESTORM] = {
	name = "KMM_FireMan",
	ramp = {74,74,53,53,54,55,56,57,58,59,59,60,70,71,47,31},
	invcolor = SKINCOLOR_MINT,
	invshade = 8,
	accessible = false
}

---@class wepstat_t
---@field shotcost number Energy cost per shot
---@field damage number Damage dealt on hit
---@field firesound number Sound effect played when firing
---@field firedelay number Delay before next shot
---@field fuse? function (Optional) How long until the fireobject switches to its xdeathstate, in tics
---@field firefunc? function (Optional) Function executed on fire
---@field releasefunc? function (Optional) Function executed when releasing the fire button
---@field chargedelay? number (Optional) The amount of tics to wait before charging (if chargeable); should not be lower than firedelay.
---@field chargetime? number (Optional) Time to charge
---@field partchargedamage? number (Optional) How much damage a partial charge deals.
---@field chargedamage? number (Optional) How much damage a full charge deals.
---@field chargefiremobj? number (Optional) The mobj to spawn after charging the weapon
---@field shootmobj? number (Optional) The projectile type to spawn.
---@field chargedamage? number (Optional) Damage dealt when charged
---@field chargable? boolean (Optional) Whether charging is possible

---@class weapon_t
---@field energy number The energy cost of the weapon.
---@field weaponcolor number What color the player switches to when this weapon is selected.
---@field primary table The primary fire properties.
---@field nocharge? table The alternate fire (no charge) properties.
---@field megamanid? number The ID used to hook into the Rockman mod's damage functions.
local WeaponStat = {}
WeaponStat.__index = WeaponStat

---Creates a new instance of a WeaponStat.
---@param data table The table containing weapon configuration.
---@return WeaponStat
function WeaponStat:new(data)
    local self = setmetatable({}, WeaponStat)
    self.energy       = data.energy       or 0
    self.weaponcolor  = data.weaponcolor
    self.primary      = data.primary      or {}
    self.nocharge     = data.nocharge     or {}
    self.shootmobj    = data.shootmobj
    self.realname     = data.realname     or ""
    return self
end

-- Create instances for each weapon
local buster = WeaponStat:new({
    energy = 0,
    weaponcolor = SKINCOLOR_BIONIKCOLOR,
	megamanid = 0,
    primary = {
        shotcost         = 0,
        damage           = 2,
        firesound        = sfx_kmmbus,
        firedelay        = 6,
        chargeable       = true,               -- Flag to let the engine know this weapon supports charging.
        chargedelay      = 12,                 -- When to start the charging sound.
        chargetime       = timeToTics("1.102"),  -- Time needed to reach full charge.
        chargedamage     = 6,
        partchargedamage = 4,
        chargefiremobj   = MT_KMM_BUSTERBULL2,
    },
    nocharge = {
        shotcost  = 0,
        damage    = 2,
        firesound = sfx_hl1g17,
        firedelay = 6,
    },
})

local cutman = WeaponStat:new({
    energy = 28,
    weaponcolor = SKINCOLOR_SILVER,
    shootmobj = MT_KMM_ROLLINGCUTTER,
    primary = {
        shotcost = 1,
        damage = 1,
        firedelay = INT32_MAX,
    },
})

local bombman = WeaponStat:new({
    energy = 28,
    weaponcolor = SKINCOLOR_MINT,
    shootmobj = MT_KMM_HYPERBOMB,
    primary = {
        shotcost = 1,
        damage = 2,
        firesound = sfx_hl1g17,
        firedelay = 12,
		fuse = 85,
    },
})

local fireman = WeaponStat:new({
    energy = 28,
    weaponcolor = SKINCOLOR_KMM_FIRESTORM,
    shootmobj = MT_KMM_FIRESTORM,
    primary = {
        shotcost = 1,
        damage = 5,
        firesound = sfx_hl1g17,
        firedelay = 12,
    },
})

local metalman = WeaponStat:new({
    energy = 112,
    weaponcolor = SKINCOLOR_LATTE,
    shootmobj = MT_KMM_FIRESTORM,
    primary = {
        shotcost = 1,
        damage = 3,
        firesound = sfx_hl1g17,
        firedelay = 10,
    },
})

local quickman = WeaponStat:new({
    energy = 224,
    weaponcolor = SKINCOLOR_ROSY,
    shootmobj = MT_KMM_FIRESTORM,
    primary = {
        shotcost = 1,
        damage = 3,
        firesound = sfx_hl1g17,
        firedelay = 4,
    },
})

-- Map the instances by weapon ID for global access.
local weaponStatsTable = {
    buster = buster,
	cutman = cutman,
	bombman = bombman,
	fireman = fireman,
	metalman = metalman,
	quickman = quickman,
}

rawset(_G, "KMM_WpnStats", weaponStatsTable)