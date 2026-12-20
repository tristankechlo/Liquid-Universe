-- Apply recipe configuration to terraforming recipes
local config_module = require("prototypes.configuration")
local config = config_module.by_tile
local terraforming_items = require("prototypes.item_recipe")

-- Iterate through each terraforming recipe and apply configuration
for _, terraforming in pairs(terraforming_items) do
  local recipe = data.raw.recipe[terraforming.name]
  -- Configure output amount and production time from settings
  recipe.results[1].amount = settings.startup["liquid-universe-items-per-craft"].value
  recipe.energy_required = settings.startup["liquid-universe-time-per-craft"].value

  -- Determine fluid amount based on tile type
  local fluid_amount = settings.startup["liquid-universe-fluid-per-terraforming"].value
  if terraforming.tile:find("deep") or terraforming.tile:find("lava-hot") then
    fluid_amount = settings.startup["liquid-universe-fluid-per-deep-terraforming"].value
  end
  recipe.ingredients[1].amount = fluid_amount

  -- Either unlock recipes through research or enable them from the start
  if settings.startup["liquid-universe-require-research"].value then
    -- Look up the technology from configuration
    local tile_config = config[terraforming.tile]
    if tile_config and tile_config.tech then
      if data.raw.technology[tile_config.tech] then
        table.insert(data.raw.technology[tile_config.tech].effects, { type = "unlock-recipe", recipe = terraforming.name })
      end
    else
      -- Fallback to base waterfill tech if not found in config
      table.insert(data.raw.technology["waterfill"].effects, { type = "unlock-recipe", recipe = terraforming.name })
    end
  else
    recipe.enabled = true
  end
end
