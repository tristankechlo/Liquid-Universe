local choices = require("prototypes.settings_choices")

data:extend({
    -- Startup
	{
		type = "bool-setting",
		name = "liquid-universe-require-research",
		setting_type = "startup",
		default_value = true,
		order = "b-b"
	},
	{
		type = "string-setting",
		name = "liquid-universe-recipe-difficulty",
		setting_type = "startup",
		default_value = choices.recipe_difficulty.normal,
		allowed_values = choices.recipe_difficulty,
		order = "c-a",
	},
	{
		type = "string-setting",
		name = "liquid-universe-waterfillable",
		setting_type = "startup",
		default_value = choices.waterfillable.none,
		allowed_values = choices.waterfillable,
		order = "c-b",
	},
	{
		type = "int-setting",
		name = "liquid-universe-items-per-craft",
		setting_type = "startup",
		minimum_value = 1,
		default_value = 1,
		maximum_value = 1000,
		order = "d"
	},
	{
		type = "int-setting",
		name = "liquid-universe-time-per-craft",
		setting_type = "startup",
		minimum_value = 1,
		default_value = 1,
		maximum_value = 3600,
		order = "e"
	},
	{
		type = "int-setting",
		name = "liquid-universe-fluid-per-terraforming",
		setting_type = "startup",
		minimum_value = 1,
		default_value = 1000,
		maximum_value = 100000,
		order = "f"
	},
	{
		type = "int-setting",
		name = "liquid-universe-fluid-per-deep-terraforming",
		setting_type = "startup",
		minimum_value = 1,
		default_value = 5000,
		maximum_value = 100000,
		order = "g"
	},
	-- Global
	{
		type = "bool-setting",
		name = "liquid-universe-reach-increase-while-holding",
		setting_type = "runtime-global",
		default_value = true,
		order = "a"
	},
	{
		type = "int-setting",
		name = "liquid-universe-reach-distance",
		setting_type = "runtime-global",
		minimum_value = 1,
		default_value = 100,
		maximum_value = 10000,
		order = "b"
	},
	-- Per user
    -- None at the moment
})

