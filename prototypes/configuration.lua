-- Static configuration mapping water tiles to their planet waterfill technologies
-- Organized per planet for easier maintenance and lookup

local water_tile_config = {
	-- Nauvis (vanilla) water tiles
	nauvis = {
		order = "a",
		tech = "waterfill",
		fluid = "water",
		science_pack = nil,
		tiles = {
			"water",
			"deepwater",
			"water-green",
			"deepwater-green",
			"water-shallow",
			"water-mud",
		},
		surface_condition = {
			{
				property = "pressure",
				min = 1000,
				max = 1000
			}
		},
	},

	-- Vulcanus lava tiles
	vulcanus = {
		order = "b",
		required_mod = "space-age",
		tech = "vulcanus-waterfill",
		fluid = "lava",
		science_pack = "metallurgic-science-pack",
		tiles = {
			"lava-hot",
			"lava",
		},
		surface_condition = {
			{
				property = "pressure",
				min = 4000,
				max = 4000
			}
		},
	},

	-- Fulgora oil tiles
	fulgora = {
		order = "c",
		required_mod = "space-age",
		tech = "fulgora-waterfill",
		fluid = "heavy-oil",
		science_pack = "electromagnetic-science-pack",
		tiles = {
			"oil-ocean-shallow",
			"oil-ocean-shallow-2",
			"oil-ocean-deep",
			"oil-ocean-deep-2",
		},
		surface_condition = {
			{
				property = "magnetic-field",
				min = 99,
				max = 99
			}
		},
	},

	-- Gleba water tiles
	gleba = {
		order = "d",
		required_mod = "space-age",
		tech = "gleba-waterfill",
		fluid = "water",
		science_pack = "agricultural-science-pack",
		tiles = {
			"wetland-yumako",
			"wetland-jellynut",
			"wetland-light-green-slime",
			"wetland-green-slime",
			"wetland-blue-slime",
			"wetland-light-dead-skin",
			"wetland-dead-skin",
			"gleba-deep-lake",
			"wetland-pink-tentacle",
			"wetland-red-tentacle",
		},
		surface_condition = {
			{
				property = "pressure",
				min = 2000,
				max = 2000
			}
		},
	},

	-- Aquilo water tiles
	aquilo = {
		order = "e",
		required_mod = "space-age",
		tech = "aquilo-waterfill",
		fluid = "ammonia",
		science_pack = "cryogenic-science-pack",
		tiles = {
			"ammoniacal-ocean",
			"ammoniacal-ocean-2",
			"brash-ice",
		},
		surface_condition = {
			{
				property = "pressure",
				min = 300,
				max = 300
			}
		},
	},
}

local function is_planet_enabled(planet_data)
	return not planet_data.required_mod or mods[planet_data.required_mod] ~= nil
end

-- Flatten configuration to allow tile -> tech lookup
-- Returns: { [tile_name] = { tech = "...", fluid = "...", ... }
-- Only includes tiles whose planet and tile actually exist in the game
local function flatten_config(config)
	local flat = {}
	for planet_name, planet_data in pairs(config) do
		if not is_planet_enabled(planet_data) then goto skip_planet end
		if not data.raw.planet[planet_name] then goto skip_planet end

		for _, tile_name in ipairs(planet_data.tiles) do
			if not data.raw.tile[tile_name] then goto skip_tile end

			flat[tile_name] = {
				order = planet_data.order,
				tech = planet_data.tech,
				fluid = planet_data.fluid,
				planet = planet_name,
				surface_condition = planet_data.surface_condition,
			}

			::skip_tile::
		end

		::skip_planet::
	end
	return flat
end

-- Export both formats: hierarchical (by planet) and flat (by tile)
return {
	by_planet = water_tile_config,
	by_tile = flatten_config(water_tile_config),
	is_planet_enabled = is_planet_enabled
}
