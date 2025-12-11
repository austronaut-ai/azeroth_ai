# Settings Reference

Complete reference for all WoW AI Assistant settings.

## Accessing Settings

- In-game command: `/wowai settings`
- Alternative: `/aiassistant settings`
- Interface Options: ESC → Interface → AddOns → WoW AI Assistant

## Settings Overview

### API Connection Settings

#### API Endpoint
- **Type**: Text (URL)
- **Default**: `https://api.example.com/ai`
- **Required**: Yes
- **Description**: The HTTPS URL of your AI service endpoint
- **Validation**: Must start with `https://`
- **Example**: `https://your-service.vercel.app/api/ai`

**Notes:**
- Must be changed from default before addon will work
- HTTP (non-secure) endpoints are rejected for security
- Include the full path to the endpoint
- Test endpoint with curl before configuring

#### API Key
- **Type**: Text (password)
- **Default**: (empty)
- **Required**: Depends on your service
- **Description**: Authentication key/token for your AI service
- **Security**: Never share this key
- **Example**: `sk-abc123def456...`

**Notes:**
- Leave blank if your service doesn't require authentication
- Stored in WoW saved variables (not encrypted)
- Transmitted in Authorization header
- Rotate periodically for security

### Window Settings

#### Window Position
- **Type**: Coordinates (x, y)
- **Default**: `{x = 100, y = 100}`
- **Range**: Any valid screen coordinates
- **Description**: Location of chat window on screen
- **Auto-saved**: Yes (when you drag the window)

**Notes:**
- Automatically saved when you move the window
- Reset to default if off-screen after resolution change
- Relative to top-left corner of screen

#### Window Size
- **Type**: Dimensions (width, height)
- **Default**: `{width = 400, height = 500}`
- **Range**: 
  - Width: 300-800 pixels
  - Height: 400-800 pixels
- **Description**: Size of the chat window

**Notes:**
- Larger windows show more message history
- Smaller windows take less screen space
- Adjust based on your UI layout and resolution

### Display Settings

#### Font Size
- **Type**: Number
- **Default**: `12`
- **Range**: 8-20
- **Description**: Size of text in the chat window

**Recommendations:**
- **8-10**: Compact, fits more text
- **12-14**: Standard, good readability
- **16-20**: Large, easier to read

#### Color Scheme
- **Type**: Selection
- **Default**: `default`
- **Options**: 
  - `default` - Standard WoW UI colors
  - `dark` - Dark theme
  - `light` - Light theme
  - `custom` - User-defined colors (future feature)
- **Description**: Visual theme for the chat window

**Notes:**
- Matches your overall UI preference
- Custom colors not yet implemented

### Performance Settings

#### Max History Messages
- **Type**: Number
- **Default**: `100`
- **Range**: 10-500
- **Description**: Maximum number of messages to keep in chat history

**Recommendations:**
- **10-50**: Low memory usage, minimal history
- **100-200**: Balanced (recommended)
- **300-500**: Full history, higher memory usage

**Notes:**
- Older messages are automatically removed
- Does not affect saved chat logs
- Lower values improve performance on older systems

#### Request Timeout
- **Type**: Number (seconds)
- **Default**: `30`
- **Range**: 10-120
- **Description**: How long to wait for AI service response

**Recommendations:**
- **10-20**: Fast services, good connection
- **30-45**: Standard (recommended)
- **60-120**: Slow services or poor connection

**Notes:**
- Request is cancelled if timeout is reached
- You can retry after timeout
- Increase if you frequently see timeout errors

### Debug Settings

#### Debug Mode
- **Type**: Boolean
- **Default**: `false`
- **Options**: true/false
- **Description**: Enable detailed logging for troubleshooting

**Notes:**
- Logs appear in chat window
- Useful for diagnosing connection issues
- Disable for normal use (reduces spam)

## Saved Variables

Settings are stored in:
```
World of Warcraft\_retail_\WTF\Account\<ACCOUNT>\SavedVariables\WoWAIAssistant.lua
```

### Manual Editing

You can manually edit settings by:
1. Close World of Warcraft
2. Open the saved variables file in a text editor
3. Modify the `settings` table
4. Save and restart WoW

**Example:**
```lua
WoWAIAssistantDB = {
    settings = {
        apiEndpoint = "https://your-service.com/api/ai",
        apiKey = "your-key-here",
        windowPosition = {
            x = 150,
            y = 200,
        },
        windowSize = {
            width = 450,
            height = 550,
        },
        fontSize = 14,
        colorScheme = "dark",
        maxHistoryMessages = 150,
        requestTimeout = 45,
        debug = false,
    },
}
```

### Resetting Settings

**Method 1: In-Game**
1. Open settings: `/wowai settings`
2. Click "Reset to Defaults" button
3. Confirm the reset

**Method 2: Delete Saved Variables**
1. Close World of Warcraft
2. Delete `WoWAIAssistant.lua` from SavedVariables folder
3. Restart WoW (settings will be recreated with defaults)

**Method 3: Manual Edit**
1. Close World of Warcraft
2. Open saved variables file
3. Delete the entire `WoWAIAssistantDB` table
4. Save and restart WoW

## Settings Validation

The addon validates settings when you save:

### API Endpoint Validation
- ✅ Must not be empty
- ✅ Must start with `https://`
- ✅ Must be a valid URL format
- ❌ Rejects HTTP (non-secure) URLs

### Numeric Range Validation
- Font size: 8-20
- Window width: 300-800
- Window height: 400-800
- Max history: 10-500
- Timeout: 10-120

### Invalid Settings
If a setting is invalid:
- Error message is displayed
- Setting reverts to previous value
- Other valid settings are still saved

## Settings and Performance

### Memory Usage

Settings that affect memory:
- **Max History Messages**: Higher = more memory
- **Window Size**: Minimal impact
- **Font Size**: Minimal impact

**Recommendations:**
- 100 messages ≈ 50KB memory
- 500 messages ≈ 250KB memory
- Use lower values on older systems

### Network Usage

Settings that affect network:
- **Request Timeout**: Longer timeout = connection held longer
- **API Endpoint**: Different services have different speeds

**Recommendations:**
- Use geographically close servers
- Choose fast AI services
- Optimize your service for quick responses

## Troubleshooting Settings

### Settings Not Saving

**Symptoms:**
- Changes revert after `/reload`
- Settings panel shows old values

**Solutions:**
1. Check WoW has write permissions to WTF folder
2. Verify no other addon is conflicting
3. Try deleting saved variables and reconfiguring
4. Check for file system errors

### Settings Causing Errors

**Symptoms:**
- Addon fails to load
- Error messages on login

**Solutions:**
1. Reset to defaults (see above)
2. Check saved variables file for corruption
3. Manually edit to fix invalid values
4. Delete saved variables if corrupted

### Window Off-Screen

**Symptoms:**
- Can't see chat window after opening
- Window position seems wrong

**Solutions:**
1. Reset window position in settings
2. Manually edit saved variables:
   ```lua
   windowPosition = { x = 100, y = 100 }
   ```
3. Use `/reload` after changing

## Advanced Configuration

### Custom API Headers

Currently not supported in UI, but can be added by modifying:
```lua
-- In Communication/APIClient.lua
-- Add custom headers to HTTP requests
```

### Multiple Profiles

Not currently supported. All characters on an account share settings.

**Workaround:**
- Use different WoW accounts for different profiles
- Manually swap saved variables files

### Backup Settings

To backup your settings:
1. Copy `WoWAIAssistant.lua` from SavedVariables
2. Store in safe location
3. Restore by copying back

## Security Considerations

### API Key Storage

⚠️ **Important Security Notes:**
- API keys are stored in plain text
- Anyone with access to your computer can read them
- WoW saved variables are not encrypted
- Consider using a dedicated API key for the addon

**Best Practices:**
1. Use a separate API key just for this addon
2. Set usage limits on the key
3. Rotate keys periodically
4. Don't share your saved variables file
5. Use a wrapper service instead of direct API keys

### HTTPS Enforcement

The addon enforces HTTPS for security:
- Prevents man-in-the-middle attacks
- Protects API keys in transit
- Ensures data privacy

**Cannot be disabled** - this is intentional for security.

## Future Settings

Planned settings for future versions:
- Custom color schemes
- Multiple AI service profiles
- Message formatting options
- Keyboard shortcuts
- Auto-response triggers
- Chat history export

## Getting Help

If you have issues with settings:
1. Check this reference document
2. Review [QUICKSTART.md](QUICKSTART.md)
3. See [API_SETUP_GUIDE.md](API_SETUP_GUIDE.md)
4. Check error messages in chat window
5. Enable debug mode for detailed logs
