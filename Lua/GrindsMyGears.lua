local function SafeFreeSlot(...)
	for _,slot in ipairs({...}) do
		if not rawget(_G, slot) then freeslot(slot) end -- Ensure we don't accidentally overlap existing freeslots
	end
end

SafeFreeSlot("S_PLAY_KMBI_COOLPOSE", "SPR2_TAUN")

states[S_PLAY_KMBI_COOLPOSE] = {
	sprite = SPR_PLAY,
	frame = SPR2_TAUN,
	tics = TICRATE*2/3,
	nextstate = S_PLAY_JUMP
}

-- GSRail properties, built more to lean towards SA2. Copied and pasted? Who cares, it's allowed!
local RAIL = GS_RAILS -- do this to enable even more laziness, woohoo!
if GS_RAILS_SKINS==nil then rawset(_G,"GS_RAILS_SKINS",{}) end
GS_RAILS_SKINS["kombi"] = {
	["S_SKIN"] = {
	JUMP = true, --You can jump off rails with the jump button!
	JUMPBOOST = true, --Gain a minor jumpboost when jumping off a rail? (Up to a certain limit.)
	AIRDRAG = 44, --Airdrag time in tics after hopping off a rail. (35 tics = 1 second)

	SIDEHOP = 44, --Specifies the speed of your sidehop speed. If 0, you can't sidehop at all!
	SIDEHOPARC = 0, --If not 0, adds a vertical arc when sidehopping, creating an "arced" sidehop like in modern games.
	SIDEFLIP = SPR2_SPNG, --Do a Modern-style sideflip? Specify a sprite here to use for it! (I recommend SPR2_SPNG for most chars)
	SIDEHOPTIME = 9, --How many tics your sidehop is considered active. If you have a slow sidehop, you probably want more time.

	EMERGENCYDROP = true, --If true, you can press CUSTOM3 to emergency-drop through rails.
	CROUCH = true, --If true, you can "crouch" by holding SPIN, gaining more favorable slope momentum at the cost of balance.
	CROUCHBUTTON = BT_SPIN, --Button to crouch with. If set to BT_SPIN|BT_CUSTOM1, it'd be either SPIN or CUSTOM1!
	AUTOBALANCE = false, --You auto-balance on rails, losing less speed and making it near-impossible to fall off.
	SLOPEPHYSICS = true, --If false, slope physics are ignored.
	MUSTBALANCE = true, --The character must always balance as if crouching, risking falling off at all times like in SA2!

	SLOPEMULT = 10, --Percentage modifier of slope momentum. 10 would add 10% more, while -20 would reduce the effect by 20%.
	LAUNCHPOWER = 0, --Percentage modifier of vertical rail-flings. 10 would add 10% more height, while -20 would reduce it by 20%.
	STARTMODIFIER = 0, --Speed percentage modifier when attaching to rails. 10 would increase speed by 10%, while -20 decreases it 20%
	STARTSPEEDCONDITION = 0, --Minimum Speed you must be at before your start speed modifier takes place. If 0, defaults to 30.

	HEROESTWIST = 15, --The amount of speed the Heroes-Twist gives, diminishing with gained speed. If 0, you CAN'T twist at all!
	TWISTBUTTON = 0, --What button to press to perform the Heroes Twist. If 0, it mimicks the crouch button.
	ACCELSPEED = 0, --If not 0, you can forcibly accelerate on rails by simply holding forwards.
	ACCELCAP = 48, --This is the speed cap you can manually accelerate to, if you're capable. Defaults to 48.
	AUTODASHMODE = 72, --At what grinding speed you'll automatically enter dashmode. (only if you have SF_DASHMODE!)

	MINSPEED = 0, --Minimum speed your character always has when grinding. If not 0, your character can NEVER reverse!
	MAXSPEED = 180, --Your character won't gain more slopespeed than this. If 0, it's infinite.

	FORCESPRITE = nil, --Force a sprite2 when grinding, overriding both SPR2_GRND as well as the backup pose.
	FORCEHANGSPRITE = nil, --Force a sprite2 when on hangrails, rather than SPR2_RIDE
	WALLCLINGSPRITE = nil, --Use this sprite2 when readying for a walljump? Otherwise, picks sprite automatically.
	NOWINDLINES = false, --If true, doesn't spawn windlines when moving fast on rails.
	NOSIDEHOPGFX = 0, --If 1, only spawns sidehop ghosts. If 2, only spawns sidehop speedlines. If 3, spawns neither.
	NOFUNALLOWED = false, --If true, your character cannot use dunce poses with TOSS FLAG.
	TRICKS = 4, --Our own custom variable to let us cut down on total lists
	},
	["CustomJump"] = function(p, s, GS, rail, RAMPJUMP) -- now comes the part where i have to CODE. #SIGH...
		if RAMPJUMP == true then
			p.kombirailgrindjump = true
			p.kombirgspeed = abs(GS.railspeed)
			p.kombi.tauntframes = GS_RAILS_SKINS[p.mo.skin].S_SKIN.TRICKS
			if not (GS.myrail.GSnextrail and GS.myrail.GSnextrail.valid) or GS.myrail.GSnextrail.GSinvisiblerail then
				p.kmbilastrail = true
			end
		end
	end,
	["GrindThinker"] = function(p, s, GS, rail)
		if GS.railc2 == 1 then -- do this ONLY at the start of a Custom 2 button press.
			if s.skin == "kombi" then
				p.kombirgtrick = true
				p.kombic2trickheld = true -- do this to enable bringing up our cool bonus by even a little
				p.kombirgspeed = abs(GS.railspeed)
				p.kombinextrail = GS.myrail.GSnextrail
				p.kombi.tauntframes = GS_RAILS_SKINS[p.mo.skin].S_SKIN.TRICKS
				GS_RAILS_SKINS[p.mo.skin]["S_SKIN"]["JUMPBOOST"] = false -- disable farming speed via this method
				if RAIL then
					RAIL.ExitRail(s, true, "jump")
				end
				GS_RAILS_SKINS[p.mo.skin]["S_SKIN"]["JUMPBOOST"] = true
				P_SetObjectMomZ(s, 12*FRACUNIT) -- extend window for the trick
			end
		end
	end,
	["PreAttach"] = function(p, s, GS, rail)
		p.kombicandoshit = nil
		GS.railc1 = 0
		p.punchwait = 12
		if p.kombirgtrick then
			K_GiveSA2Bonus(p,min((FixedInt((max(p.kombirgspeed-36*FRACUNIT,0))/34*10))+((p.didc2trick or 0)/3),10))
			p.kombic2trickheld = nil
			p.kombirgtrick = nil
			p.kombirgspeed = nil
			p.didc2trick = nil
		end
	end,
}

GS_RAILS_SKINS["shayde"] = {
	S_SKIN = {
	JUMP = true, --You can jump off rails with the jump button!
	JUMPBOOST = true, --Gain a minor jumpboost when jumping off a rail? (Up to a certain limit.)
	AIRDRAG = 44, --Airdrag time in tics after hopping off a rail. (35 tics = 1 second)

	SIDEHOP = 44, --Specifies the speed of your sidehop speed. If 0, you can't sidehop at all!
	SIDEHOPARC = 0, --If not 0, adds a vertical arc when sidehopping, creating an "arced" sidehop like in modern games.
	SIDEFLIP = SPR2_SPNG, --Do a Modern-style sideflip? Specify a sprite here to use for it! (I recommend SPR2_SPNG for most chars)
	SIDEHOPTIME = 9, --How many tics your sidehop is considered active. If you have a slow sidehop, you probably want more time.

	EMERGENCYDROP = true, --If true, you can press CUSTOM3 to emergency-drop through rails.
	CROUCH = true, --If true, you can "crouch" by holding SPIN, gaining more favorable slope momentum at the cost of balance.
	CROUCHBUTTON = BT_SPIN, --Button to crouch with. If set to BT_SPIN|BT_CUSTOM1, it'd be either SPIN or CUSTOM1!
	AUTOBALANCE = false, --You auto-balance on rails, losing less speed and making it near-impossible to fall off.
	SLOPEPHYSICS = true, --If false, slope physics are ignored.
	MUSTBALANCE = true, --The character must always balance as if crouching, risking falling off at all times like in SA2!

	SLOPEMULT = 0, --Percentage modifier of slope momentum. 10 would add 10% more, while -20 would reduce the effect by 20%.
	LAUNCHPOWER = 0, --Percentage modifier of vertical rail-flings. 10 would add 10% more height, while -20 would reduce it by 20%.
	STARTMODIFIER = 0, --Speed percentage modifier when attaching to rails. 10 would increase speed by 10%, while -20 decreases it 20%
	STARTSPEEDCONDITION = 0, --Minimum Speed you must be at before your start speed modifier takes place. If 0, defaults to 30.

	HEROESTWIST = 15, --The amount of speed the Heroes-Twist gives, diminishing with gained speed. If 0, you CAN'T twist at all!
	TWISTBUTTON = 0, --What button to press to perform the Heroes Twist. If 0, it mimicks the crouch button.
	ACCELSPEED = 0, --If not 0, you can forcibly accelerate on rails by simply holding forwards.
	ACCELCAP = 48, --This is the speed cap you can manually accelerate to, if you're capable. Defaults to 48.
	AUTODASHMODE = 72, --At what grinding speed you'll automatically enter dashmode. (only if you have SF_DASHMODE!)

	MINSPEED = 0, --Minimum speed your character always has when grinding. If not 0, your character can NEVER reverse!
	MAXSPEED = 180, --Your character won't gain more slopespeed than this. If 0, it's infinite.

	FORCESPRITE = nil, --Force a sprite2 when grinding, overriding both SPR2_GRND as well as the backup pose.
	FORCEHANGSPRITE = nil, --Force a sprite2 when on hangrails, rather than SPR2_RIDE
	WALLCLINGSPRITE = nil, --Use this sprite2 when readying for a walljump? Otherwise, picks sprite automatically.
	NOWINDLINES = false, --If true, doesn't spawn windlines when moving fast on rails.
	NOSIDEHOPGFX = 0, --If 1, only spawns sidehop ghosts. If 2, only spawns sidehop speedlines. If 3, spawns neither.
	NOFUNALLOWED = false, --If true, your character cannot use dunce poses with TOSS FLAG.
	TRICKS = 4, --Our own custom variable to let us cut down on total lists
	},
	["CustomJump"] = function(p, s, GS, rail, RAMPJUMP) -- now comes the part where i have to CODE. #SIGH...
		if RAMPJUMP == true then
			p.kombirailgrindjump = true
			p.kombirgspeed = abs(GS.railspeed)
			p.kombi.tauntframes = GS_RAILS_SKINS[p.mo.skin].S_SKIN.TRICKS
			if not (GS.myrail.GSnextrail and GS.myrail.GSnextrail.valid) or GS.myrail.GSnextrail.GSinvisiblerail then
				p.kmbilastrail = true
			end
		end
	end,
	["GrindThinker"] = function(p, s, GS, rail)
		p.punchwait = 12
		if GS.railc2 == 1 then -- do this ONLY at the start of a Custom 2 button press.
			p.kombiboost = $-(100*FRACUNIT/32)
			p.kombirgtrick = true
			p.kombic2trickheld = true -- do this to enable bringing up our cool bonus by even a little
			p.kombirgspeed = abs(GS.railspeed)
			p.kombinextrail = GS.myrail.GSnextrail
			p.kombi.tauntframes = GS_RAILS_SKINS[p.mo.skin].S_SKIN.TRICKS
			GS_RAILS_SKINS[p.mo.skin]["S_SKIN"]["JUMPBOOST"] = false -- disable farming speed via this method
			if RAIL then
				RAIL.ExitRail(s, true, "jump")
			end
			GS_RAILS_SKINS[p.mo.skin]["S_SKIN"]["JUMPBOOST"] = true
			P_SetObjectMomZ(s, 12*FRACUNIT) -- extend window for the trick
		end
	end,
	["PreAttach"] = function(p, s, GS, rail)
		p.kombicandoshit = nil
		GS.railc1 = 0
		p.punchwait = 12
		if p.kombirgtrick then
			K_GiveSA2Bonus(p,min((FixedInt((max(p.kombirgspeed-36*FRACUNIT,0))/34*10))+((p.didc2trick or 0)/3),10))
			p.kombic2trickheld = nil
			p.kombirgtrick = nil
			p.kombirgspeed = nil
			p.didc2trick = nil
		end
	end,
}

---@param player player_t
addHook("PlayerThink", function(player)
	if not player.mo then return end
	if player.kombirailgrindjump == true then
		player.kombirgjumpclock = ($ or 0)+1
		if (player.mo.state == S_PLAY_JUMP or player.mo.state == S_PLAY_STND) and player.kombirgjumpclock > 35 then
			if player.mo.state == S_PLAY_JUMP then
				player.mo.state = S_PLAY_KMBI_COOLPOSE
				player.mo.frame = P_RandomRange(0, player.kombi.tauntframes-1)
			end
			-- player.kmbilastrail
			local toadd = min(FixedInt((player.kombirgspeed or 0)/100*10),10)
			-- local toadd = 10
			if player.kmbilastrail then
				toadd = min($,10)
			end
			K_GiveSA2Bonus(player,toadd)
			S_StartSound(player.mo,sfx_wlcoi4)
			player.kombirailgrindjump = nil -- de-init unnecessary variables
			player.kombirgjumpclock = nil
			player.kombirgspeed = nil
			player.kmbilastrail = nil
		end
	end
	player.kombi.bonuses = $ or {}
	for k,b in ipairs(player.kombi.bonuses) do
		b['bclock'] = $+1
		if b['bclock'] > TICRATE*2 then
			table.remove(player.kombi.bonuses, k)
		end
	end
	if (player.mo.eflags & MFE_JUSTHITFLOOR) then
		player.kombicandoshit = nil
		if player.kombirgtrick then -- imagine hitting the floor while tricking offa rail lmfaoooo
			player.kombirgtrick = nil
			player.kombirgspeed = nil
		end
	end
	if not (player.cmd.buttons & BT_CUSTOM2) and player.kombic2trickheld then
		player.kombic2trickheld = false
	end
	if (player.cmd.buttons & BT_CUSTOM2) and player.kombic2trickheld == false then
		player.mo.state = S_KOMBITRICK
		player.mo.frame = (P_RandomRange(0, player.kombi.tauntframes-1))
		player.didc2trick = ($ or 0)+1
		player.kombic2trickheld = true
		S_StartSound(player.mo,sfx_wlcoi4)
	end
end)