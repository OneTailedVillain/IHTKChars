addHook("PlayerThink", function(player)
	if not player.mo then return end
	if not kombi.charDefs[player.realmo.skin] then return end
	
	player.acceleration = skins[player.realmo.skin].acceleration
	player.thrustfactor = skins[player.realmo.skin].thrustfactor
	
	if (player.pflags & PF_SPINNING)
	and not ((player.pflags & PF_STARTDASH) or player.isspindashing)
	and player.isspindashing == false
	and (abs(player.cmd.forwardmove) + abs(player.cmd.sidemove)) > 0
	and ((player.mo.eflags & MFE_JUSTHITFLOOR) or P_IsObjectOnGround(player.mo))
	and not (kombi.charDefs[player.realmo.skin].physFlags & kombi.MS.OLDSPINPHYS) then
		player.acceleration = skins[player.realmo.skin].acceleration
		player.thrustfactor = (skins[player.realmo.skin].thrustfactor)*20
		if player.realmo.headbashing and (player.realmo.state == S_BIONIK_SLIDESTART or player.realmo.state == S_BIONIK_SLIDE) then
			player.thrustfactor = $/3
		end
	elseif player.realmo.headbashing then
		player.acceleration = skins[player.realmo.skin].acceleration/2
		player.thrustfactor = skins[player.realmo.skin].thrustfactor*2
	end
	if player.kombimm and player.kombimm.sliding then
		player.thrustfactor = $/3
	end
	if player.mo.skin == "kombi" and ((player.pflags & PF_STARTDASH) or player.isspindashing) then
		player.thrustfactor = $*32
	end
	if player.kombi.nosteertimer then player.kombi.nosteertimer = $ - 1 end
	-- If we jumped and we just so happened to be spinning: nuh uh
	if not P_IsObjectOnGround(player.mo)
	and (kombi.charDefs[player.realmo.skin].physFlags & kombi.MS.NOROLLOCK)
    and (player.pflags & PF_SPINNING)
	and (player.pflags & PF_JUMPED) then
		player.pflags = $ & ~PF_SPINNING
	end
end)