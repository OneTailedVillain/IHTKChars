local lineheight = 11
local KOMBI_CREDIT_CAMY = -188 * FRACUNIT
local fadedivisor = 6
local fade = -40
local credtime = 0
local creditSlideshowFadeTime = TICRATE
local creditSlideshowShowTime = TICRATE*127/3
local CREDITS_SPEED = FRACUNIT * 4 / 5

addHook("ThinkFrame", function(player)
	for player in players.iterate do
		if kombi.candosa1credits and not player.realmo.state == S_PLAY_STND
			player.realmo.state = S_PLAY_STND
		end
		--print(mapheaderinfo[gamemap].nextlevel)
		if mapheaderinfo[gamemap].nextlevel > 1100 and player.exiting and player.exiting < 2
			print("About to do credits!")
			G_SetCustomExitVars(743, 1)
			G_ExitLevel()
			player.exiting = 0
		end

		-- hook into here because contrary to popular belief i DON'T want to pollute the BLUA handler with more ThinkFrames than there should be
		if player.wldestlevel and player.exiting and player.exiting < 2
			G_SetCustomExitVars(player.wldestlevel, 1)
			G_ExitLevel()
			player.exiting = 0
		end
		if fade-(fadedivisor*10) >= 196
			fade = -40
			KOMBI_CREDIT_CAMY = -188 * FRACUNIT
			G_SetCustomExitVars(1101, 2)
			G_ExitLevel()
			player.exiting = 0
		end
	end
end)

addHook("MapChange", function(mapnum)
	if mapnum > 1100
		G_SetCustomExitVars(743, 1)
	end
	if OLDC
	and OLDC.SetSkinFullName
	and not OLDC.SkinFullNames["kombi"] -- hook into our mapchange so we both ensure our OLDC names get set and we don't run this every tic
		OLDC.SetSkinFullName("kombi", "KOMBI THE RABBIT")
		OLDC.SetSkinFullName("avaryce", "AVARYCE THE HEDGEHOG")
		OLDC.SetSkinFullName("shayde", "SHAYDE THE RABBIT")
		OLDC.SetSkinFullName("stryke", "STRYKE THE BEAR")
	end
	KOMBI_CREDIT_CAMY = -188 * FRACUNIT
	credtime = 0
end)

local CREDIT_HEADER = 8
local CREDIT_NORMAL = 20
local CREDIT_CENTER = INT16_MAX

hud.add(function(v, player)
    if gamemap == 743 then
        -- full‐screen blackout behind the credits
        v.drawFill(INT16_MIN, INT16_MIN, UINT16_MAX, UINT16_MAX, 31)

        -- figure out which credit line to start on
        local startIndex = max(
            FixedCeil( ((KOMBI_CREDIT_CAMY / FRACUNIT) / lineheight) * FRACUNIT ) / FRACUNIT ,
            1
        )

        if startIndex > #kombi.credits then
            -- once we've scrolled past the end, fade out and stop
            fade = fade + 1
            local fadeflags
            if fade < 0 or fade >= 196 then
                fadeflags = abs(fade < 0 and fade or fade - 196) / 4
            else
                fadeflags = 0
            end

            if fadeflags < 10 then
                v.draw(
                    0, 0,
                    v.cachePatch("SA1SONICENDSCREEN"),
                    min(589824, max(0, fadeflags << V_ALPHASHIFT))
                )
            end

        else
            -- advance the scroll every tic by 3/5 of a FRACUNIT
            KOMBI_CREDIT_CAMY = $ + CREDITS_SPEED
            credtime = credtime + 1

            for i = startIndex, #kombi.credits do
                local ypos = (i * lineheight) * FRACUNIT - KOMBI_CREDIT_CAMY
                if ypos > 320 * FRACUNIT then
                    break
                end

                local credstring = kombi.credits[i][1]
                if not credstring then
                    continue
                end

                local align = kombi.credits[i][2]
                if align ~= CREDIT_NORMAL then
                    -- draw a red underline via stretched patch
                    local pixelWidth = v.stringWidth(credstring, V_ALLOWLOWERCASE, "thin")
                    local widthFixed = pixelWidth * FRACUNIT
                    local xFixed, yFixed = 0, ypos + 7 * FRACUNIT

                    if align == CREDIT_CENTER then
                        xFixed = 160 * FRACUNIT - widthFixed / 2
                    else
                        xFixed = align * FRACUNIT
                    end

                    v.drawStretched(
                        xFixed,           -- x
                        yFixed,           -- y
                        widthFixed,       -- horizontal scale
                        FRACUNIT,         -- vertical scale = 1.0
                        v.cachePatch("KMBICREDRED")
                    )
                end

                -- draw the credit text itself
                if align == CREDIT_CENTER then
                    v.drawString(
                        160 * FRACUNIT, ypos,
                        credstring,
                        (align == CREDIT_NORMAL and V_ALLOWLOWERCASE or 0),
                        "thin-fixed-center"
                    )
                else
                    v.drawString(
                        align * FRACUNIT, ypos,
                        credstring,
                        (align == CREDIT_NORMAL and V_ALLOWLOWERCASE or 0),
                        "thin-fixed"
                    )
                end
            end
        end
    end
end, "game")