local choices = require("settings_choices")
local config_module = require("configuration")
local config = config_module.by_tile
local by_planet = config_module.by_planet

-- Initialize table to store all generated recipes
local recipes = {}

-- Create icon definitions based on tile configuration
local function create_icon_definition(tile, tile_config)
    -- Determine which fluid to use (from config or fallback to water)
    local fluid_name = "water"
    if tile_config and tile_config.fluid then
        fluid_name = tile_config.fluid
    end

    local icon_defs = {}
    if tile.icons then
        for _, icon in ipairs(tile.icons) do
            icon_defs[#icon_defs + 1] = icon
        end
    else
        local tile_icon = tile.icon
        local variants = tile.variants
        if not tile_icon and variants.material_background then
            tile_icon = variants.material_background.picture
        end
        if not tile_icon and variants.main and variants.main[1] then
            tile_icon = variants.main[1].picture
        end
        if not tile_icon then
            error("Liquid Universe cannot create an icon for tile '" .. tile.name .. "'")
        end

        icon_defs[1] = {
            icon = tile_icon,
            icon_size = tile.icon_size or 64,
        }
    end

    local padded_icon_defs = {}
    for _, icon in ipairs(icon_defs) do
        local scaled_icon = {}
        for key, value in pairs(icon) do
            scaled_icon[key] = value
        end
        scaled_icon.scale = (icon.scale or (32 / (icon.icon_size or 64))) * 0.9
        padded_icon_defs[#padded_icon_defs + 1] = scaled_icon
    end

    for _, icon in ipairs(icon_defs) do
        local bounds_icon = {}
        for key, value in pairs(icon) do
            bounds_icon[key] = value
        end
        bounds_icon.icon = "__core__/graphics/empty.png"
        bounds_icon.icon_size = 1
        bounds_icon.scale = (icon.scale or (32 / (icon.icon_size or 64))) * (icon.icon_size or 64)
        padded_icon_defs[#padded_icon_defs + 1] = bounds_icon
    end

    return padded_icon_defs, fluid_name
end

-- Iterate through all tiles in the game
for tile_name, tile in pairs(data.raw.tile) do
    -- Warn if tile has a fluid but is not configured
    if tile.fluid and not config[tile_name] then
        log("WARNING: Tile '" .. tile_name .. "' has fluid '" .. tile.fluid .. "' but is NOT configured in configuration.lua")
    end

    -- Process only tiles defined in configuration
    if config[tile_name] then
        local name = "liquid-universe-" .. tile_name

        -- Prevent conflicts with existing items or recipes
        if data.raw.item[name] or data.raw.recipe[name] then
            error("Liquid Universe cannot register " .. name .. ": an item or recipe with that name already exists")
        end

        -- Create icon definitions (base and border) and get fluid name
        local tile_config = config[tile_name]
        local icons, fluid_name = create_icon_definition(tile, tile_config)
        local order = table.concat({ tile_config.order, fluid_name, tile_name }, "-")

        -- Create terraforming item with fluid icon and border overlay
        local item = {
            type = "item",
            name = name,
            icons = icons,
            subgroup = "waterfill",
            order = order,
            stack_size = 100,
            place_as_tile = {
                result = tile_name,
                condition_size = 1,
                condition = { layers = {} },
            },
            send_to_orbit_mode = "not-sendable",
            weight = 1.5 * tons,
        }

        -- Set localized name using translation key and tile name
        item.localised_name = {
            "liquid-universe.waterfill-name",
            tile.localised_name or { "tile-name." .. tile_name }
        }

        -- Configure collision detection based on waterfillable setting
        tile.check_collision_with_entities = settings.startup["liquid-universe-waterfillable"].value ~= choices.waterfillable.all

        -- Track recipe for this tile
        recipes[#recipes + 1] = { name = name, tile = tile_name }

        -- Create recipe using the same fluid
        local recipe = {
            type = "recipe",
            name = name,
            energy_required = 1,
            enabled = false,
            order = order,
            categories = { "crafting-with-fluid" },
            ingredients = {
                { type = "fluid", name = fluid_name, amount = 1000 },
            },
            results = {
                { type = "item", name = name, amount = 1 },
            },
        }

        -- Add surface conditions for Space Age planets (only if surface condition exists)
        if tile_config and tile_config.surface_condition and #tile_config.surface_condition > 0 then
            recipe.surface_conditions = tile_config.surface_condition
        end

        data:extend({
            item,
            recipe,
        })
    end
end

-- Return the list of generated recipes
-- Used by data-final-fixes.lua to apply difficulty-based modifications and recipe configurations
return recipes
