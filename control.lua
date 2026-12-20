-- Configuration table to store mod settings
local config = {}

-- Caches the mod settings into local variables for faster access
local function cache_settings()
	config.reach = settings.global["liquid-universe-reach-distance"].value
	config.reach_enabled = settings.global["liquid-universe-reach-increase-while-holding"].value
end

cache_settings()

-- Register command to list all tiles with fluids
commands.add_command("list_fluid_tiles", "Lists all tiles containing fluids", function(event)
	local player = game.get_player(event.player_index)
	if not player then return end

	local config = require("prototypes.configuration").by_tile
	local fluid_tiles = {}

	for tile_name, tile_data in pairs(game.tile_prototypes) do
		if tile_data.fluid then
			local is_configured = config[tile_name] ~= nil
			fluid_tiles[tile_name] = { fluid = tile_data.fluid, configured = is_configured }
		end
	end

	if next(fluid_tiles) == nil then
		player.print("No tiles with fluids found.")
		return
	end

	player.print("Tiles with fluids:")
	for tile_name, data in pairs(fluid_tiles) do
		local configured_str = data.configured and "[CONFIGURED]" or "[NOT CONFIGURED]"
		player.print(string.format("  %s (fluid: %s) %s", tile_name, data.fluid, configured_str))
	end
end)

-- Checks if a string matches the terraforming item naming pattern
-- Returns true if it's a valid terraforming item that places a tile
local function is_terraforming_str(str)
	if str and string.sub(str, 1, #"terraforming-") == "terraforming-" then
		local item = prototypes.item[str]
		local tile = item and item.place_as_tile_result
		return tile ~= nil and str == "terraforming-" .. tile.result.name
	end
	return false
end

-- Checks if an item stack contains a valid terraforming item
local function is_terraforming(item)
	if item and item.valid_for_read then
		return is_terraforming_str(item.name)
	end
	return false
end

-- Initializes or validates the global storage table for tracking player cursor state
local function validate_global()
	if not storage.last_cursor_stack_name or type(storage.last_cursor_stack_name) ~= "table" then
		storage.last_cursor_stack_name = {}
	end
	if not storage.last_distance_bonus or type(storage.last_distance_bonus) ~= "number" then
		storage.last_distance_bonus = config.reach
	end
end

-- Event handler for when mod settings change
-- Updates player build distance when terraforming reach setting is modified
script.on_event({defines.events.on_runtime_mod_setting_changed}, function(event)
	if event.setting == "liquid-universe-reach-distance" then
		validate_global()
		for _,player in pairs(game.players) do
			if is_terraforming(player.cursor_stack) then
				if player.character.character_build_distance_bonus + (config.reach - storage.last_distance_bonus) >= 0 then
					player.character.character_build_distance_bonus = player.character.character_build_distance_bonus + (config.reach - storage.last_distance_bonus)
				else
					player.character.character_build_distance_bonus = player.character.character_build_distance_bonus + config.reach
				end
			end
		end
		storage.last_distance_bonus = config.reach
	end
end)

-- Event handler for when a player dies
-- Removes the build distance bonus if the player was holding terraforming item when they died
script.on_event({defines.events.on_player_died}, function(event)
	if config.reach_enabled then
		validate_global()
		local player = game.players[event.player_index]
		if is_terraforming_str(storage.last_cursor_stack_name[event.player_index]) then
			local newreach = player.character.character_build_distance_bonus - config.reach
			player.character.character_build_distance_bonus = newreach > 0 and newreach or 0
		end
		storage.last_cursor_stack_name[event.player_index] = nil
	end
end)

-- Event handler for when a player's cursor stack (held item) changes
-- Applies or removes build distance bonus when switching to/from terraforming items
script.on_event({defines.events.on_player_cursor_stack_changed}, function(event)
	if config.reach_enabled then
		validate_global()
		local player = game.players[event.player_index]
		if not player.character then return end
		local cursor_stack = player.cursor_stack
		-- Early exit if the item hasn't actually changed
		if storage.last_cursor_stack_name[event.player_index] and cursor_stack and cursor_stack.valid_for_read and storage.last_cursor_stack_name[event.player_index] == cursor_stack.name then return end
		if is_terraforming(cursor_stack) then
			-- Player picked up terraforming item; add reach bonus if not already applied
			if not is_terraforming_str(storage.last_cursor_stack_name[event.player_index]) then
				player.character.character_build_distance_bonus = player.character.character_build_distance_bonus + config.reach
			end
		elseif is_terraforming_str(storage.last_cursor_stack_name[event.player_index]) then
			-- Player put down terraforming item; remove reach bonus
			local newreach = player.character.character_build_distance_bonus - config.reach
			player.character.character_build_distance_bonus = newreach > 0 and newreach or 0
		end
		-- Update storage with the current cursor stack name
		if cursor_stack and cursor_stack.valid_for_read then
			storage.last_cursor_stack_name[event.player_index] = cursor_stack.name
		else
			storage.last_cursor_stack_name[event.player_index] = nil
		end
	end
end)
