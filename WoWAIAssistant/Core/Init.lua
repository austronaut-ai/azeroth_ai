-- Core initialization module
-- Sets up the addon namespace and shared utilities

WoWAIAssistant = WoWAIAssistant or {}
local addon = WoWAIAssistant

-- Addon metadata
addon.version = "1.0.0"
addon.name = "WoWAIAssistant"

-- Shared state
addon.db = nil
addon.initialized = false

-- Utility functions
function addon:Debug(message)
    if self.db and self.db.debug then
        print("|cFF00FF00[WoW AI Assistant]|r " .. tostring(message))
    end
end

function addon:Print(message)
    print("|cFF00FF00[WoW AI Assistant]|r " .. tostring(message))
end

function addon:Error(message)
    print("|cFFFF0000[WoW AI Assistant Error]|r " .. tostring(message))
end

-- String utility: trim whitespace from both ends
function addon:Trim(str)
    if not str then
        return ""
    end
    return str:match("^%s*(.-)%s*$")
end

-- Add trim method to string metatable for convenience
if not string.trim then
    string.trim = function(str)
        if not str then
            return ""
        end
        return str:match("^%s*(.-)%s*$")
    end
end
