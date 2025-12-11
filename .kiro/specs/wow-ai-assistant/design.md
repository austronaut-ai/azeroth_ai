# Design Document: WoW AI Assistant Addon

## Overview

The WoW AI Assistant is a World of Warcraft addon that provides an in-game chat interface for interacting with an AI agent specialized in World of Warcraft content. The addon collects player achievement and collection data, sends it along with player queries to an external AI service, and displays responses in an intuitive chat interface.

The system consists of two main components:
1. **WoW Addon (Client)** - A Lua-based addon running within the WoW game client
2. **AI Service (Server)** - An external HTTP API service that processes queries and returns responses

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────┐
│         WoW Game Client                 │
│  ┌───────────────────────────────────┐  │
│  │      WoW AI Assistant Addon       │  │
│  │                                   │  │
│  │  ┌─────────────┐  ┌────────────┐ │  │
│  │  │ UI Layer    │  │ Data Layer │ │  │
│  │  │ - Chat UI   │  │ - WoW API  │ │  │
│  │  │ - Settings  │  │ - Cache    │ │  │
│  │  └──────┬──────┘  └─────┬──────┘ │  │
│  │         │                │        │  │
│  │  ┌──────┴────────────────┴──────┐ │  │
│  │  │    Communication Layer       │ │  │
│  │  │    - HTTP Client             │ │  │
│  │  │    - Request Queue           │ │  │
│  │  └──────────────┬───────────────┘ │  │
│  └─────────────────┼─────────────────┘  │
└────────────────────┼─────────────────────┘
                     │ HTTPS
                     │
          ┌──────────▼──────────┐
          │   AI Service API    │
          │  - Query Processing │
          │  - Context Analysis │
          │  - Response Gen     │
          └─────────────────────┘
```

### Component Breakdown

**UI Layer**
- Chat window frame with message history
- Text input field for queries
- Settings panel for configuration
- Visual feedback for loading states

**Data Layer**
- Achievement data collector using WoW API
- Collection data collector (mounts, pets, toys, transmog)
- Local cache for player data
- Data serialization for API transmission

**Communication Layer**
- HTTP client for API requests (using WoW's C_HTTPRequest or similar)
- Request queue for managing concurrent requests
- Response parser and error handler
- Retry logic for failed requests

## Components and Interfaces

### 1. UI Components

**ChatFrame**
- Responsibilities: Display chat interface, handle user input, show message history
- Key Methods:
  - `Show()` - Display the chat window
  - `Hide()` - Hide the chat window
  - `AddMessage(sender, message, timestamp)` - Add message to history
  - `SetLoading(isLoading)` - Show/hide loading indicator
  - `ClearHistory()` - Clear message history

**SettingsPanel**
- Responsibilities: Display and manage addon configuration
- Key Methods:
  - `Show()` - Display settings panel
  - `GetSetting(key)` - Retrieve a setting value
  - `SetSetting(key, value)` - Update a setting value
  - `ResetToDefaults()` - Reset all settings

### 2. Data Collection Components

**AchievementCollector**
- Responsibilities: Collect and format achievement data
- Key Methods:
  - `CollectAchievements()` - Returns table of achievement data
  - `GetAchievementStatus(achievementId)` - Check if achievement is completed
  - `UpdateCache()` - Refresh cached achievement data

**CollectionCollector**
- Responsibilities: Collect mount, pet, toy, and transmog data
- Key Methods:
  - `CollectMounts()` - Returns table of mount collection data
  - `CollectPets()` - Returns table of pet collection data
  - `CollectToys()` - Returns table of toy collection data
  - `CollectTransmog()` - Returns table of transmog appearance data
  - `UpdateCache()` - Refresh cached collection data

### 3. Communication Components

**APIClient**
- Responsibilities: Handle HTTP communication with AI service
- Key Methods:
  - `SendQuery(message, playerData, callback)` - Send query to AI service
  - `CancelRequest(requestId)` - Cancel pending request
  - `SetEndpoint(url)` - Configure API endpoint
  - `SetAPIKey(key)` - Configure authentication

**RequestQueue**
- Responsibilities: Manage concurrent API requests
- Key Methods:
  - `Enqueue(request)` - Add request to queue
  - `ProcessNext()` - Process next queued request
  - `Clear()` - Clear all pending requests

### 4. Core Controller

**AddonController**
- Responsibilities: Coordinate between UI, data, and communication layers
- Key Methods:
  - `Initialize()` - Set up addon on load
  - `HandleUserMessage(message)` - Process user input
  - `HandleAPIResponse(response)` - Process AI service response
  - `HandleError(error)` - Handle and display errors

## Data Models

### PlayerData
```lua
PlayerData = {
    characterName = string,
    realm = string,
    achievements = {
        [achievementId] = {
            id = number,
            completed = boolean,
            completedDate = number (timestamp),
            progress = {
                current = number,
                required = number
            }
        }
    },
    collections = {
        mounts = {
            [mountId] = {
                id = number,
                collected = boolean,
                name = string
            }
        },
        pets = {
            [petId] = {
                id = number,
                collected = boolean,
                name = string
            }
        },
        toys = {
            [toyId] = {
                id = number,
                collected = boolean
            }
        },
        transmog = {
            appearances = number (count),
            sources = number (count)
        }
    }
}
```

### ChatMessage
```lua
ChatMessage = {
    sender = string, -- "player" or "ai"
    content = string,
    timestamp = number,
    id = string (unique identifier)
}
```

### APIRequest
```lua
APIRequest = {
    id = string (unique identifier),
    message = string,
    playerData = PlayerData,
    timestamp = number,
    callback = function,
    retryCount = number
}
```

### APIResponse
```lua
APIResponse = {
    success = boolean,
    message = string,
    error = string (optional),
    requestId = string
}
```

### AddonSettings
```lua
AddonSettings = {
    apiEndpoint = string,
    apiKey = string,
    windowPosition = {x = number, y = number},
    windowSize = {width = number, height = number},
    fontSize = number,
    colorScheme = string,
    maxHistoryMessages = number,
    requestTimeout = number
}
```

## Correctness Properties

*A property is a characteristic or behavior that should hold true across all valid executions of a system-essentially, a formal statement about what the system should do. Properties serve as the bridge between human-readable specifications and machine-verifiable correctness guarantees.*


### Property Reflection

After analyzing all acceptance criteria, several properties can be consolidated to eliminate redundancy:
- UI visibility state changes (show/hide) can be tested with a single state transition property
- Message display properties can be unified since both player and AI messages follow the same pattern
- Player data inclusion in requests can be tested together rather than separately for achievements and collections
- Cache invalidation follows the same pattern for all data types
- Settings persistence is fundamentally a round-trip property that covers both changes and resets

### Correctness Properties

Property 1: UI visibility state transitions
*For any* chat window, calling Show() should make the window visible, and calling Hide() should make it invisible
**Validates: Requirements 1.1, 1.3**

Property 2: UI component presence
*For any* visible chat window, the window should contain both a text input field and a message history area
**Validates: Requirements 1.2**

Property 3: Window position persistence (round-trip)
*For any* window position, if the position is saved and the addon is reloaded, the restored position should equal the saved position
**Validates: Requirements 1.5**

Property 4: Message display with metadata
*For any* message added to chat history, the displayed message should include the sender, content, and a valid timestamp
**Validates: Requirements 2.2, 2.3**

Property 5: Empty message rejection
*For any* string composed entirely of whitespace or empty string, attempting to send it should be rejected and no API call should be made
**Validates: Requirements 2.4**

Property 6: Loading indicator state
*For any* pending API request, the loading indicator should be visible, and when the request completes or fails, the indicator should be hidden
**Validates: Requirements 2.5**

Property 7: Player data inclusion in requests
*For any* API request, the request payload should include both achievement data and collection data (mounts, pets, toys, transmog)
**Validates: Requirements 3.1, 4.1**

Property 8: Achievement data structure
*For any* collected achievement data, each achievement entry should include an ID, completion status, and if completed, a completion date
**Validates: Requirements 3.2**

Property 9: Collection data structure
*For any* collected collection data, the data should include all four categories (mounts, pets, toys, transmog) with item IDs and collection status
**Validates: Requirements 4.2**

Property 10: Player data serialization round-trip
*For any* PlayerData object, serializing then deserializing should produce an equivalent object with all fields preserved
**Validates: Requirements 3.3, 4.3**

Property 11: Cache invalidation
*For any* cached player data, when the underlying game data changes (achievement completed or item collected), the next query should include the updated data
**Validates: Requirements 3.4, 4.4**

Property 12: HTTPS protocol enforcement
*For any* API request, the endpoint URL should use the HTTPS protocol scheme
**Validates: Requirements 8.1**

Property 13: API credential transmission
*For any* API request where authentication is configured, the request should include the API key in the appropriate header or parameter
**Validates: Requirements 8.2**

Property 14: Error message sanitization
*For any* error response from the API, the displayed error message should not contain sensitive information such as API keys, internal URLs, or stack traces
**Validates: Requirements 8.3**

Property 15: Service unavailability handling
*For any* failed API request due to service unavailability, the addon should either queue the request for retry or display a service status message to the user
**Validates: Requirements 8.4**

Property 16: Settings persistence round-trip
*For any* setting value, if the value is changed and saved, then after addon reload, the retrieved setting should equal the saved value
**Validates: Requirements 9.2, 9.3, 9.4**

Property 17: Settings reset to defaults
*For any* modified settings, calling ResetToDefaults() should restore all settings to their initial default values
**Validates: Requirements 9.5**

Property 18: Error response handling
*For any* API error response, the addon should display a user-friendly error message in the chat interface without crashing
**Validates: Requirements 10.1**

Property 19: Request timeout handling
*For any* API request that exceeds the timeout threshold, the request should be cancelled and the user should be able to send a new request
**Validates: Requirements 10.3**

## Error Handling

### Error Categories

**Network Errors**
- Connection timeout: Display "Unable to reach AI service. Please check your connection."
- Connection refused: Display "AI service is unavailable. Please try again later."
- DNS resolution failure: Display "Cannot connect to AI service. Check your network settings."

**API Errors**
- 400 Bad Request: Display "Invalid request. Please try rephrasing your question."
- 401 Unauthorized: Display "Authentication failed. Please check your API key in settings."
- 429 Rate Limited: Display "Too many requests. Please wait a moment and try again."
- 500 Server Error: Display "AI service encountered an error. Please try again."

**Data Collection Errors**
- WoW API unavailable: Continue with partial data, display warning "Some game data unavailable"
- Invalid achievement ID: Skip invalid entries, log warning
- Collection API failure: Omit failed category, continue with available data

**Validation Errors**
- Empty message: Prevent send, no error message needed
- Invalid settings: Revert to defaults, display "Invalid setting value, using default"
- Malformed API response: Display "Received invalid response from AI service"

### Error Recovery Strategies

**Retry Logic**
- Network timeouts: Retry up to 3 times with exponential backoff (1s, 2s, 4s)
- Rate limiting: Wait for retry-after header duration before retrying
- Server errors (5xx): Retry once after 5 seconds

**Graceful Degradation**
- If achievement data unavailable: Send query without achievement context
- If collection data unavailable: Send query without collection context
- If both unavailable: Send query with character name and realm only

**User Notification**
- Transient errors: Show temporary notification that auto-dismisses
- Persistent errors: Show persistent message with suggested action
- Critical errors: Disable send button until issue resolved

## Testing Strategy

### Unit Testing

The addon will use a Lua unit testing framework (such as busted or lua-TestMore) to test individual components in isolation.

**Unit Test Coverage:**
- UI component initialization and state management
- Data collection functions with mocked WoW API responses
- Settings serialization and deserialization
- Error message formatting and sanitization
- Request queue management
- Specific edge cases:
  - Empty achievement list handling (3.5)
  - Missing collection categories (4.5)
  - Network connectivity loss (10.2)
  - Invalid API responses (10.4)
  - WoW API failures (10.5)

**Example Unit Tests:**
- Test that ChatFrame initializes with correct default state
- Test that AchievementCollector handles empty achievement list
- Test that error messages are properly sanitized
- Test that settings panel displays all configuration options (9.1)
- Test that default window position is set correctly (1.4)
- Test that HTTPS URLs are validated (8.1)

### Property-Based Testing

The addon will use a property-based testing library for Lua (such as lust with custom generators or a QuickCheck-style library) to verify universal properties across many randomly generated inputs.

**Property-Based Test Configuration:**
- Each property test should run a minimum of 100 iterations
- Each test must be tagged with a comment referencing the design document property
- Tag format: `-- Feature: wow-ai-assistant, Property X: [property description]`

**Property Test Coverage:**
- Each correctness property listed above will be implemented as a property-based test
- Tests will generate random valid inputs (messages, player data, settings, etc.)
- Tests will verify the specified property holds across all generated inputs

**Test Generators:**
- Random chat messages (various lengths, special characters, unicode)
- Random player data (varying achievement counts, collection sizes)
- Random settings values (valid and boundary values)
- Random API responses (success, errors, malformed data)
- Random window positions and sizes

**Property Test Implementation:**
- Property 1-19: Each will have a dedicated property-based test
- Tests will use mocks for WoW API and HTTP client to control inputs
- Tests will verify invariants hold across all random inputs

### Integration Testing

While the focus is on unit and property tests, some integration tests will verify component interactions:
- UI layer correctly triggers data collection and API calls
- API responses correctly update UI state
- Settings changes correctly affect behavior across components

### Test Execution

Tests should be run:
- During development after each component implementation
- Before committing changes
- As part of any CI/CD pipeline if applicable

## Implementation Notes

### WoW API Limitations

- HTTP requests in WoW addons may require external libraries or workarounds depending on the WoW version
- Some WoW APIs are restricted and may not be available in combat or certain contexts
- Achievement and collection APIs may have rate limits or caching behavior

### Performance Considerations

- Cache player data to avoid excessive WoW API calls
- Implement request throttling to prevent API spam
- Limit message history size to prevent memory issues
- Use lazy loading for large data sets

### Security Considerations

- Never log or display API keys in plain text
- Sanitize all error messages before displaying to user
- Validate all API responses before processing
- Use secure storage for API credentials (WoW's saved variables with encryption if possible)

### Extensibility

The design allows for future enhancements:
- Support for multiple AI service providers
- Customizable chat commands
- Integration with other addons
- Export/import of chat history
- Voice input/output support
