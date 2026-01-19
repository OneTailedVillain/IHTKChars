-- No Cap v1.1 by Wumbo
-- Special thanks to Rumia1, whose implementation in Classic.wad provided some guidance for my own
-- speedinc, originalspeed, speedcap toggle and uhhh i forgot by ME!! IHTK!!! Hopefully you can't tell what was and wasn't mine...:eyes:

freeslot("sfx_mwresr")
sfxinfo[sfx_mwresr].caption = "Item Reserved"

addHook("ThinkFrame", function()
	for player in players.iterate do
		if not player.mo then continue end
		local skin = player.realmo.skin
		if not kombi.charDefs[skin] then continue end
		local speedbuff = player.kombi.speedinc or 0

		if not P_IsObjectOnGround(player.mo) then
			if (kombi.charDefs[player.realmo.skin].physFlags & kombi.MS.CLASSICAIRDRAG) then
				if player.mo.momz > 0 and player.mo.momz <= 24*FRACUNIT then
					if player.kombi.ignoreairdrag == 2 then
						player.kombi.ignoreairdrag = 1
					elseif not player.kombi.ignoreairdrag then
						player.mo.momx = $*98/100
						player.mo.momy = $*98/100
					end
				elseif player.kombi.ignoreairdrag == 1 then
					player.kombi.ignoreairdrag = nil
				end
			end
		end

		if (player.isxmomentum and not player.xmomtoggledoff) or (player.xmlastskin and not player.xmomtoggledoff) then
			if not kombi.charDefs[player.realmo.skin] then continue end
			local nuspeed = speedbuff
			player.fakenormalspeed = skins[player.mo.skin].normalspeed + nuspeed
			player.normalspeed = player.fakenormalspeed
			continue
		end
		local skinData = skins[skin]
		-- local heistSign = FangsHeist and FangsHeist.playerHasSign(player)

		if (not kombi.charDefs[skin] or not (kombi.charDefs[skin].physFlags & kombi.MS.NOCAP)) and not player.kombi.speedcap or heistSign then continue
		else
			-- Get movement speed of player proportional to scale
			player.realspeed = FixedDiv(FixedHypot(player.rmomx, player.rmomy), player.mo.scale)
			-- Get the character's default normalspeed
			if player.originalspeed == nil then
				player.originalspeed = skins[player.mo.skin].normalspeed
			end

			-- Temporarily negate effects of speed-increasing powerups to avoid disrupting later calculations
			if player.powers[pw_sneakers] or player.powers[pw_super] then
				if not player.fast then
					player.fast = true
					player.originalspeed = ($ * 3) / 5
					player.normalspeed = (skins[player.mo.skin].normalspeed * 3) / 5
				end
				player.realspeed = ($1 * 3) / 5
			elseif player.fast then
				player.fast = false
				player.originalspeed = skins[player.mo.skin].normalspeed
				player.normalspeed = skins[player.mo.skin].normalspeed
			end

			-- Prevent the movement speed value from exceeding normalspeed when the player is airborne
			-- The first tic after touching the ground is also taken into account
			if player.airborne or not P_IsObjectOnGround(player.mo) then
				player.realspeed = FixedMul($1, player.mo.friction)
			end
			player.airborne = not P_IsObjectOnGround(player.mo)

			-- Allow conservation of speed underwater by bringing movement speed value closer to normalspeed
			if player.mo.eflags & MFE_UNDERWATER and P_IsObjectOnGround(player.mo) then
				player.realspeed = $1 * 2
			end

			-- Make sure underwater speed adjustments don't carry over when the player exits water
			if player.underwater and not (player.mo.eflags & MFE_UNDERWATER) and player.realspeed > player.originalspeed then
				player.realspeed = $1 / 2
			end
			player.underwater = player.mo.eflags & MFE_UNDERWATER

			if player.kombi.speedcap then continue end

            -- Disable speed cap when movement speed value exceeds normalspeed
            -- This is done by adjusting the normalspeed to match the movement speed value on the fly
            local nuspeed = player.originalspeed + speedbuff
            if player.dashspeedinc then
                nuspeed = nuspeed + player.dashspeedinc
            end

            local onGround = P_IsObjectOnGround(player.mo)
            if onGround then
                -- on ground: allow up AND down
                if player.realspeed > player.normalspeed then
                    player.normalspeed = player.realspeed
                elseif player.realspeed <= nuspeed then
                    player.normalspeed = nuspeed
                end
            else
                -- in air: allow air drag to actually MAKE us go down to normal speed cap
                if player.realspeed < player.normalspeed then
                    player.normalspeed = player.realspeed
                end
                player.normalspeed = max(player.normalspeed, nuspeed)
            end

            -- Re‑apply effects of speed‑increasing powerups now that calculations are complete
            if player.fast then
                player.normalspeed = max(player.normalspeed, player.originalspeed * 5 / 3)
            end
		end
	end
end)

local function UpdatePlayerPowerUp(player)
	local currentShield = player.powers[pw_shield]
	local selectedItem = nil

	if currentShield == SH_ARMAGEDDON then -- we probably don't need this in actuality but i've heard horror stories of what happens when programmers touch stuff that doesn't seem to bear any load
		selectedItem = "fireflower"
	else
		if (currentShield & SH_FORCE) != 0 then
			currentShield = $&!SH_FORCEHP -- don't use your SH_FORCEHP to give power-ups you can't have kthxbai
		end
		for shieldFlag, curItem in pairs(kombiShieldToSMW) do
			if (currentShield & shieldFlag) != 0 and currentShield == shieldFlag then
				selectedItem = curItem
				break
			end
		end
	end
	if selectedItem then
		K_PushPowerUp(player, selectedItem) -- you can handle it i believe in you
	end
end

local function K_RunShieldCheck(player)
	if not (player.mo and player.mo.skin == "shayde" and player.powers[pw_shield] and K_GetSetting(player, "enableHealthSystem")) then return end
	UpdatePlayerPowerUp(player)
	player.powers[pw_shield] = 0
	P_RemoveShield(player)
end

local function PausedThinker(player)
	if not player.paused then return end
	player.mo.momx = 0 -- Don't move an INCH
	player.mo.momy = 0
	player.mo.momz = 0
	player.cmd.forwardmove = 0 -- stinkeye.png
	player.cmd.sidemove = 0
	player.cmd.buttons = 0 -- make 'em RESPECT stasis
	if (player.wl4kombitime or INT32_MIN) >= 0 then -- wanna make sure these values are actually valid
		player.wl4kombitime = $-1
	end
	if player.realmo.punchtime > 0 then
		player.realmo.punchtime = $+1
	end
end

addHook("PreThinkFrame", function(player)
	for player in players.iterate do
		if not player.mo then continue end
		PausedThinker(player)
		if player.incollectanim then
		if not kombiSMWItems[player.kombi.smwpowerupstate].collectfunc(player, player.kombi.clock) then
			player.kombi.clock = $ + 1
			else
				K_ResumeMomentum(player)
				player.incollectanim = nil
			end
		end
		if player.dashmode > 3*TICRATE-1 then
			if player.dashspeedinc < skins[player.realmo.skin].normalspeed then
				player.dashspeedinc = ($ or 0)+FRACUNIT/5
			end
		else
			player.dashspeedinc = 0
		end
	end
end)

addHook("PostThinkFrame", function(player)
	for player in players.iterate do
		if not player.mo then continue end
		if player.paused then
		if player.incollectanim and kombiSMWItems[player.kombi.smwpowerupstate].forcespr2 then
			player.mo.sprite2 = kombiSMWItems[player.kombi.smwpowerupstate].forcespr2
			else
				player.mo.sprite2 = player.freezesprite2
			end
			if player.incollectanim and not kombiSMWItems[player.kombismwpowerupstate].collectionanimatesplayer then
				player.mo.frame = player.freezeframe
			end
			player.drawangle = player.oldvel.angle
		end
	end
end)

addHook("ShieldSpawn", function(player)
	if not player.mo then return end
	K_RunShieldCheck(player)
end)

addHook("TouchSpecial", function(mobj,toucher)
	if mobj.skin != "shayde" then return end
	K_PushPowerUp(toucher, "fireflower")
	mobj.state = S_NULL
	return true
end, MT_FIREFLOWER)