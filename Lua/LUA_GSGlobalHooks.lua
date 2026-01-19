kombi.flagblocklist = MF_MISSILE|MF_SCENERY|MF_AMBIENT|MF_BOSS|MF_NIGHTSITEM|MF_SPRING|MF_BOXICON|MF_FIRE|MF_PAIN

local function BoxIconSpawn(mo)
    local targetSkin = mo.target.skin
    local eligible = kombi.getGameID(targetSkin)

    if eligible then
        if mo.info.seesound == sfx_itemup then
            mo.info.seesound = sfx_saring
        end
	else
        if mo.info.seesound == sfx_saring then
            mo.info.seesound = sfx_itemup
        end
    end
end

local function setTwirlStatus(player, hForce, vForce, springAngle)
	local shouldFlip
	if vForce < 0 then
		vForce = $ * -1
		shouldFlip = true
	end
    local launchpitch = R_PointToAngle2(0, 0, hForce, vForce)
    local pitch       = ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, cos(springAngle)), vForce)
    local roll        = ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, sin(springAngle)), vForce)

    local fixedangle = AngleFixed(launchpitch)
    if K_GetSetting(player, "cdTwirl") == 2 
      or (K_GetSetting(player, "cdTwirl")
         and ((fixedangle > 30 * FRACUNIT and fixedangle < 120 * FRACUNIT)
           or (fixedangle > 210 * FRACUNIT and fixedangle < 300 * FRACUNIT))
      )
    then
        player.kombispringtwirl = true
    else
        player.kombispringtwirl = nil
    end

    if K_GetSetting(player, "sa1SpringBehavior") then
        player.kombi.springpitch = pitch
        player.kombi.springroll  = roll
		if shouldFlip then player.kombi.springpitch = $ + ANGLE_180 end
    end
end


local function SpringSFXReplace(mo, movemo)
    if not movemo.player then return end
    if not (movemo.z + movemo.height >= mo.z and movemo.z <= mo.z + mo.height) then return end
	if (movemo.eflags & MFE_SPRUNG) then return end

    local hForce      = mo.info.damage
    local vForce      = mo.info.mass * P_MobjFlip(mo)
    local springAngle = mo.angle

    if kombi.getGameID(movemo.skin) then
        setTwirlStatus(movemo.player, hForce, vForce, springAngle)
        if mo.info.painsound == sfx_spring then
            mo.info.painsound = sfx_saspng
        end

        movemo.player.kombi.ignoreairdrag = 2
    else
        if mo.info.painsound == sfx_saspng then
            mo.info.painsound = sfx_spring
        end
    end

    P_DoSpring(mo, movemo)
    return true
end

local spikeTops = {
	[MT_SPINCUSHION] = true,
}

local function trezFlipThinker(mobj)
	if not mobj then return end -- this somehow gets ran even during deletion?? wtf srb2
	if not mobj.valid then return end
	mobj.kombi = $ or {}
	if mobj.kombi.trezflip then
		mobj.rollangle = ANGLE_180
		mobj.mirrored = true
		if not mobj.kombi.grabbedby then
			mobj.kombi.trezflip = $ - 1
			if not mobj.kombi.trezflip and mobj.type == MT_KOMBI_ENEMYSTUN then
				local unstun = P_SpawnMobjFromMobj(mobj, 0, 0, 0, mobj.kombi.oldmobj)
				unstun.target = mobj.target
				unstun.tracer = mobj.tracer
				unstun.sprite = mobj.sprite
				unstun.state = mobj.kombi.oldstate
				unstun.frame = mobj.frame
				unstun.radius = mobj.radius
				unstun.height = mobj.height
				mobj.state = S_NULL
				return
			end
		end
	end
	if mobj.kombi.missile then
		mobj.kombi.missile = $ - 1
		if not mobj.kombi.missile then
			mobj.flags = $&~(MF_MISSILE|MF_GRENADEBOUNCE)
		else
			mobj.flags = $|MF_MISSILE|MF_GRENADEBOUNCE
		end
	end
	if not (mobj.kombi.grabbedby and mobj.kombi.grabbedby.valid) then return end
	P_SetOrigin(mobj,
		mobj.kombi.grabbedby.x + (cos(mobj.kombi.grabbedby.player.drawangle - ANGLE_90) * 20),
		mobj.kombi.grabbedby.y + (sin(mobj.kombi.grabbedby.player.drawangle - ANGLE_90) * 20),
		mobj.kombi.grabbedby.z + FRACUNIT * 50)
	mobj.momz = 0
	mobj.angle = mobj.kombi.grabbedby.player.drawangle
end

addHook("MobjThinker", trezFlipThinker, MT_KOMBI_ENEMYSTUN)
addHook("MobjThinker", trezFlipThinker, MT_SPIKE)

mobjinfo[MT_KOMBI_ENEMYSTUN].spawnstate = S_INVISIBLE

local function flipIfBootStomp(mo, movemo)
    -- Validate movemo
    if not movemo or not movemo.valid then return end
    -- Don't stomp on already stunned enemies
    if movemo.type == MT_KOMBI_ENEMYSTUN then return end
    -- Only Avaryce players can use this!
    if not mo.player or mo.skin ~= "avaryce" then return end

    -- Prevent certain flagged objects
    if movemo.flags & kombi.flagblocklist ~= 0 then return end

    -- Determine orientation multiplier
    local flip = P_MobjFlip(mo)

    -- Require downward velocity in player's orientation
    local vz = mo.momz * flip
    if vz >= 0 then
        -- Not moving downward, abort stomp
        return
    end

    -- Predict next vertical position
    -- Using one tic worth of velocity as prediction step
    local nextZ = mo.z + mo.momz
    -- Compute the top surface of the target (plus some leniency)
    local targetTop = movemo.z + movemo.height + 20*FRACUNIT

    -- In orientation space, ensure prediction crosses enemy's top
    if nextZ > targetTop then
        -- Next position still above the target surface, no stomp
        return
    end

    -- Passing both checks: perform boot-stomp
    if not spikeTops[movemo.type] then
        -- Copy object state and spawn stunned object
        local stunned = P_SpawnMobjFromMobj(movemo, 0, 0, 0, MT_KOMBI_ENEMYSTUN)
        stunned.kombi = { trezflip = TICRATE * 10, oldmobj = movemo.type, oldstate = movemo.state }
        stunned.target  = movemo.target
        stunned.tracer  = movemo.tracer
        stunned.sprite  = movemo.sprite
        stunned.frame   = movemo.frame
        stunned.radius  = movemo.radius
        stunned.height  = movemo.height
        stunned.rollangle = ANGLE_180
        movemo.state    = S_NULL

        -- Bounce player and stun object upward
        P_SetObjectMomZ(mo,      FRACUNIT * 6, false)
        P_SetObjectMomZ(stunned, FRACUNIT * 3, false)
        return false
    end
end

addHook("MobjCollide", flipIfBootStomp, MT_PLAYER)

local function MonitorDisp(target, _, src)
	if not src.player then return end
	kombi.addMonitorContentEntry(src.player, states[target.info.spawnstate].sprite)
end

/*
╔════════════════════════════╗═════════════════════════════════════════════════════════════════════════════════#
║     	ACTUAL CODE		     ║  Below is the actual core you want to use. Keep your local functions above it!
╚════════════════════════════╝═════════════════════════════════════════════════════════════════════════════════#
Legend:
type = The object type number. So MT_PLAYER, MT_THOK, MT_RING, etc.
INFO = The mobjinfo field. Same as if you were accessing mo.info.
SemiGlobal = A local table keeping track of which objects got hooks assigned already. Prevent duplication!
*/
local SemiGlobal = {}
local function GSAddonLoad(_)
	for type = 1,max(1, (#mobjinfo)-1) do local INFO=mobjinfo[type] if INFO==nil or (SemiGlobal[type]) then continue end --
		if (INFO.flags & MF_BOXICON) then --For all objects with the MF_MONITOR flag, add a hook!
			SemiGlobal[type] = true --Adding this is crucial! It prevents hooks from being added multiple times.
			addHook("MobjThinker", BoxIconSpawn, type) --This is how you should add hooks.
		end
		if (INFO.flags & MF_MONITOR) then
			SemiGlobal[type] = true
			addHook("MobjDeath", MonitorDisp, type)
		end
		if (INFO.flags & MF_SPRING) then
			SemiGlobal[type] = true
			addHook("MobjCollide", SpringSFXReplace, type)
		end
		if not (INFO.flags & kombi.flagblocklist) then
			SemiGlobal[type] = true
			addHook("MobjThinker", trezFlipThinker, type)
		end
	end
end

addHook("AddonLoaded", GSAddonLoad) --This hook makes sure to scan for new objects everytime a new mod is added.
GSAddonLoad(_) --Run the function once on initial load.

addHook("NetVars", function(network)
	SemiGlobal = network($) --Sync what's been added so far for netgame sanity.
end)