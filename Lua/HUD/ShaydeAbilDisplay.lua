---@param v videolib
---@param player player_t
hud.add(function(v, player)
	if not player.mo then return end
	if player.mo.skin == "shayde" then
		local abilityMap = K_GetShaydeAbilityMap(player)
		local abilities = {
			{enabled = abilityMap.spindash, graphic = "ABIL_S2SPINDASH"},
			{enabled = abilityMap.peelout, graphic = "ABIL_CDPEELOUT"},
			{enabled = abilityMap.instashield, graphic = "ABIL_S3INSTA"}
		}
		local nameoffset
		local spacing
		local x
		local y
		if not (Style_Pack_Active and Style_ClassicVersion) then -- Classic Style checks
			nameoffset = kombiGetSMWLifeFontWidth(v,skins[player.mo.skin].hudname)/2
			spacing = 14
			x = 100-nameoffset
			y = 32
		else
			spacing = 14
			x = 16
			y = 163
		end
		for _, ability in ipairs(abilities) do
			if ability.enabled then
				if ability.graphic == "ABIL_S3INSTA" and player.powers[pw_shield] then
					v.drawScaled(x*FRACUNIT, y*FRACUNIT, FRACUNIT/2, v.cachePatch(ability.graphic), V_HUDTRANS, v.getColormap(nil, nil, "FriendInsideMe"))
				else
					v.drawScaled(x*FRACUNIT, y*FRACUNIT, FRACUNIT/2, v.cachePatch(ability.graphic), V_HUDTRANS)
				end
				x = $ + spacing
			end
		end
	end
end)