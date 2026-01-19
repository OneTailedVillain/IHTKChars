local function FreeSlotAndCaption(...)
	local args = {...}
	for i = 1, #args, 2 do
		local slotName = args[i]
		local caption = args[i + 1]
		if not _G[slotName] then
			local slotID = freeslot(slotName)
			if caption then
				sfxinfo[slotID].caption = caption
				sfxinfo[slotID].flags = SF_X2AWAYSOUND|SF_X4AWAYSOUND--|SF_X8AWAYSOUND
			end
		end
	end
end

FreeSlotAndCaption(
"sfx_saegg0", "Ho ho! It's no use! Give up!",
"sfx_saegg1", "Hoo-haha! See if you can make it through here, Sonic!",
"sfx_saegg2", "Take this!",
"sfx_saegg3", "All systems, full power!",
"sfx_saegg4", "Aah!",
"sfx_saegg5", "Aha!",
"sfx_saegg6", "Get a load of THIS!",
"sfx_saegg7", "No way! I can't believe this!",
"sfx_saegg8", "Aah! He's not gonna get away with this!"
)

addHook("MobjThinker", function(mobj)
	if mobj.state == S_EGGMOBILE_LATK1 or mobj.state == S_EGGMOBILE_RATK2 then
		if not mobj.gotaloadofthis then
			S_StartSound(mobj, sfx_saegg6)
			mobj.gotaloadofthis = true
		end
	else
		mobj.gotaloadofthis = false
	end
	if mobj.state >= S_EGGMOBILE_PANIC1 and mobj.state <= S_EGGMOBILE_PANIC15 then
		if not mobj.gotanotherloadofthis then
			S_StartSound(mobj, sfx_saegg3)
			mobj.gotanotherloadofthis = true
		end
	else
		mobj.gotanotherloadofthis = false
	end
end, MT_EGGMOBILE)

addHook("MobjDamage", function(target)
	if target.health == 1 then return end
	S_StartSound(target, sfx_saegg4)
end, MT_EGGMOBILE)

addHook("BossDeath", function(mobj)
	S_StartSound(mobj,   sfx_saegg8)
end, MT_EGGMOBILE)

addHook("MobjDamage", function(target)
	if target.health == 1 then return end
	S_StartSound(target, sfx_saegg4)
end, MT_EGGMOBILE2)

addHook("MobjDamage", function(target)
	if target.health == 1 then return end
	S_StartSound(target, sfx_saegg4)
end, MT_EGGMOBILE3)

addHook("MobjThinker", function(mobj)
	if leveltime == 4 then
		S_StartSound(mobj, sfx_saegg1)
	end
	mobj.pinch = $ or 0
	if mobj.movedir == 4 then
		if not mobj.wasnouse then
			S_StartSound(mobj, sfx_saegg0)
			mobj.wasnouse = true
		end
	end
	if mobj.state == S_EGGMOBILE4_RAISE1 
		and not mobj.couldntbelievethis then
		S_StartSound(mobj, sfx_saegg7)
		mobj.couldntbelievethis = true
	elseif mobj.state != S_EGGMOBILE4_RAISE1 then
		mobj.couldntbelievethis = false
	end
end, MT_EGGMOBILE4)

addHook("MobjDamage", function(target)
	if target.health == 1 then return end
	S_StartSound(target, sfx_saegg4)
end, MT_EGGMOBILE4)

addHook("BossDeath", function(mobj)
	S_StartSound(mobj,   sfx_saegg7)
end, MT_EGGMOBILE4)