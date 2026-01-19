addHook("PlayerThink", function(player)
	if not player.kombi then return end
	player.kombi.inputAngle = R_PointToAngle2(0, 0, player.cmd.sidemove*FRACUNIT, player.cmd.forwardmove*FRACUNIT)
end)