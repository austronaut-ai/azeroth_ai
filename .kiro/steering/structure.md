# Project Structure & Conventions

## Directory Organization

```
WoWAIAssistant/
├── Core/               # Addon namespace and shared utilities
├── Models/             # Data models (PlayerData, ChatMessage, APIRequest, AddonSettings)
├── Data/               # Data collectors (achievements, collections)
├── Communication/      # API client and request queue
├── UI/                 # User interface (ChatFrame, SettingsPanel)
├── Controller/         # Main controller coordinating all layers
├── tests/              # Test suite (unit and property tests)
├── WoWAIAssistant.lua  # Main entry point with event handlers
└── WoWAIAssistant.toc  # Addon metadata and file load order
```

## File Loading Order

The `.toc` file defines strict load order (dependencies loaded first):
1. Core/Init.lua - Namespace setup
2. Models/ - Data structures
3. Data/ - Data collection
4. Communication/ - API layer
5. UI/ - Interface components
6. Controller/ - Main controller
7. WoWAIAssistant.lua - Event handlers

**Important**: Always maintain this order when adding new files to the `.toc`.

## Coding Conventions

### Naming

- **Modules**: PascalCase (e.g., `AddonController`, `ChatMessage`)
- **Functions**: camelCase (e.g., `handleUserMessage`, `collectAchievements`)
- **Private functions**: Prefix with underscore (e.g., `_validateInput`)
- **Constants**: UPPER_SNAKE_CASE (e.g., `MAX_HISTORY_MESSAGES`)

### Module Pattern

All modules use the addon namespace:
```lua
local addon = WoWAIAssistant
addon.ModuleName = {}
```

### Code Style

- Use `local` variables for module references
- Keep functions focused and small
- Document complex logic with comments
- Deep copy tables when needed (see AddonSettings:New())

### Saved Variables

- Global saved variable: `WoWAIAssistantDB`
- Accessed via `addon.db` after initialization

### Slash Commands

- Primary: `/wowai`
- Alternative: `/aiassistant`

## Testing Structure

### Test Organization

- `tests/unit/` - Unit tests for individual components
- `tests/property/` - Property-based tests verifying universal properties
- `tests/test_helper.lua` - WoW API mocks and property testing utilities

### Property Test Requirements

Each property test must include documentation:
```lua
-- Feature: wow-ai-assistant, Property X: [description]
-- Validates: Requirements X.Y
```

### Test Naming

Test files must end with `_spec.lua` (e.g., `models_spec.lua`)

## WoW API Integration

- Use `CreateFrame()` for UI elements
- Register events with `RegisterEvent()`
- Use color codes for chat output: `|cFFRRGGBB` (e.g., `|cFF00FF00` for green)
- Utility functions in `Core/Init.lua`: `addon:Debug()`, `addon:Print()`, `addon:Error()`
