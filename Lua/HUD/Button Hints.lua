local function KombiButtonHints(v, player)
	if PSO then return end
	if player.realmo.skin != "kombi" then return end -- you're breaking reality. stop it.

	local option = K_GetSetting(player, "buttonPromptToggles")
	if option and option ~= 0 then
		local hints = player.kombi.buttonHints or {}
		local prompts = {}

		local FLAG_JUMP    = 1
		local FLAG_SPIN    = 2
		local FLAG_CUSTOM1 = 4
		local FLAG_CUSTOM2 = 8

		-- Define button name to input flag
		local BUTTON_FLAGS = {
			jump    = BT_JUMP,
			spin    = BT_SPIN,
			custom1 = BT_CUSTOM1,
			custom2 = BT_CUSTOM2,
		}

		-- Define button letter prefixes
		local BUTTON_PREFIXES = {
			jump    = "JUMP",
			spin    = "SPIN",
			custom1 = "C1",
			custom2 = "C2",
		}

		local button_x, button_y = 10, 142
		local button_w, button_h = 25, 9
		local text_x = button_x + button_w + 4
		local text_line_height = max(button_h + 1, 8)

		-- Build the prompt list
		if (option & FLAG_JUMP) ~= 0 then
			table.insert(prompts, {
				text = hints.jump,
				prefix = BUTTON_PREFIXES.jump,
				flag = BUTTON_FLAGS.jump
			})
		end
		if (option & FLAG_SPIN) ~= 0 then
			table.insert(prompts, {
				text = hints.spin,
				prefix = BUTTON_PREFIXES.spin,
				flag = BUTTON_FLAGS.spin
			})
		end
		if (option & FLAG_CUSTOM1) ~= 0 then
			table.insert(prompts, {
				text = hints.custom1,
				prefix = BUTTON_PREFIXES.custom1,
				flag = BUTTON_FLAGS.custom1
			})
		end
		if (option & FLAG_CUSTOM2) ~= 0 then
			table.insert(prompts, {
				text = hints.custom2 or ((not player.kombi.usedShield and not P_IsObjectOnGround(player.mo)) and "Shield Ability" or "---"),
				prefix = BUTTON_PREFIXES.custom2,
				flag = BUTTON_FLAGS.custom2
			})
		end

		-- Draw the prompts
		for i, prompt in ipairs(prompts) do
			local y_offset = button_y + (i - 1) * text_line_height

			-- Draw base button color
			v.drawFill(button_x, y_offset, button_w, button_h, skincolors[player.realmo.color or SKINCOLOR_GREEN].ramp[5])

			-- Check if the button is pressed or the prompt is "---"
			local pressed = (player.cmd.buttons & prompt.flag) ~= 0
			local disabled = (prompt.text == "---")
			if pressed or disabled then
				v.drawFill(button_x, y_offset, button_w, button_h, skincolors[player.realmo.color or SKINCOLOR_GREEN].ramp[11]|V_50TRANS) -- Dark overlay
			end

			-- Centered drawing of button prefix
			local prefix = prompt.prefix or "?"
			local text_width = v.stringWidth(prefix, nil, "thin")
			local text_x_centered = button_x + (button_w / 2) - (text_width / 2)
			local text_y_centered = y_offset + (button_h / 2) - 3 -- approximate vertical center for 6px font

			v.drawString(text_x_centered, text_y_centered, prefix, 0, "thin")

			-- Draw the actual hint text
			v.drawString(text_x, y_offset, prompt.text or "", 0, "thin")
		end
	end
end

customhud.AddItem("kombibuttonhints", "KombiWL4", KombiButtonHints, "game", 2)