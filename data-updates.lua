local choices = require("prototypes.settings_choices")

-- Entity types that are affected by the terraforming settings
local generated_entities = { "resource", "tree", "simple-entity" }

-- If waterfillable setting is "generated" or "generated_and_biters", allow terraforming on generated entities
if
    settings.startup["liquid-universe-waterfillable"].value == choices.waterfillable.generated or
    settings.startup["liquid-universe-waterfillable"].value == choices.waterfillable.generated_and_biters
then
  -- Allow terraforming on resources, trees, and simple entities with autoplace enabled
  for _, e in pairs(generated_entities) do
    for k, _ in pairs(data.raw[e]) do
      if (data.raw[e][k].autoplace ~= nil) then
        data.raw[e][k].protected_from_tile_building = false
      end
    end
  end
  -- Allow terraforming on cliff entities
  for k, _ in pairs(data.raw.cliff) do
    data.raw.cliff[k].protected_from_tile_building = false
  end
end

-- If waterfillable setting is "generated_and_biters", also allow terraforming on enemy units/structures
if settings.startup["liquid-universe-waterfillable"].value == choices.waterfillable.generated_and_biters then
  -- Allow terraforming on spawners and units
  for _, e in pairs { "unit-spawner", "unit" } do
    for k, _ in pairs(data.raw[e]) do
      data.raw[e][k].protected_from_tile_building = false
    end
  end
  -- Allow terraforming on defensive turrets with autoplace enabled
  for k, _ in pairs(data.raw.turret) do
    if (data.raw.turret[k].autoplace ~= nil) then
      data.raw.turret[k].protected_from_tile_building = false
    end
  end
end

-- If research is required for terraforming, modify the terraforming technology prerequisites and costs
if settings.startup["liquid-universe-require-research"].value then
  -- Collect all terraforming technologies (waterfill and <planet>-waterfill variants)
  local terraforming_techs = { "waterfill" }
  for tech_name, tech in pairs(data.raw.technology) do
    if tech_name:match("%-waterfill$") and tech_name ~= "waterfill" then
      table.insert(terraforming_techs, tech_name)
    end
  end

  -- Apply modifications to all terraforming technologies
  for _, tech_name in ipairs(terraforming_techs) do
    if data.raw.technology[tech_name] then
      -- Normal difficulty: requires explosives, 1 military science pack, 200 research points at 60 seconds/point
      if       settings.startup["liquid-universe-recipe-difficulty"].value == choices.recipe_difficulty.normal then
        if (data.raw.technology[tech_name].prerequisites) then
          table.insert(data.raw.technology[tech_name].prerequisites, "explosives")
        else
          data.raw.technology[tech_name].prerequisites = { "landfill", "explosives" }
        end
        table.insert(data.raw.technology[tech_name].unit.ingredients, { "military-science-pack", 1 })
        data.raw.technology[tech_name].unit.count = 200
        data.raw.technology[tech_name].unit.time = 60
      -- Hard difficulty: requires explosives + advanced-electronics-2, 1 chemical + 1 military science pack, 400 research points at 120 seconds/point
      elseif settings.startup["liquid-universe-recipe-difficulty"].value == choices.recipe_difficulty.hard then
        if (data.raw.technology[tech_name].prerequisites) then
          table.insert(data.raw.technology[tech_name].prerequisites, "explosives")
        else
          data.raw.technology[tech_name].prerequisites = { "landfill", "explosives" }
        end
        table.insert(data.raw.technology[tech_name].prerequisites, "advanced-electronics-2")
        table.insert(data.raw.technology[tech_name].unit.ingredients, { "chemical-science-pack", 1 })
        table.insert(data.raw.technology[tech_name].unit.ingredients, { "military-science-pack", 1 })
        data.raw.technology[tech_name].unit.count = 400
        data.raw.technology[tech_name].unit.time = 120
      end
    end
  end
end
