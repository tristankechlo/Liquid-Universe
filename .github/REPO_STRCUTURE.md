# Lua Files Documentation

## Core Files

| File | Purpose |
|------|---------|
| `settings.lua` | Mod configuration options (startup & runtime settings) |
| `control.lua` | Runtime event handling (player interactions, reach bonuses) |

## Data Processing Files

| File | Purpose |
|------|---------|
| `data.lua` | Entry point; registers recipe category and item subgroup |
| `data-updates.lua` | Modifies entity collision based on waterfillable setting |
| `data-final-fixes.lua` | Applies difficulty settings and unlocks recipes via tech |

## Prototype Files

| File | Purpose |
|------|---------|
| `prototypes/configuration.lua` | Planet/tile mappings and water tile configuration |
| `prototypes/settings_choices.lua` | Valid option values for settings |
| `prototypes/item_recipe.lua` | Generates terraforming items and recipes for all water tiles |
| `prototypes/technology.lua` | Registers waterfill technologies (base + planet-specific) |

## Load Order
1. `settings.lua` → Define configuration
2. `data.lua` → `data-updates.lua` → `data-final-fixes.lua` → Generate & configure prototypes
3. `control.lua` → Runtime event handlers
