-- APIRequest model
-- Represents a request to the AI service

local addon = WoWAIAssistant

addon.APIRequest = {}
addon.APIRequest.__index = addon.APIRequest

function addon.APIRequest:New(message, playerData, callback)
    local instance = {
        id = tostring(time()) .. math.random(1000, 9999),
        message = message,
        playerData = playerData,
        timestamp = time(),
        callback = callback,
        retryCount = 0
    }
    setmetatable(instance, self)
    return instance
end
