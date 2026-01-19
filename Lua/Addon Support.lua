local function isConstantFreeslotted(name)
    return pcall(function()
        local _ = _G[name]
    end)
end

local curHooks = {}    -- guard table so each hook only ever installs once

-- 1) caption utility & Adventure-Style rank setup

local function FreeSlotAndCaption(...)
    local args = {...}
    for i = 1, #args, 2 do
        local slotName, caption = args[i], args[i+1]
        if not _G[slotName] then
            local slotID = freeslot(slotName)
            if caption then
                sfxinfo[slotID].caption = caption
            end
        end
    end
end

-- Preload all the voice slots + captions
FreeSlotAndCaption(
    -- Kombi – SA2
    "sfx_serank", "Barely made it.",
    "sfx_sdrank", "Huh, no problem.",
    "sfx_scrank", "Just made it.",
    "sfx_sbrank", "Too easy! Piece of cake!",
    "sfx_sarank", "*Whistle* That was cool!",
    -- Shayde – SA2
    "sfx_herank", "I guess I'm not at full power here.",
    "sfx_hdrank", "Maybe I didn't try hard enough.",
    "sfx_hcrank", "That wasn't so hard.",
    "sfx_hbrank", "Hm. Too easy for me!",
    "sfx_harank", "Ultimate victory!",
    -- Stryke – SA1 & SA2
    "sfx_ncbest",  "That was easy.",
    "sfx_ncgood",  "Heh. Good enough.",
    "sfx_nclbad",  "I can do better than that.",
    "sfx_kerank",  ""
)

-- voice-line lookup by skin + rank
local ranktalks = {
    kombi = { E={sfx_kclbad,sfx_serank}, D={sfx_kcgood,sfx_sdrank}, C={sfx_kcgood,sfx_scrank},
              B={sfx_kcbest,sfx_sbrank}, A={sfx_kcbest,sfx_sarank} },
    shayde = { E=sfx_herank, D=sfx_hdrank, C=sfx_hcrank, B=sfx_hbrank, A=sfx_harank },
    stryke = { E=sfx_nclbad, D=sfx_ncgood, C=sfx_ncgood, B=sfx_ncbest, A=sfx_kerank },
}

-- Adventure Style Rank Quotes

local function TryInstallAdventureRank()
    if not curHooks.adventureRank
    and Style_Pack_Active
    and Style_AdventureVersion
    and Style_AdventureVersion > 3250
    then
        curHooks.adventureRank = true

        local API = tbsrequire("styles_api")

        -- reset our flag each tally
        API:event("TallySetup", function(player)
            player.kombihasranked = false
        end)

        -- fire once when the results-screen timer first ticks
        API:event("RankSetup", function(player, rank)
            if player.styles_tallytimer == TICRATE and not player.kombihasranked then
                local skin = player.mo.skin
                local talk = ranktalks[skin] and ranktalks[skin][rank]
                if talk then
					-- Only randomize if non-table
                    if type(talk)=="table" then
                        talk = talk[ A_RandomRange(1,#talk) ]
                    end
                    S_StartSound(nil, talk, player)
                end
            end
        end)
		
		addHook("PlayerThink", function(player)
			-- make sure we dont get rudely interrupted
			if player.styles_tallytimer == TICRATE then
                player.styles_tallytimer = $ + (TICRATE * 2/3)
				player.kombihasranked = true
			end
		end)

        print("Adventure-Style support installed.")
    end
end

-- Silverhorn blob hook

local function TryInstallSilverhornBlob()
    if not curHooks.silverhorn and Silverhorn then
        curHooks.silverhorn = true

        addHook("TouchSpecial", function(special, toucher)
            if not (special.valid and toucher.valid) then
                return true
            end
            local player = toucher.player
            player.kombi = player.kombi or {}
            if player.kombi.silverhornsprung then
                return true
            end

            if special.state == special.info.xdeathstate -- Is this even used???
               and P_DamageMobj(toucher, special, special)
            then
                return true
            end

            local ok =
               ( player and player.homing )
            or ( toucher.eflags & MFE_VERTICALFLIP ~= 0
                 and toucher.z + toucher.height < special.z + special.height )
            or ( toucher.eflags & MFE_VERTICALFLIP == 0
                 and toucher.z > special.z )

            if ok and not P_IsObjectOnGround(toucher) then
                player.kombi.wallkickcount    = 1
                player.kombi.silverhornsprung = true
            end
        end, MT_MINDSCAPE_BLOB1)

        print("Silverhorn support installed.")
    end
end

local function TryInstallFoodSupport()
	if foods and drinks and MT_FOOD then
		addHook("TouchSpecial", function(special, toucher)
            if not (special.valid and toucher.valid) then
                return
            end
            local player = toucher.player
			--print("Heal...")
        end, MT_FOOD)
	end
end

local function setTwirlStatus(player, hForce, vForce, springAngle)
	local shouldFlip
	if vForce < 0 then
		vForce = $ * -1
		shouldFlip = true
	end
    local pitch       = ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, cos(springAngle)), vForce)
    local roll        = ANGLE_90 - R_PointToAngle2(0, 0, FixedMul(hForce, sin(springAngle)), vForce)

    if K_GetSetting(player, "cdTwirl")
    then
        player.kombispringtwirl = true
    else
        player.kombispringtwirl = nil
    end

    if K_GetSetting(player, "sa1SpringBehavior") then
        player.kombi.springpitch = pitch
        player.kombi.springroll  = roll
		player.kombitwirlangle   = springAngle
		if shouldFlip then player.kombi.springpitch = $ + ANGLE_180 end
    end
end

local function TryInstallModernObjectSupport()
	if not isConstantFreeslotted("MT_DASHRING") then return end
	addHook("TouchSpecial", function(special, toucher)
		if not (special.valid and toucher.valid) then
			return
		end
		local player = toucher.player
		local boostForce = special.boostforce or 30
		local horizMom = cos(special.jmtpitch)*boostForce
		local vertiMom = sin(special.jmtpitch)*boostForce
		player.kombi.forcespring = TICRATE
		
		if udmf then
			if special.spawnpoint.args[0] & MTF_OBJECTSPECIAL then
				horizMom = $*2
			end
			if special.spawnpoint.args[0] & MTF_OBJECTFLIP then
				vertiMom = $/2
			end
		else
			if special.spawnpoint.options & MTF_OBJECTSPECIAL then
				horizMom = $*2
			end
			if special.spawnpoint.options & MTF_AMBUSH then
				vertiMom = $/2
			end
		end

		setTwirlStatus(player, horizMom, vertiMom, special.angle)
	end, MT_DASHRING)
end

local function TryInstallSolSestSupport()
	if isConstantFreeslotted("MT_GOLF") then
		local function DoSpecialKombiShit(thing,tmthing)
			if tmthing.type == MT_PLAYER then
				if tmthing.z + tmthing.height > thing.z and tmthing.z < thing.z + thing.height then
					tmthing.player.kombi.ignoreairdrag = 2
					tmthing.player.kombi.letsgogolfing = {angle = thing.angle}
				end
			end
		end

		addHook("MobjCollide", DoSpecialKombiShit, MT_GOLF)
		addHook("MobjMoveCollide", DoSpecialKombiShit, MT_GOLF)
	end
	print("Sol Sestancia support installed.")
end

local function TryInstallSRB2TPSupport()
	if not SRB2TP_ERA_INFO then return end
	if curHooks.srb2TP then return end

	-- TGF versions
	kombi.SPRToPatch[SPR_TBXB] = "TBXBDISP"
	kombi.SPRToPatch[SPR_TBXR] = "TBXRDISP"
	kombi.SPRToPatch[SPR_TBXS] = "TBXSDISP"

	-- Demo versions
	kombi.SPRToPatch[SPR_DBXB] = "DBXBDISP"
	kombi.SPRToPatch[SPR_DBXG] = "DBXGDISP"
	kombi.SPRToPatch[SPR_DBXI] = "DBXIDISP"
	kombi.SPRToPatch[SPR_DBXK] = "DBXKDISP"
	kombi.SPRToPatch[SPR_DBXR] = "DBXRDISP"
	kombi.SPRToPatch[SPR_DBXS] = "DBXSDISP"
	kombi.SPRToPatch[SPR_DBXY] = "DBXYDISP"

	-- Final demo versions
	kombi.SPRToPatch[SPR_FBXB] = "FBXBDISP"
	kombi.SPRToPatch[SPR_FBXE] = "FBXEDISP"
	kombi.SPRToPatch[SPR_FBXG] = "FBXGDISP"
	kombi.SPRToPatch[SPR_FBXI] = "FBXIDISP"
	kombi.SPRToPatch[SPR_FBXK] = "FBXKDISP"
	kombi.SPRToPatch[SPR_FBXM] = "FBXMDISP"
	kombi.SPRToPatch[SPR_FBXR] = "FBXRDISP"
	kombi.SPRToPatch[SPR_FBXS] = "FBXSDISP"
	kombi.SPRToPatch[SPR_FBXW] = "FBXWDISP"
	kombi.SPRToPatch[SPR_FBXY] = "FBXYDISP"

	-- 2.1 versions
	kombi.SPRToPatch[SPR_2BXB] = "2BXBDISP"
	kombi.SPRToPatch[SPR_2BXE] = "2BXEDISP"
	kombi.SPRToPatch[SPR_2BXG] = "2BXGDISP"
	kombi.SPRToPatch[SPR_2BXI] = "2BXIDISP"
	kombi.SPRToPatch[SPR_2BXK] = "2BXKDISP"
	kombi.SPRToPatch[SPR_2BXM] = "2BXMDISP"
	kombi.SPRToPatch[SPR_2BXP] = "2BXPDISP"
	kombi.SPRToPatch[SPR_2BXR] = "2BXRDISP"
	kombi.SPRToPatch[SPR_2BXS] = "2BXSDISP"
	kombi.SPRToPatch[SPR_2BXW] = "2BXWDISP"
	kombi.SPRToPatch[SPR_2BXY] = "2BXYDISP"

	-- Silver ring
	kombi.SPRToPatch[SPR_SILR] = "SILRDISP"

	print("Sonic Robo Blast 2: The Past support installed.")
	curHooks.srb2TP = true
end

-- Central "addon support" check

local function CheckAddons()
    TryInstallSilverhornBlob()
    TryInstallAdventureRank()
	TryInstallFoodSupport()
	TryInstallModernObjectSupport()
	TryInstallSolSestSupport()
	TryInstallSRB2TPSupport()
	if PlayerAnimInfo and not PlayerAnimInfo.kombi then
		PlayerAnimInfo.kombi = PlayerAnimInfo.sonic
		PlayerAnimInfo.kombi.dashFrames = {0, 1, 2, 3}
	end
end

-- run immediately, and again on every AddonLoaded event
CheckAddons()
addHook("AddonLoaded", CheckAddons)

function A_ExtraLife(mo)
	if use1upSound or CV_FindVar("1upsound").value or ultimatemode or not exerage then super(mo) return end
	
	if mo.target and mo.target.valid and mo.target.player then
		if mo.type == MT_1UP_ICON and mo.tracer then
			mo.sprite = SPR_TV1P
		end
		
		P_GiveCoopLives(mo.target.player,1,false)
		S_StartSound(nil,sfx_oneup)
	end
end