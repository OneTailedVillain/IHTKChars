local itemBase = {
    hudgraphic = "ZELDABOW",
    pickupsfx = sfx_zldpickup,
    maxstack = 1,
    countsAsItem = true,
    onUse = function(player)
        if player.kombi.zelda.keyItems["arrow"] and player.kombi.zelda.keyItems["arrow"] > 0 and player.rings >= 1 then
            player.rings = player.rings - 1
            P_SpawnPlayerMissile(player.mo, MT_ZELDA_ARROW, 0)
            S_StartSound(player.mo, sfx_zarrow)
            return true  -- Successfully used
        end
        return false  -- Can't use
    end
}

kombi.zeldaitems = {}

kombi.zeldaitems["bow"] = {
    hudgraphic = "ZELDABOW",
    pickupsfx = sfx_zldpickup,
    maxstack = 1,  -- Only one bow can be carried
    countsAsItem = true,
    onUse = function(player)
        -- Requires arrow to function
        if player.kombi.zelda.keyItems["arrow"] and player.kombi.zelda.keyItems["arrow"] > 0 and player.rings >= 1 then
            player.rings = player.rings - 1
            P_SpawnPlayerMissile(player.mo, MT_ZELDA_ARROW, 0)
            S_StartSound(player.mo, sfx_zarrow)
            return true  -- Successfully used
        end
        return false  -- Can't use
    end
}

kombi.zeldaitems["arrow"] = {
    keyItem = true,  -- Doesn't count toward inventory limit
    onPickup = function(player)
        -- Give 10 arrows + 10 rings
        player.kombi.zelda.keyItems["arrow"] = (player.kombi.zelda.keyItems["arrow"] or 0) + 10
        player.rings = player.rings + 10
        return false  -- Don't add to regular inventory
    end
}

kombi.zeldaitems["lifepotion"] = {
    hudgraphic = "ZELDAPOTION",
    pickupsfx = sfx_zldheal,
    countsAsItem = true,
    onUse = function(player)
        player.health = player.maxhealth
        S_StartSound(player.mo, sfx_zheal)
        return true  -- Consume item
    end,
    onDeath = function(player)
        -- Auto-use on death
        player.health = player.maxhealth
        player.mo.health = player.maxhealth
        P_SetMobjState(player.mo, S_PLAY_STND)
        return true  -- Consume item
    end
}

kombi.zeldaitems["2ndpotion"] = {
    hudgraphic = "ZELDA2NDPOT",
    pickupsfx = sfx_zldheal,
    countsAsItem = true,
    onUse = function(player)
        player.health = player.maxhealth
        S_StartSound(player.mo, sfx_zheal)
        -- Transform into regular potion
        return "lifepotion"
    end
}

kombi.zeldaitems["bomb"] = {
    keyItem = true,  -- Special slot
    onPickup = function(player)
        player.kombi.zelda.keyItems["bomb"] = (player.kombi.zelda.keyItems["bomb"] or 0) + 4
        return false  -- Don't add to regular inventory
    end,
    onUse = function(player)
        if (player.kombi.zelda.keyItems["bomb"] or 0) > 0 then
            P_SpawnPlayerMissile(player.mo, MT_ZELDA_BOMB, 0)
            player.kombi.zelda.keyItems["bomb"] = player.kombi.zelda.keyItems["bomb"] - 1
            if player.kombi.zelda.keyItems["bomb"] <= 0 then
                return true  -- Remove when depleted
            end
        end
        return false
    end
}

kombi.zeldaitems["shield"] = {
    keyItem = true,
    passive = true,  -- Always active
    onAttacked = function(player, source, damage)
        -- Block frontal attacks when not attacking
        if not player.kombi.zelda.attacking and abs(AngleFixed(player.mo.angle) - AngleFixed(R_PointToAngle2(player.mo.x, player.mo.y, source.x, source.y))) < ANGLE_45 then
            -- Parry mechanic (custom1 pressed recently)
            if player.kombi.zelda.parrytime > leveltime then
                if source.player then  -- Reflect projectiles
                    source.flags = $1 | MF_BOUNCE
                else  -- Direct damage to enemies
                    P_DamageMobj(source, player.mo, player.mo, 1)
                end
                return 0  -- Block all damage
            end
            return damage / 2  -- Partial block
        end
        return damage  -- Full damage
    end
}

kombi.zeldaitems["heartcontainer"] = {
    onPickup = function(player)
        player.maxhealth = $ + 1  -- Increase max HP
        player.health = $ + 100
        return false  -- Immediately consumed, not stored
    end
}

kombi.zeldaitems["raft"] = {
    hudgraphic = "ZELDARAFT",
    pickupsfx = sfx_zldraft,
    countsAsItem = true,
    onWaterTouch = function(player)
        -- Auto-deploy on water
        player.kombi.zelda.rafting = true
        player.mo.flags = $1 | MF_NOGRAVITY
        return false  -- Don't consume
    end
}

COM_AddCommand("k_setzeldahp", function(player, hp)
	if not player then
		return
	end
	player.kombi.zelda = $ or {}
	player.kombi.zelda.health = hp
end)

COM_AddCommand("k_setzeldamax", function(player, max)
	if not player then
		return
	end
	player.kombi.zelda = $ or {}
	player.kombi.zelda.maxhealth = max
end)

/*
Items - {
    Bow - Not very useful on its own, but allows the Arrow to work if you get it
    Arrow - It costs 1 ring to fire (and only fires if you have the Bow), essentially acting like a Match Ring with a faster cooldown, and does not count towards the item limit
    Life Potion - Fully restores health once before disappearing, able to be used in the middle of a level or is automatically used on death
    2nd Potion - Fully restores health before turning into a Life Potion, able to be used in the middle of a level or is automatically used on death
    Bomb - Gives 4 bombs, which will stay in the inventory for as long as the player hasn't exhausted their supply. Does not count towards the item limit, as these have a limit of their own.
    Shield - Blocks all attacks from the front if you aren't attacking, and does not count towards the item limit. Pressing CUSTOM 1 while you have this 18 tics before you get hit parries the attack, either returning to sender if it was a projectile or directly hurting the enemy, otherwise
    Heart Container - Restores your health and adds one heart to your maximum total, not counting towards the item limit
    Raft - Automatically used when crossing water, allows the player to walk along it
}
*/

COM_AddCommand("k_zelditemgive", function(player, item)
	if not player then
		return
	end
	player.kombi.zelda = $ or {}
	player.kombi.zelda.inv[item] = nil
end)

-- I am Slenderman, collect my pages or something
-- Code by TwoTailedHero
local entriesPerPage = 9
local pageDisp = {}
local list = {
    "1", "2", "3", "4", "5", "6", "7", "8", "9", 
    "10", "11", "12", "13", "14", "15", "16", "17", "18"
}
-- Or whatever else you're storing, I guess
-- Just remember that this is restricted to number indexes (like the above)

for k, v in ipairs(list) do
    -- Find the last page
    local lastPage = #pageDisp
    
    -- If no pages exist or last page is full, create a new page
    if lastPage == 0 or #pageDisp[lastPage] >= entriesPerPage then
        pageDisp[lastPage + 1] = {}
        lastPage = lastPage + 1
    end
    
    -- Add the entry to the appropriate page
    table.insert(pageDisp[lastPage], v)
end

local function printTable(data, prefix)
	prefix = prefix or ""
	if type(data) == "table" then
		for k, v in pairs(data or {}) do
			local key = prefix .. k
			if type(v) == "table" then
				print("key " .. key .. " = a table:")
				printTable(v, key .. ".")
			else
				print("key " .. key .. " = " .. tostring(v))
			end
		end
	else
		print(data)
	end
end

printTable(pageDisp)