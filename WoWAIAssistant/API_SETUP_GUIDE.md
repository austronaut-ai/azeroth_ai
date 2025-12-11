# API Setup Guide

This guide explains how to configure the WoW AI Assistant addon to connect to an AI service.

## Overview

The addon communicates with an external AI service via HTTPS to provide intelligent responses about World of Warcraft. You need to set up and configure an AI service endpoint before the addon can function.

## Quick Start

1. **Get an AI service endpoint** (see options below)
2. **Open addon settings** in-game: `/wowai settings`
3. **Enter API endpoint URL** (must be HTTPS)
4. **Enter API key** (if required)
5. **Save and test** with `/wowai`

## AI Service Requirements

Your AI service must meet these requirements:

### 1. HTTPS Protocol
- The addon enforces HTTPS for security
- HTTP endpoints will be rejected
- Use a valid SSL certificate

### 2. HTTP POST Endpoint
- Accept POST requests with JSON payload
- Return JSON responses
- Handle CORS if needed (for web-based services)

### 3. Request Format

The addon sends requests in this format:

```json
POST /your-endpoint
Content-Type: application/json
Authorization: Bearer YOUR_API_KEY (if configured)

{
  "message": "What achievements should I work on?",
  "playerData": {
    "characterName": "Thrall",
    "realm": "Area 52",
    "achievements": {
      "6": {
        "id": 6,
        "completed": true,
        "completedDate": 1234567890,
        "progress": {
          "current": 10,
          "required": 10
        }
      }
    },
    "collections": {
      "mounts": {
        "230": {
          "id": 230,
          "collected": true,
          "name": "Swift Palomino"
        }
      },
      "pets": { ... },
      "toys": { ... },
      "transmog": {
        "appearances": 1523,
        "sources": 2847
      }
    }
  }
}
```

### 4. Response Format

Your service must return responses in this format:

**Success Response:**
```json
{
  "success": true,
  "message": "Based on your achievements, I recommend working on...",
  "error": null
}
```

**Error Response:**
```json
{
  "success": false,
  "message": null,
  "error": "Rate limit exceeded. Please try again in 60 seconds."
}
```

## AI Service Options

### Option 1: OpenAI API (Recommended)

Use OpenAI's GPT models with a custom wrapper service.

**Setup:**
1. Get an OpenAI API key from https://platform.openai.com/
2. Create a wrapper service that:
   - Receives requests from the addon
   - Formats them for OpenAI's API
   - Includes WoW-specific context
   - Returns responses in the required format

**Example Wrapper (Node.js):**
```javascript
const express = require('express');
const OpenAI = require('openai');

const app = express();
const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });

app.post('/ai', async (req, res) => {
  const { message, playerData } = req.body;
  
  const systemPrompt = `You are a World of Warcraft assistant. 
  The player is ${playerData.characterName} on ${playerData.realm}.
  They have ${Object.keys(playerData.achievements).length} achievements.
  Help them with WoW-related questions.`;
  
  const completion = await openai.chat.completions.create({
    model: "gpt-4",
    messages: [
      { role: "system", content: systemPrompt },
      { role: "user", content: message }
    ]
  });
  
  res.json({
    success: true,
    message: completion.choices[0].message.content,
    error: null
  });
});

app.listen(3000);
```

**Addon Configuration:**
- API Endpoint: `https://your-domain.com/ai`
- API Key: Your wrapper's authentication key (not OpenAI key)

### Option 2: Anthropic Claude API

Similar to OpenAI, requires a wrapper service.

**Setup:**
1. Get Claude API key from https://console.anthropic.com/
2. Create wrapper service (similar to OpenAI example)
3. Use Claude's API format

**Addon Configuration:**
- API Endpoint: `https://your-domain.com/ai`
- API Key: Your wrapper's authentication key

### Option 3: Self-Hosted LLM

Run your own language model locally or on a server.

**Options:**
- **Ollama** - Easy local LLM hosting
- **LM Studio** - Desktop LLM application
- **Text Generation WebUI** - Web-based interface
- **vLLM** - High-performance inference server

**Setup Example (Ollama):**
```bash
# Install Ollama
curl https://ollama.ai/install.sh | sh

# Download a model
ollama pull llama2

# Create API wrapper
# (Ollama has built-in API, just need to format responses)
```

**Addon Configuration:**
- API Endpoint: `https://your-server.com:11434/api/generate`
- API Key: (leave blank if no auth)

### Option 4: Custom AI Service

Build your own AI service from scratch.

**Requirements:**
- HTTPS endpoint
- JSON request/response handling
- WoW knowledge base (optional but recommended)
- Rate limiting and error handling

**Recommended Stack:**
- Backend: Node.js, Python (Flask/FastAPI), Go
- AI: OpenAI API, Anthropic, or local LLM
- Database: Store WoW data, user preferences
- Hosting: AWS, Google Cloud, Azure, or self-hosted

## Security Best Practices

### 1. API Key Security
- Never share your API key
- Don't commit keys to version control
- Rotate keys periodically
- Use environment variables for keys

### 2. HTTPS Only
- Always use HTTPS endpoints
- Use valid SSL certificates
- Don't disable certificate validation

### 3. Rate Limiting
- Implement rate limits on your service
- Handle 429 (Too Many Requests) responses
- Add exponential backoff

### 4. Input Validation
- Validate all incoming data
- Sanitize user messages
- Limit message length
- Check for malicious content

### 5. Error Handling
- Don't expose sensitive info in errors
- Log errors securely
- Return user-friendly messages
- Handle timeouts gracefully

## Testing Your Configuration

### 1. Test Endpoint Connectivity

Use curl to test your endpoint:
```bash
curl -X POST https://your-api.com/ai \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer YOUR_KEY" \
  -d '{
    "message": "Hello",
    "playerData": {
      "characterName": "Test",
      "realm": "Test",
      "achievements": {},
      "collections": {}
    }
  }'
```

Expected response:
```json
{
  "success": true,
  "message": "Hello! How can I help you with World of Warcraft?",
  "error": null
}
```

### 2. Test in WoW

1. Configure addon settings
2. Type `/wowai` to open chat
3. Send message: "Hello"
4. Check for response

### 3. Test Error Handling

1. Enter invalid API key
2. Send a message
3. Should see: "Authentication failed"

### 4. Test Timeout

1. Set timeout to 5 seconds
2. If service is slow, should see timeout message

## Common Issues

### "Unable to reach AI service"

**Causes:**
- Incorrect URL
- Service is down
- Firewall blocking connection
- Network issues

**Solutions:**
- Verify URL is correct and uses HTTPS
- Test endpoint with curl
- Check firewall settings
- Try from different network

### "Authentication failed"

**Causes:**
- Wrong API key
- Key expired
- Key not configured on service

**Solutions:**
- Double-check API key
- Regenerate key if expired
- Verify service accepts the key

### "Request timeout"

**Causes:**
- Service is slow
- Network latency
- Timeout setting too low

**Solutions:**
- Increase timeout in settings
- Check service performance
- Optimize service response time

### "Invalid response from AI service"

**Causes:**
- Service returning wrong format
- Missing required fields
- Malformed JSON

**Solutions:**
- Check service response format
- Ensure all required fields present
- Validate JSON syntax

## Example Service Implementations

### Minimal Python Service (Flask)

```python
from flask import Flask, request, jsonify
import openai

app = Flask(__name__)
openai.api_key = "your-openai-key"

@app.route('/ai', methods=['POST'])
def ai_endpoint():
    data = request.json
    message = data.get('message')
    player_data = data.get('playerData')
    
    # Create context from player data
    context = f"Player: {player_data['characterName']} on {player_data['realm']}"
    
    # Call OpenAI
    response = openai.ChatCompletion.create(
        model="gpt-4",
        messages=[
            {"role": "system", "content": f"You are a WoW assistant. {context}"},
            {"role": "user", "content": message}
        ]
    )
    
    return jsonify({
        "success": True,
        "message": response.choices[0].message.content,
        "error": None
    })

if __name__ == '__main__':
    app.run(ssl_context='adhoc')  # Use proper SSL in production
```

### Minimal Node.js Service (Express)

```javascript
const express = require('express');
const https = require('https');
const fs = require('fs');

const app = express();
app.use(express.json());

app.post('/ai', async (req, res) => {
  const { message, playerData } = req.body;
  
  // Your AI logic here
  const aiResponse = await getAIResponse(message, playerData);
  
  res.json({
    success: true,
    message: aiResponse,
    error: null
  });
});

const options = {
  key: fs.readFileSync('key.pem'),
  cert: fs.readFileSync('cert.pem')
};

https.createServer(options, app).listen(443);
```

## Support

For issues with:
- **Addon configuration**: Check addon documentation
- **API service setup**: Refer to your service provider's docs
- **Connection issues**: Test with curl first
- **Response format**: Validate against examples above

## Additional Resources

- [OpenAI API Documentation](https://platform.openai.com/docs)
- [Anthropic Claude API](https://docs.anthropic.com/)
- [Ollama Documentation](https://ollama.ai/docs)
- [WoW API Documentation](https://wowpedia.fandom.com/wiki/World_of_Warcraft_API)
