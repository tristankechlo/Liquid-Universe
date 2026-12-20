# Liquid Universe

A Factorio mod that adds placeable fluid tiles for all planets, including Space Age content.

## Features

- **Multi-planet support**: Support for Nauvis, Gleba, Fulgora, Aquilo, and Vulcanus fluid tiles
- **Multi-fluid support**: Creates terraforming items for water, oil, lava, and ammonia tiles
- **Deep tile cost**: Deep water, deep oil, and hot lava require different amounts of fluid (configurable)
- **Research-based**: All recipes are locked behind research per planet, or immediately available if research is disabled
- **Highly configurable**: Adjust recipe difficulty, crafting time, item yields, and more via startup settings

## Runtime Settings

- **Reach increase while holding waterfill**: Enable/disable increased build range when holding waterfill items
- **Reach distance bonus**: Adjust the build distance bonus value (1-10000 tiles)

## Configuration

The mod provides several startup settings to customize gameplay:

- **Require research**: Whether terraforming recipes must be researched before use
- **Recipe difficulty**: Choose between peaceful, normal, and hard recipe variants
- **Items per craft**: Number of terraforming items produced per craft (1-1000)
- **Time per craft**: Crafting time in ticks (1-3600 ticks)
- **Fluid per terraforming item**: Amount of fluid required to craft one terraforming item for normal tiles (default: 1000)
- **Fluid per deep terraforming item**: Amount of fluid required to craft one terraforming item for deep tiles like deepwater and lava-hot (default: 2000)
- **Waterfillable tiles**: Allow players to convert fluid tiles back to land tiles

## Supported Fluid Tiles

**Total: 25 fluid tiles**

The mod supports all default fluid tiles across all planets:

### Nauvis (Water)
- water, deepwater
- water-green, deepwater-green
- water-shallow, water-mud

### Gleba (Water)
- wetland-yumako, wetland-jellynut
- wetland-light-green-slime, wetland-green-slime
- wetland-light-dead-skin, wetland-dead-skin
- wetland-pink-tentacle, wetland-red-tentacle

### Fulgora (Heavy Oil)
- oil-ocean-shallow, oil-ocean-deep

### Aquilo (Ammonia)
- ammoniacal-ocean, ammoniacal-ocean-2
- brash-ice

### Vulcanus (Lava)
- lava-hot, lava

## Compatibility

- Requires Factorio 2.1 or later
- Space Age is optional; planet-specific fluids and technologies are only registered when their configured mod is enabled
- Supports all water tiles defined in `configuration.lua` for specific planets
