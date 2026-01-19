sfxinfo[sfx_saspls].flags = SF_X2AWAYSOUND|SF_X4AWAYSOUND

addHook("MobjThinker", function(mobj)
	if S_SoundPlaying(mobj, sfx_splish) then
		S_StopSoundByID(mobj, sfx_splish)
		S_StartSound(mobj, sfx_saspls)
	end
end, MT_PLAYER)