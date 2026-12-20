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

