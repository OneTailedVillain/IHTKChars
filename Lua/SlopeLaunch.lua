local function FV3_Rotate(rotVec, axisVec, angle)
	// Rotate the point (x,y,z) around the vector (u,v,w)
	local ux,uy,uz = FixedMul(axisVec.x, rotVec.x), FixedMul(axisVec.x, rotVec.y), FixedMul(axisVec.x, rotVec.z)
	local vx,vy,vz = FixedMul(axisVec.y, rotVec.x), FixedMul(axisVec.y, rotVec.y), FixedMul(axisVec.y, rotVec.z)
	local wx,wy,wz = FixedMul(axisVec.z, rotVec.x), FixedMul(axisVec.z, rotVec.y), FixedMul(axisVec.z, rotVec.z)
	local sa = sin(angle)
	local ca = cos(angle)
	local ua = ux+vy+wz
	local ax,ay,az = FixedMul(axisVec.x,ua), FixedMul(axisVec.y,ua), FixedMul(axisVec.z,ua)
	local xs,ys,zs = FixedMul(axisVec.x,axisVec.x), FixedMul(axisVec.y,axisVec.y), FixedMul(axisVec.z,axisVec.z)
	local bx,by,bz = FixedMul(rotVec.x,ys+zs), FixedMul(rotVec.y,xs+zs), FixedMul(rotVec.z,xs+ys)
	local cx,cy,cz = FixedMul(axisVec.x,vy+wz), FixedMul(axisVec.y,ux+wz), FixedMul(axisVec.z,ux+vy)
	local dx,dy,dz = FixedMul(bx-cx, ca), FixedMul(by-cy, ca), FixedMul(bz-cz, ca)
	local ex,ey,ez = FixedMul(vz-wy, sa), FixedMul(wx-uz, sa), FixedMul(uy-vx, sa)

	rotVec.x, rotVec.y, rotVec.z = ax+dx+ex, ay+dy+ey, az+dz+ez
end

//
// P_QuantizeMomentumToSlope
//
// When given a vector, rotates it and aligns it to a slope
local function P_QuantizeMomentumToSlope(momentum, slope, reverse)
	local axis = {} // Fuck you, C90.

	if slope.flags & SL_NOPHYSICS then
		return // No physics, no quantizing.
    end

	axis.x = -slope.d.y
	axis.y = slope.d.x
	axis.z = 0

    local zangle = slope.zangle
    if reverse then zangle = InvAngle($) end
	FV3_Rotate(momentum, axis, zangle)
end

//
// P_SlopeLaunch
//
// Handles slope ejection for objects
local function P_FixSlopeLaunch(mo, worse)
	if not (mo.lslope.flags & SL_NOPHYSICS) // If there's physics, time for launching.
		and (mo.lslope.normal.x != 0
		or  mo.lslope.normal.y != 0) then
		// Double the pre-rotation Z, then halve the post-rotation Z. This reduces the
		// vertical launch given from slopes while increasing the horizontal launch
		// given. Good for SRB2's gravity and horizontal speeds.
		local slopemom = {}
		slopemom.x = mo.momx
		slopemom.y = mo.momy
		slopemom.z = mo.momz
        if worse then slopemom.z = $*2 end
		P_QuantizeMomentumToSlope(slopemom, mo.lslope, worse)

		mo.momx = slopemom.x
		mo.momy = slopemom.y
		mo.momz = slopemom.z
        if worse then mo.momz = $/2 end
	end
end

// Function to help handle landing on slopes
local function P_FixHandleSlopeLanding(thing, slope)
	local mom = {} // Ditto.
	if slope.flags & SL_NOPHYSICS or (slope.normal.x == 0 and slope.normal.y == 0) then
		-- No need to do more something just for more nothing.
		return
	end

	mom.x = thing.oldmom.x
	mom.y = thing.oldmom.y
	mom.z = thing.oldmom.z

	P_QuantizeMomentumToSlope(mom, slope, true)

	if P_MobjFlip(thing)*mom.z < 0 then // falling, land on slope
		thing.momx = mom.x
		thing.momy = mom.y
	end
end

-- for regular slope launches we can just reverse the math to undo the slope launch
-- but for landing, we lose the Z axis so we cant do that, so we just, get the speed from right before it happens
addHook("PlayerThink", function(player)
	player.mo.lslope = player.mo.standingslope
	player.mo.oldmom = {x = player.mo.momx, y = player.mo.momy, z = player.mo.momz}
end)
addHook("ThinkFrame", function()
	for player in players.iterate do
		if not player.mo then continue end
		if not (kombi.charDefs[player.mo.skin] and kombi.charDefs[player.mo.skin].physFlags & kombi.MS.DOSLOPELAUNCH) return end
		if player.mo.lslope ~= nil and (player.powers[pw_justlaunched]) and not P_PlayerInPain(player) and not player.powers[pw_tailsfly] then
			-- Set the latch so GFZ2 slope looks cooler
			player.kombi.ignoreairdrag = 2
			if (player.powers[pw_justlaunched] == 1) then
				P_FixSlopeLaunch(player.mo, true)
                P_FixSlopeLaunch(player.mo)
			else
				player.mo.momz = 3*($/2)
			end
		end
		if player.mo.eflags & MFE_JUSTHITFLOOR and player.mo.standingslope then
			P_FixHandleSlopeLanding(player.mo, player.mo.standingslope)
		end
	end
end)