# WoW AI Assistant

An AI-powered World of Warcraft addon that provides personalized assistance with achievements, collections, and game knowledge.

**🚀 New to this addon? Start with the [Quick Start Guide](QUICKSTART.md)**

## Features

- In-game chat interface for interacting with AI assistant
- Automatic collection of achievement and collection data
- Personalized recommendations based on your progress
- Secure communication with AI service
- Customizable settings and appearance

## Installation

1. Download or clone this repository
2. Copy the `WoWAIAssistant` folder to your World of Warcraft `Interface/AddOns` directory
   - Windows: `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\`
   - Mac: `/Applications/World of Warcraft/_retail_/Interface/AddOns/`
3. Restart World of Warcraft or reload your UI (`/reload`)
4. Configure your API endpoint and key in the addon settings (see Configuration below)

**Important:** You must configure the API settings before the addon will work. See the [API Setup Guide](API_SETUP_GUIDE.md) for detailed instructions.

## Usage

### Opening the Chat Window

- Type `/wowai` or `/aiassistant` to open the chat window
- Ask questions about achievements, collections, lore, or game mechanics
- The AI assistant will provide personalized recommendations based on your character data

### Example Questions

- "What achievements should I work on next?"
- "Which mounts am I missing that are easy to get?"
- "Tell me about the lore of the Lich King"
- "How do I unlock flying in Dragonflight?"
- "What pets should I collect for pet battles?"

### Commands

- `/wowai` - Open chat window
- `/wowai settings` - Open settings panel
- `/aiassistant` - Alternative command to open chat window

## Configuration

### First-Time Setup

Before using the addon, you must configure the API settings to connect to your AI service.

#### Step 1: Access Settings

In-game, open the settings panel using one of these methods:
- Type `/wowai settings` in chat
- Type `/aiassistant settings` in chat
- Open the Interface Options (ESC → Interface → AddOns → WoW AI Assistant)

#### Step 2: Configure API Connection

**Required Settings:**

1. **API Endpoint URL**
   - Enter the full HTTPS URL of your AI service
   - Example: `https://api.yourservice.com/v1/chat`
   - Must use HTTPS for security
   - Default: `https://api.example.com/ai` (must be changed)

2. **API Key**
   - Enter your authentication key/token
   - Obtain this from your AI service provider
   - Keep this secure - never share it
   - Leave blank if your service doesn't require authentication

**Optional Settings:**

3. **Window Size**
   - Width: 300-800 pixels (default: 400)
   - Height: 400-800 pixels (default: 500)
   - Adjust to fit your screen layout

4. **Font Size**
   - Range: 8-20 (default: 12)
   - Larger values for better readability
   - Smaller values to fit more text

5. **Color Scheme**
   - Options: default, dark, light, custom
   - Matches your UI preference

6. **Request Timeout**
   - Range: 10-120 seconds (default: 30)
   - How long to wait for AI responses
   - Increase if your service is slow

7. **Max History Messages**
   - Range: 10-500 (default: 100)
   - Number of messages to keep in chat history
   - Lower values use less memory

#### Step 3: Save and Test

1. Click "Save Settings" or close the settings panel (auto-saves)
2. Type `/wowai` to open the chat window
3. Send a test message like "Hello"
4. If configured correctly, you'll receive a response from the AI

### Setting Up Your AI Service

The addon requires an AI service that accepts HTTP POST requests with the following format:

**Request Format:**
```json
{
  "message": "user's question",
  "playerData": {
    "characterName": "PlayerName",
    "realm": "ServerName",
    "achievements": { ... },
    "collections": { ... }
  }
}
```

**Response Format:**
```json
{
  "success": true,
  "message": "AI response text",
  "error": null
}
```

**Recommended AI Services:**
- OpenAI API (with custom wrapper)
- Anthropic Claude API (with custom wrapper)
- Self-hosted LLM with API endpoint
- Custom AI service with WoW knowledge

### Troubleshooting Configuration

**"Unable to reach AI service"**
- Check your API endpoint URL is correct
- Ensure you're using HTTPS (not HTTP)
- Verify your internet connection
- Check if the service is online

**"Authentication failed"**
- Verify your API key is correct
- Check for extra spaces in the key
- Ensure the key hasn't expired
- Contact your service provider

**"Request timeout"**
- Increase the timeout setting
- Check your network connection
- Verify the service isn't overloaded

**Settings not saving**
- Type `/reload` to reload the UI
- Check for addon conflicts
- Verify WoW has write permissions

### Advanced Configuration

Settings are stored in `WoWAIAssistantDB` saved variable. You can manually edit this in:
```
World of Warcraft\_retail_\WTF\Account\<ACCOUNT>\SavedVariables\WoWAIAssistant.lua
```

**Reset to Defaults:**
- Open settings panel
- Click "Reset to Defaults" button
- Or delete the saved variable file (while WoW is closed)

## Development

### Project Structure

```
WoWAIAssistant/
├── Core/               # Core initialization
├── Models/             # Data models
├── Data/               # Data collection modules
├── Communication/      # API client and request handling
├── UI/                 # User interface components
├── Controller/         # Main controller logic
├── tests/              # Test suite
└── WoWAIAssistant.lua  # Main entry point
```

### Testing

This addon uses the Busted testing framework for Lua with comprehensive unit and property-based tests.

#### Installing Test Dependencies

```bash
# Install LuaRocks (Lua package manager)
# Then install Busted
luarocks install busted
```

#### Running Tests

Run all tests:
```bash
cd WoWAIAssistant
busted tests/
```

Run only property-based tests:
```bash
busted tests/property/
```

Run only unit tests:
```bash
busted tests/unit/
```

Run with coverage:
```bash
busted --coverage tests/
```

Use the provided test runner scripts:
- Windows: `tests\run_tests.bat`
- Unix/Mac: `tests/run_tests.sh`

#### Test Coverage

The addon includes:
- **19 property-based tests** verifying universal correctness properties (100+ iterations each)
- **Unit tests** for edge cases and error scenarios
- All tests are tagged with requirement references for traceability

### Requirements

- World of Warcraft (Retail)
- Lua 5.1+
- Busted testing framework (for development)

## License

MIT License - See LICENSE file for details

## Documentation

### Getting Started
- **[Quick Start Guide](QUICKSTART.md)** - Get up and running in 5 minutes
- **[API Setup Guide](API_SETUP_GUIDE.md)** - Detailed guide for setting up your AI service
- **[Settings Reference](SETTINGS_REFERENCE.md)** - Complete settings documentation

### Development
- **[Structure Documentation](STRUCTURE.md)** - Project organization and architecture
- **[Test Verification](TEST_VERIFICATION.md)** - Test coverage and verification report
- **[Testing Setup](TESTING_SETUP.md)** - How to run the test suite

## Quick Reference

### Default Settings

| Setting | Default Value | Description |
|---------|---------------|-------------|
| API Endpoint | `https://api.example.com/ai` | Your AI service URL (must change) |
| API Key | (empty) | Authentication key for your service |
| Window Size | 400x500 | Chat window dimensions |
| Font Size | 12 | Text size in chat window |
| Color Scheme | default | UI color theme |
| Request Timeout | 30 seconds | How long to wait for responses |
| Max History | 100 messages | Chat history limit |

### Slash Commands

| Command | Description |
|---------|-------------|
| `/wowai` | Open chat window |
| `/wowai settings` | Open settings panel |
| `/aiassistant` | Alternative command for chat window |
| `/reload` | Reload UI (apply settings changes) |

### File Locations

- **Addon Files**: `World of Warcraft\_retail_\Interface\AddOns\WoWAIAssistant\`
- **Saved Settings**: `World of Warcraft\_retail_\WTF\Account\<ACCOUNT>\SavedVariables\WoWAIAssistant.lua`

## Support

For issues, questions, or contributions, please visit the project repository.

### Common Issues

- **"Unable to reach AI service"** - Check API endpoint URL and internet connection
- **"Authentication failed"** - Verify API key is correct
- **Settings not saving** - Type `/reload` to reload the UI
- **Addon not loading** - Check folder is in correct AddOns directory
