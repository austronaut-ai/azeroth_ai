# Quick Start Guide

Get the WoW AI Assistant up and running in 5 minutes.

## Prerequisites

- World of Warcraft (Retail version)
- An AI service endpoint (see options below)

## Step 1: Install the Addon (2 minutes)

1. **Download** the addon files
2. **Copy** the `WoWAIAssistant` folder to:
   - Windows: `C:\Program Files (x86)\World of Warcraft\_retail_\Interface\AddOns\`
   - Mac: `/Applications/World of Warcraft/_retail_/Interface/AddOns/`
3. **Launch** World of Warcraft
4. At character selection, click **AddOns** button and verify "WoW AI Assistant" is listed and checked

## Step 2: Set Up AI Service (3 minutes)

You need an AI service to power the assistant. Choose one:

### Option A: Use OpenAI (Easiest)

**Requirements:**
- OpenAI API key ($5-20/month depending on usage)
- Simple wrapper service (provided below)

**Quick Setup:**
1. Get API key from https://platform.openai.com/
2. Deploy this wrapper to a service like Vercel, Railway, or Heroku:

```javascript
// api/ai.js (Vercel serverless function)
import OpenAI from 'openai';

export default async function handler(req, res) {
  if (req.method !== 'POST') {
    return res.status(405).json({ error: 'Method not allowed' });
  }

  const openai = new OpenAI({ apiKey: process.env.OPENAI_API_KEY });
  const { message, playerData } = req.body;

  try {
    const completion = await openai.chat.completions.create({
      model: "gpt-3.5-turbo",
      messages: [
        {
          role: "system",
          content: `You are a World of Warcraft assistant helping ${playerData.characterName} on ${playerData.realm}. Provide helpful advice about achievements, collections, and game content.`
        },
        { role: "user", content: message }
      ]
    });

    res.json({
      success: true,
      message: completion.choices[0].message.content,
      error: null
    });
  } catch (error) {
    res.json({
      success: false,
      message: null,
      error: error.message
    });
  }
}
```

3. Deploy and get your HTTPS URL (e.g., `https://your-app.vercel.app/api/ai`)

### Option B: Use Local LLM (Free, but slower)

**Requirements:**
- Ollama installed locally
- 8GB+ RAM recommended

**Quick Setup:**
```bash
# Install Ollama
curl https://ollama.ai/install.sh | sh

# Download a model
ollama pull llama2

# Ollama runs on http://localhost:11434
# You'll need to create a simple HTTPS wrapper
```

### Option C: Use Existing Service

If you already have an AI service, just make sure it:
- Accepts POST requests with `message` and `playerData` fields
- Returns JSON with `success`, `message`, and `error` fields
- Uses HTTPS

## Step 3: Configure Addon (1 minute)

1. **Log in** to World of Warcraft
2. **Open settings**: Type `/wowai settings` in chat
3. **Enter API Endpoint**: Your HTTPS URL from Step 2
   - Example: `https://your-app.vercel.app/api/ai`
4. **Enter API Key**: If your service requires one
   - For OpenAI wrapper: Set an auth key in your wrapper
   - For local Ollama: Leave blank
5. **Click Save** or close the settings panel

## Step 4: Test It! (30 seconds)

1. **Open chat**: Type `/wowai` in chat
2. **Send a message**: "Hello, what can you help me with?"
3. **Wait for response**: Should appear in 2-10 seconds

If you get a response, you're all set! 🎉

## Troubleshooting

### "Unable to reach AI service"
- ✅ Check your API endpoint URL is correct
- ✅ Make sure it starts with `https://`
- ✅ Test the URL in a browser or with curl
- ✅ Check your internet connection

### "Authentication failed"
- ✅ Verify your API key is correct
- ✅ Check for extra spaces
- ✅ Make sure your service is configured to accept the key

### No response after 30 seconds
- ✅ Increase timeout in settings to 60 seconds
- ✅ Check if your service is running
- ✅ Look for error messages in the chat window

### Addon not showing up
- ✅ Verify folder is in correct AddOns directory
- ✅ Folder should be named exactly `WoWAIAssistant`
- ✅ Type `/reload` to reload UI
- ✅ Check AddOns list at character selection

## Next Steps

Now that it's working:

1. **Ask questions** about your achievements and collections
2. **Customize settings** - adjust window size, font, colors
3. **Read the full guide** - See [API_SETUP_GUIDE.md](API_SETUP_GUIDE.md) for advanced setup

## Example Questions to Try

- "What achievements should I work on next?"
- "Which mounts am I missing that are easy to get?"
- "Tell me about the Shadowlands storyline"
- "How do I unlock flying in Dragonflight?"
- "What's the best way to farm gold?"
- "Recommend some pets for pet battles"

## Cost Estimates

### OpenAI Option
- **Setup**: Free (Vercel/Railway free tier)
- **Usage**: ~$0.002 per message with GPT-3.5-turbo
- **Monthly**: $5-20 depending on usage (100-1000 messages)

### Local LLM Option
- **Setup**: Free
- **Usage**: Free (uses your computer)
- **Hardware**: Needs decent CPU/GPU, 8GB+ RAM

## Getting Help

- Check [README.md](README.md) for full documentation
- See [API_SETUP_GUIDE.md](API_SETUP_GUIDE.md) for detailed API setup
- Review error messages in the chat window
- Test your API endpoint with curl before configuring addon

## Security Reminder

⚠️ **Never share your API keys!**
- Don't post them in chat
- Don't commit them to git
- Don't share screenshots with keys visible
- Rotate keys if accidentally exposed
