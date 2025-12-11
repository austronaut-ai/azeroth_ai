-- ChatMessage model
-- Represents a message in the chat history

local addon = WoWAIAssistant

addon.ChatMessage = {}
addon.ChatMessage.__index = addon.ChatMessage

function addon.ChatMessage:New(sender, content)
    local instance = {
        sender = sender,
        content = content,
        timestamp = time(),
        id = tostring(time()) .. math.random(1000, 9999)
    }
    setmetatable(instance, self)
    return instance
end
