local cv_fov
local cv_glshearing

/*
	Code updated in Lua by GenericHeroGuy for libSG
	Ported to C by NepDisk and acutally made to work and fixed by Indev!(Thanks so much!)
	Badly uncapped in C by GenericHeroGuy
	original code by Lat'
	Code from SRB2Kart Saturn, retranslated to Lua with some edits by luigi budd
*/
rawset(_G, "K_GetScreenCoords",function(vid,p,cam, point, props)
	props = $ or {}
	local hofs = props.hofs or 0
	local dontclip = props.dontclip or false -- Dont make `result.offscreen = false` when the result goes off screen dimensions
	local interpmobj = props.interpmobj or false -- (SRB2-edit only) (WIP) Interpolates mobj state for "uncapped game" HUDs
	local noscalestart = props.noscalestart or false -- Returns positions for patches with V_NOSCALESTART
	local anglecliponly = props.anglecliponly or false -- Only clips the result if angle checks fail. Does not clip to screen dimensions.
	local viewoverride = props.viewoverride
	local checkpatch = props.checkpatch -- Optional: patch_t to check dimensions against
	local patchscale = props.patchscale or FRACUNIT -- Scale factor for the patch
	
	if not cv_glshearing
		cv_glshearing = CV_FindVar("gr_shearing")
	end
	if not cv_fov
		cv_fov = CV_FindVar("fov")
	end
	local x,y,scale
	local targx,targy,targz
	
	local dist
	local distfact
	local offset
	
	local xres,yres
	local fov, viewroll
	
	local onscreen = true
	if not (p and p.valid and point)
		onscreen = false
		return {x=0,y=0,onscreen=onscreen}
	end
	
	if (takis_custombuild and interpmobj)
		targx,targy,targz = vid.interpolateMobj(point)
	else
		targx = point.x
		targy = point.y
		targz = point.z
	end
	
	local isMobj = type(point) == "userdata" and userdataType(point) == "mobj_t"
	local camAngle = cam.angle
	local camAiming = cam.aiming
	local camPos = {x = cam.x, y = cam.y, z = cam.z}
	if (not cam.chase) -- in first-person
		if (P_GetLocalAngle ~= nil) --localaiming functions exist?
		and (p == consoleplayer or p == secondarydisplayplayer)
			camAngle = P_GetLocalAngle(p)
			camAiming = P_GetLocalAiming(p)
		elseif (SUBVERSION < 16) --assuming camera fix was merged into 2.2.16, and we're on 2.2.15
			local m = p.realmo
			camPos = {x = m.x, y = m.y, z = p.viewz}
			--sglib uses p.realmo.angle, so...
			camAngle = m.angle
			camAiming = p.aiming
		--if we ARE on 2.2.16 then do nothing, everythings already correct
		end
	end
	if (p.awayviewmobj and p.awayviewmobj.valid and p.awayviewtics > 0)
		local away = p.awayviewmobj
		--not on our camera?
		if not (away.x == camPos.x and away.y == camPos.y and away.z + 20*FU == camPos.z)
			camPos = {x = away.x, y = away.y, z = away.z + 20*FU}
			camAngle = away.angle
			camAiming = p.awayviewaiming
		end
	end
	if viewoverride ~= nil
		if viewoverride.angle ~= nil
			camAngle = viewoverride.angle
		end
		if viewoverride.aiming ~= nil
			camAiming = viewoverride.aiming
		end
		if viewoverride.x ~= nil
			camPos.x = viewoverride.x
		end
		if viewoverride.y ~= nil
			camPos.y = viewoverride.y
		end
		if viewoverride.z ~= nil
			camPos.z = viewoverride.z
		end
	end
	
	x = camAngle - R_PointToAngle2(camPos.x,camPos.y, targx,targy)
	
	distfact = cos(x)
	if distfact == 0 then distfact = 1; end
	if not (abs(x) < ANGLE_90)
		onscreen = false
	end
	
	if noscalestart
		xres = (vid.width()) << (FRACBITS-1)
		yres = (vid.height()) << (FRACBITS-1)
	else
		xres = (vid.width()/vid.dupx()) << (FRACBITS-1)
		yres = (vid.height()/vid.dupy()) << (FRACBITS-1)
	end
	fov = FixedDiv(xres, tan(FixedAngle(cv_fov.value/2)))
	viewroll = (p and p.valid) and p.viewrollangle or 0
	
	-- flipping
	local targflip = (isMobj and point.eflags & MFE_VERTICALFLIP)
	local srcflip = (p.pflags & PF_FLIPCAM) and (p.realmo.eflags & MFE_VERTICALFLIP)
	
	-- Y coordinate
	-- getting the angle difference here is a bit more involved...
	-- start by getting the height difference between the camera and target
	y = camPos.z - targz
	if (targflip)
		y = $ - ((point.height * 2) / 3)-- for some reason needs to be divided by "1.5" idk
	end
	if (hofs)
		y = $ - (targflip and -hofs or hofs)
	end
	
	dist = R_PointToDist2(camPos.x,camPos.y, targx,targy)
	
	local opengl = vid.renderer() == "opengl"
	if opengl and (cv_glshearing.value == 1
	or (cv_glshearing.value == 2 and cam.chase))
		opengl = false
	end
	
	if (opengl)
		local yang = R_PointToAngle2(0,0, dist,y) -- not perspective
		x = FixedMul(x, cos(yang)) -- perspective
		y = -camAiming - FixedDiv(yang, distfact)
		
		if not (abs(y) < ANGLE_90)
			onscreen = false
		end
		if splitscreen
			y = $ + ($/4)
		end
		if scrflip
			y = -$
		end
		y = FixedMul(tan(-y), fov) + yres -- project the angle to get our final Y coordinate
		dist = R_PointToDist2(0, 0, R_PointToDist2(targx,targy,camPos.x,camPos.y), targz - camPos.z)
	else
		local fovratio = FixedDiv(90*FU, 180*FU - FixedMul(cv_fov.value, 4*FU/3)-FU*-30)
		y = FixedDiv(y, FixedMul(dist,distfact))
		if scrflip
			y = -y
		end
		if y ~= INT32_MIN
			y = FixedMul(FixedDiv(y, fovratio), xres) + yres
		end
		offset = FixedMul(tan(camAiming), xres)
		
		if splitscreen
			offset = 17*$/120
		end
		offset = FixedDiv($, fovratio)
		if (scrflip)
			offset = -$
		end
		y = $ + offset
	end
	
	dist = FixedMul($, FixedDiv(cv_fov.value, 90*FU))
	scale = FixedDiv(yres, dist + 1)
	
	-- project the angle to get our final X coordinate
	x = FixedMul(tan(x), fov)
	if splitscreen
		x = ($/2) + (x/8)
	end
	x = $ + xres
	
	if viewroll
		local tempx = x
		x = FixedMul(cos(viewroll), tempx) - FixedMul(sin(viewroll), y)
		y = FixedMul(sin(viewroll), tempx) + FixedMul(cos(viewroll), y)
	end
	
	-- adjust coords for splitscreen
	if splitscreen
		y = y >> 1
		if (p == secondarydisplayplayer)
			y = $ + yres
		end
	end

	local xOffset = ((vid.width()/vid.dupx()) - BASEVIDWIDTH) << (FRACBITS - 1)
	local yOffset = ((vid.height()/vid.dupy()) - BASEVIDHEIGHT) << (FRACBITS - 1)

	if not noscalestart
		x = $ - xOffset
		y = $ - yOffset
	end
	
	-- Calculate scaled patch dimensions if a patch is provided for checking
	local patchWidth, patchHeight = 0, 0
	local patchLeft, patchTop = 0, 0
	if checkpatch and checkpatch.valid
		local scaled = FixedMul(scale, patchscale)
		patchWidth = FixedMul(checkpatch.width * FRACUNIT, scaled)
		patchHeight = FixedMul(checkpatch.height * FRACUNIT, scaled)
		patchLeft = FixedMul(checkpatch.leftoffset * FRACUNIT, scaled)
		patchTop = FixedMul(checkpatch.topoffset * FRACUNIT, scaled)
	end
	
	-- now clip in screenspace
	if not dontclip
		if abs(camAngle - R_PointToAngle2(camPos.x,camPos.y, targx,targy)) > FixedAngle(cv_fov.value)
			onscreen = false
		end
		
		-- Check if the patch (or point) is within screen bounds
		if checkpatch and checkpatch.valid
			-- Check patch boundaries with offsets
			-- Stupid hack alarm!! But it's because this was built for 320 by 200
			local leftEdge = x + patchLeft + patchWidth
			local rightEdge = leftEdge - patchWidth
			local topEdge = y + patchTop + patchHeight
			local bottomEdge = topEdge - patchHeight
			
			if leftEdge < -xOffset or rightEdge > (2*xres) or topEdge < -yOffset or bottomEdge > (2*yres)
				onscreen = false
			end
		else
			-- Original point-based checking
			if x < -xOffset or x > (2*xres) then
				onscreen = false
			end
			if y < -yOffset or y > (2*yres) then
				onscreen = false
			end
		end
	elseif anglecliponly
		if abs(camAngle - R_PointToAngle2(camPos.x,camPos.y, targx,targy)) > FixedAngle(cv_fov.value)
			onscreen = false
		end
	end
	
	return {x = x, y = y, scale = scale, onscreen = onscreen}
end)

rawset(_G, "SG_ObjectTracking", function(v, p, c, point, reverse, allowspectator, patch, patchScale)
	-- Use K_GetScreenCoords instead of the custom implementation
	local props = {
		hofs = 0,
		dontclip = false,--true, -- We'll handle clipping ourselves like the original
		interpmobj = false,
		noscalestart = false,
		anglecliponly = false
	}
	
	-- Add patch checking if a patch is provided
	if patch and patch.valid
		props.checkpatch = patch
		props.patchscale = patchScale or FRACUNIT
	end
	
	local coords = K_GetScreenCoords(v, p, c, point, props)
	
	-- Convert the result to match SG_ObjectTracking's expected format
	local result = {
		x = coords.x,
		y = coords.y,
		scale = coords.scale,
		onScreen = coords.onscreen,
		angle = 0, -- These would need additional calculation
		pitch = 0, -- These would need additional calculation
		fov = 0    -- These would need additional calculation
	}

	result.scale = FixedMul(result.scale, patchScale)

	return result
end)

local maxSize = FRACUNIT * 5 / 4
local resizeOnSecondTick = maxSize - (maxSize / 8)

hud.add(function(v, srcplayer)
    for player in players.iterate do
        if not player or not player.mo or not player.kombi or not player.kombi.drowning then continue end
        local targetPos = {
            x = player.mo.x, 
            y = player.mo.y, 
            z = player.mo.z + (player.mo.height * 3 / 4 * P_MobjFlip(player.mo))
        }
/*
        local targetPos = {
            x = 0,
            y = 0, 
            z = 0
        }
*/

		local patchName = "SADROWNNUM" .. player.kombi.drowning.number
		local patch = v.cachePatch(patchName)
        local patchPos = SG_ObjectTracking(v, srcplayer, camera, targetPos, false, true, patch, player.kombi.drowning.patchScale or 0)

        if patchPos.onScreen then
            v.drawScaled(patchPos.x, patchPos.y, patchPos.scale, patch)
        end
    end
end)

addHook("PlayerThink", function(player)
	player.kombi = $ or {}
    player.kombi.drowning = $ or {}

    local drownTicker = player.powers[pw_underwater] or 0

    if drownTicker == 12*TICRATE + 1 then
        P_PlayJingle(player, JT_DROWN)
	-- stupid fucking hack alarm!!
	-- prevents SRB2 from doing its own
	-- jingle which we CAN'T disable
    elseif drownTicker == 11*TICRATE + 1 then
        player.powers[pw_underwater] = $ - 1
    elseif drownTicker == 12*TICRATE and not player.kombi.drowning.dontAddBack then
        player.powers[pw_underwater] = $ + 1
        player.kombi.drowning.dontAddBack = true
    end

    local function ceil_div(a, b)
        if a <= 0 then return 0 end
        return (a + b - 1) / b
    end

    -- mapping from seconds -> displayed digit
    local function sec_to_digit(sec)
        -- preserve the "outside visible window => 5" behaviour
        if sec > 7 or sec <= 1 then
            return 5
        end
        if sec >= 6 then return 5 end
        if sec == 5 then return 4 end
        if sec == 4 then return 3 end
        if sec == 3 then return 2 end
        return 1 -- sec == 2 -> 1
    end

    -- If the timer is outside the visible window, reset and exit quickly
    if drownTicker > 7*TICRATE or drownTicker <= TICRATE then
        player.kombi.drowning.patchScale = 0
        player.kombi.drowning.number = 5
        -- reset popPending and prev_digit when timer fully expired
        if drownTicker <= TICRATE then
            player.kombi.drowning.dontAddBack = false
            player.kombi.drowning.popPending = nil
            player.kombi.drowning.prev_digit = nil
        end
        return
    end

    -- Handle shrink that must happen *one tick after* a pop.
    -- We check this at the start of the tick so a popPending set in the previous tick
    -- will be handled now (and won't be handled in the same tick it was set).
    if player.kombi.drowning.popPending then
        player.kombi.drowning.popPending = nil
    end

    -- compute current second and digit (live every tick)
    local currSec = ceil_div(drownTicker, TICRATE)
    local currDigit = sec_to_digit(currSec)

    -- read previous digit (may be nil on first run)
    local prevDigit = player.kombi.drowning.prev_digit

    -- live-update number every tick so HUD isn't jumpy
    player.kombi.drowning.number = currDigit

    -- if digit decreased compared to last tick, trigger the pop animation
    if prevDigit and currDigit < prevDigit then
        player.kombi.drowning.patchScale = resizeOnSecondTick or 0
    end

    -- grow patchScale smoothly toward maxSize if not popped
    if player.kombi.drowning.patchScale ~= maxSize then
        player.kombi.drowning.patchScale = min((player.kombi.drowning.patchScale or 0) + maxSize/35, maxSize)
    end

    -- store current digit for next tick comparison
    player.kombi.drowning.prev_digit = currDigit
end)

COM_AddCommand("k_setunderwater", function(player)
	player.powers[pw_underwater] = TICRATE * 25 / 2
end)

addHook("MobjThinker", function(mobj)
	S_StopSoundByID(mobj.target, sfx_buzz1)
	S_StopSoundByID(mobj.target, sfx_dwnind)
	mobj.state = S_NULL
end, MT_DROWNNUMBERS)

addHook("PlayerThink", function(player)
	player.kombi = $ or {}
    player.kombi.drowning = $ or {}

    local drownTicker = player.powers[pw_underwater] or 0

    -- === keep original jingle/add-back hack verbatim ===
    if drownTicker == 12*TICRATE + 1 then
        P_PlayJingle(player, JT_DROWN)
    elseif drownTicker == 11*TICRATE + 1 then
        player.powers[pw_underwater] = $ - 1
    elseif drownTicker == 12*TICRATE and not player.kombi.drowning.dontAddBack then
        player.powers[pw_underwater] = $ + 1
        player.kombi.drowning.dontAddBack = true
    end
    -- =====================================================

    -- integer ceil division (SRB2 truncates, so this is ceil)
    local function ceil_div(a, b)
        if a <= 0 then return 0 end
        return (a + b - 1) / b
    end

    -- mapping from seconds -> displayed digit (tweak as needed)
    local function sec_to_digit(sec)
        -- preserve the "outside visible window => 5" behaviour
        if sec > 7 or sec <= 1 then
            return 5
        end
        if sec >= 6 then return 5 end
        if sec == 5 then return 4 end
        if sec == 4 then return 3 end
        if sec == 3 then return 2 end
        return 1 -- sec == 2 -> 1
    end

    -- If the timer is outside the visible window, reset and exit quickly
    if drownTicker > 7*TICRATE or drownTicker <= TICRATE then
        player.kombi.drowning.patchScale = 0
        player.kombi.drowning.number = 5
        -- reset popPending and prev_digit when timer fully expired
        if drownTicker <= TICRATE then
            player.kombi.drowning.dontAddBack = false
            player.kombi.drowning.popPending = nil
            player.kombi.drowning.prev_digit = nil
        end
        return
    end

    -- Handle shrink that must happen *one tick after* a pop.
    -- We check this at the start of the tick so a popPending set in the previous tick
    -- will be handled now (and won't be handled in the same tick it was set).
    if player.kombi.drowning.popPending then
        player.kombi.drowning.popPending = nil
    end

    -- compute current second and digit (live every tick)
    local currSec = ceil_div(drownTicker, TICRATE)
    local currDigit = sec_to_digit(currSec)

    -- read previous digit (may be nil on first run)
    local prevDigit = player.kombi.drowning.prev_digit

    -- live-update number every tick so HUD isn't jumpy
    player.kombi.drowning.number = currDigit

    -- if digit decreased compared to last tick, trigger the pop animation
    if prevDigit and currDigit < prevDigit then
        player.kombi.drowning.patchScale = resizeOnSecondTick or 0
    end

    -- grow patchScale smoothly toward maxSize if not popped
    if player.kombi.drowning.patchScale ~= maxSize then
        player.kombi.drowning.patchScale = min((player.kombi.drowning.patchScale or 0) + maxSize/35, maxSize)
    end

    -- store current digit for next tick comparison
    player.kombi.drowning.prev_digit = currDigit
end)

COM_AddCommand("k_setunderwater", function(player)
	player.powers[pw_underwater] = TICRATE * 25 / 2
end)

addHook("MobjThinker", function(mobj)
	S_StopSoundByID(mobj.target, sfx_buzz1)
	S_StopSoundByID(mobj.target, sfx_dwnind)
	mobj.state = S_NULL
end, MT_DROWNNUMBERS)