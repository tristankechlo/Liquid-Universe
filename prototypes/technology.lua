-- Register all waterfill technologies
-- Base waterfill for vanilla Nauvis, and planet-specific techs for Space Age

local config_module = require("configuration")
local config_by_planet = config_module.by_planet

local function create_research_icons(planet_name)
	local shovel_icon = {
		icon = "__liquid-universe__/graphics/research-shovel.png",
		icon_size = 256,
	}
	local icons = { shovel_icon }

	if planet_name == "nauvis" then
		return icons
	end

	local planet = data.raw.planet[planet_name]
	local planet_icons = planet and planet.icons
	if not planet_icons and planet and planet.icon then
		planet_icons = {
			{ icon = planet.icon, icon_size = planet.icon_size or 64 },
		}
	end

	if planet_icons then
		for _, planet_icon in ipairs(planet_icons) do
			local badge = {}
			for key, value in pairs(planet_icon) do
				badge[key] = value
			end
			badge.scale = (planet_icon.scale or 1) * 0.5
			badge.shift = { 32, 32 }
			badge.floating = true
			icons[#icons + 1] = badge
		end
	end

	return icons
end

if settings.startup["liquid-universe-require-research"].value then
	local techs_to_add = {}

	-- Base waterfill technology for vanilla Nauvis
	local nauvis_data = config_by_planet.nauvis
	table.insert(techs_to_add, {
		type = "technology",
		name = nauvis_data.tech,
		icons = create_research_icons("nauvis"),
		effects = {},
		prerequisites = {"landfill"},
		unit = {
			count = 100,
			ingredients = {
				{"automation-science-pack", 1},
				{"logistic-science-pack", 1},
			},
			time = 30
		},
		order = "a"
	})

	-- Create planet-specific waterfill technologies
	-- Iterate through planets in configuration, skipping nauvis (which uses base waterfill)
	-- and those that don't exist in the game (mod disabled or not installed)
	for planet_name, planet_data in pairs(config_by_planet) do
		if planet_name == "nauvis" then goto skip_planet end
		if not config_module.is_planet_enabled(planet_data) then goto skip_planet end
		if not data.raw.planet[planet_name] then goto skip_planet end

		-- Only create a planet-specific technology if at least one of its configured tiles is actually present in the game.
                -- This prevents empty technologies when mods disable tiles or when alternative mods provide the same planet with different biomes.
		local has_available_tiles = false
		for _, tile_name in ipairs(planet_data.tiles) do
			if data.raw.tile[tile_name] then
				has_available_tiles = true
				break
			end
		end

		if not has_available_tiles then goto skip_planet end

		local planet_tech_name = planet_data.tech
		local planet_ingredients = {
            {"automation-science-pack", 1},
            {"logistic-science-pack", 1},
            {"space-science-pack", 1},
		}
		if planet_data.science_pack then
			table.insert(planet_ingredients, {planet_data.science_pack, 1})
		end
		table.insert(techs_to_add, {
			type = "technology",
			name = planet_tech_name,
			icons = create_research_icons(planet_name),
			prerequisites = { "waterfill", "planet-discovery-" .. planet_name },
			unit = {
				count = 100,
				ingredients = planet_ingredients,
				time = 30
			},
			effects = {}
		})

		::skip_planet::
	end

	data:extend(techs_to_add)
end
