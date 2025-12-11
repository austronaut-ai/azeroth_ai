# Project Structure

This document describes the organization of the WoW AI Assistant addon codebase.

## Directory Layout

```
WoWAIAssistant/
│
├── WoWAIAssistant.toc          # Addon metadata and file load order
├── WoWAIAssistant.lua          # Main entry point and event handling
├── README.md                   # User documentation
├── STRUCTURE.md                # This file
├── .gitignore                  # Git ignore rules
│
├── Core/                       # Core initialization
│   └── Init.lua                # Addon namespace and utilities
│
├── Models/                     # Data models
│   ├── PlayerData.lua          # Player achievement/collection data
│   ├── ChatMessage.lua         # Chat message representation
│   ├── APIRequest.lua          # API request representation
│   └── AddonSettings.lua       # Settings model with defaults
│
├── Data/                       # Data collection modules
│   ├── AchievementCollector.lua    # Achievement data collection
│   └── CollectionCollector.lua     # Mount/pet/toy/transmog collection
│
├── Communication/              # API communication layer
│   ├── APIClient.lua           # HTTP client for AI service
│   └── RequestQueue.lua        # Request queue management
│
├── UI/                         # User interface components
│   ├── ChatFrame.lua           # Main chat window
│   └── SettingsPanel.lua       # Settings configuration panel
│
├── Controller/                 # Application controller
│   └── AddonController.lua     # Main controller coordinating all layers
│
└── tests/                      # Test suite
    ├── .busted                 # Busted configuration
    ├── test_helper.lua         # Test utilities and mocks
    ├── run_tests.sh            # Test runner (Unix/Mac)
    ├── run_tests.bat           # Test runner (Windows)
    │
    ├── unit/                   # Unit tests
    │   ├── models_spec.lua     # Model unit tests
    │   ├── ui_spec.lua         # UI component unit tests
    │   ├── data_collectors_spec.lua  # Data collector unit tests
    │   └── api_error_spec.lua  # API error handling unit tests
    │
    └── property/               # Property-based tests
        ├── README.md           # Property testing documentation
        ├── ui_properties_spec.lua          # UI property tests (Properties 1-4, 6)
        ├── settings_properties_spec.lua    # Settings property tests (Properties 16-17)
        ├── controller_properties_spec.lua  # Controller property tests (Properties 5, 18)
        ├── achievement_properties_spec.lua # Achievement property tests (Property 8)
        ├── collection_properties_spec.lua  # Collection property tests (Property 9)
        ├── serialization_properties_spec.lua # Serialization property tests (Property 10)
        ├── cache_properties_spec.lua       # Cache property tests (Property 11)
        └── api_properties_spec.lua         # API property tests (Properties 7, 12-15, 19)
```

## File Loading Order

The `.toc` file defines the order in which Lua files are loaded:

1. **Core/Init.lua** - Sets up addon namespace
2. **Models/** - Data structures
3. **Data/** - Data collection modules
4. **Communication/** - API client
5. **UI/** - User interface
6. **Controller/** - Main controller
7. **WoWAIAssistant.lua** - Event handlers and initialization

This order ensures dependencies are loaded before they're needed.

## Module Dependencies

```
WoWAIAssistant.lua
    ├── Core/Init.lua (namespace)
    ├── Controller/AddonController.lua
    │   ├── UI/ChatFrame.lua
    │   │   └── Models/ChatMessage.lua
    │   ├── UI/SettingsPanel.lua
    │   │   └── Models/AddonSettings.lua
    │   ├── Data/AchievementCollector.lua
    │   │   └── Models/PlayerData.lua
    │   ├── Data/CollectionCollector.lua
    │   │   └── Models/PlayerData.lua
    │   └── Communication/APIClient.lua
    │       ├── Models/APIRequest.lua
    │       └── Communication/RequestQueue.lua
```

## Testing Structure

- **tests/test_helper.lua** - Provides WoW API mocks and property testing utilities
- **tests/unit/** - Unit tests for individual components
- **tests/property/** - Property-based tests verifying universal properties

Each property test must include a comment tag:
```lua
-- Feature: wow-ai-assistant, Property X: [description]
-- Validates: Requirements X.Y
```

## Coding Conventions

- Use local variables for module references
- Prefix private functions with underscore
- Use PascalCase for module names
- Use camelCase for function names
- Document complex logic with comments
- Keep functions focused and small
