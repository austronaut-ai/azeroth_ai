# Technology Stack

## Language & Runtime

- **Lua 5.1+** - Primary language (WoW addon environment)
- **World of Warcraft API** - Game integration layer

## Testing Framework

- **Busted** - Lua testing framework for unit and property-based tests
- Property-based testing utilities in `tests/test_helper.lua`

## Dependencies

- **Optional**: Ace3 library (specified in .toc file)
- No external Lua libraries required for runtime

## Common Commands

### Running Tests

Windows:
```bash
cd WoWAIAssistant
busted tests\
```

Unix/Mac:
```bash
cd WoWAIAssistant
busted tests/
```

Or use the provided scripts:
- Windows: `tests\run_tests.bat`
- Unix/Mac: `tests/run_tests.sh`

### Test with Coverage

```bash
busted --coverage tests/
```

### Installing Test Dependencies

```bash
luarocks install busted
```

## Build System

No build step required - Lua files are loaded directly by WoW. The `.toc` file defines the load order.

## Installation

Copy the `WoWAIAssistant` folder to `World of Warcraft/Interface/AddOns/` and reload UI with `/reload` command.
