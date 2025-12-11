# Property-Based Tests

This directory contains property-based tests for the WoW AI Assistant addon.

## About Property-Based Testing

Property-based testing verifies that universal properties hold across many randomly generated inputs. Each test runs a minimum of 100 iterations with different random inputs to ensure correctness.

## Test Organization

Property tests are organized by feature area:
- `ui_properties_spec.lua` - UI component properties
- `data_properties_spec.lua` - Data collection and serialization properties
- `communication_properties_spec.lua` - API communication properties
- `settings_properties_spec.lua` - Settings persistence properties

## Running Property Tests

```bash
# Run all property tests
busted tests/property/

# Run specific property test file
busted tests/property/ui_properties_spec.lua
```

## Property Test Format

Each property test must include a comment tag referencing the design document:

```lua
-- Feature: wow-ai-assistant, Property X: [property description]
-- Validates: Requirements X.Y
```

This ensures traceability between requirements, design properties, and test implementation.
