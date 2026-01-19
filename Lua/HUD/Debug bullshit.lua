/*
---@param v videolib
---@param srcplayer player_t
hud.add(function(v, player)
	print(player.mo.eflags & MFE_GOOWATER, player.pflags & (PF_JUMPED|PF_SPINNING|PF_SLIDING), player.charflags & SF_NOSKID)
end)
*/