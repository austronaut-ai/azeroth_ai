-- AddonSettings model
-- Manages addon configuration and preferences

local addon = WoWAIAssistant

addon.AddonSettings = {}
addon.AddonSettings.__index = addon.AddonSettings

-- Default settings
local defaults = {
    apiEndpoint = "https://api.example.com/ai",
    apiKey = "",
    windowPosition = {x = 100, y = 100},
    windowSize = {width = 400, height = 500},
    fontSize = 12,
    colorScheme = "default",
    maxHistoryMessages = 100,
    requestTimeout = 30,
    debug = false
}

function addon.AddonSettings:New()
    local instance = {}
    for k, v in pairs(defaults) do
        if type(v) == "table" then
            instance[k] = {}
            for k2, v2 in pairs(v) do
                instance[k][k2] = v2
            end
        else
            instance[k] = v
        end
    end
    setmetatable(instance, self)
    return instance
end

function addon.AddonSettings:GetDefaults()
    return defaults
end

-- Get a setting value
function addon.AddonSettings:GetSetting(key)
    if self[key] ~= nil then
        return self[key]
    end
    return defaults[key]
end

-- Set a setting value
function addon.AddonSettings:SetSetting(key, value)
    if defaults[key] == nil then
        addon:Error("Unknown setting: " .. tostring(key))
        return false
    end
    
    -- Deep copy tables to avoid reference issues
    if type(value) == "table" then
        self[key] = {}
        for k, v in pairs(value) do
            self[key][k] = v
        end
    else
        self[key] = value
    end
    
    return true
end

-- Save settings to WoW saved variables
function addon.AddonSettings:SaveSettings()
    if not addon.db then
        addon:Error("Database not initialized")
        return false
    end
    
    -- Save all settings to the database
    addon.db.settings = {}
    for key, _ in pairs(defaults) do
        if type(self[key]) == "table" then
            addon.db.settings[key] = {}
            for k, v in pairs(self[key]) do
                addon.db.settings[key][k] = v
            end
        else
            addon.db.settings[key] = self[key]
        end
    end
    
    return true
end

-- Load settings from WoW saved variables
function addon.AddonSettings:LoadSettings()
    if not addon.db then
        addon:Error("Database not initialized")
        return false
    end
    
    -- Load settings from database if they exist
    if addon.db.settings then
        for key, value in pairs(addon.db.settings) do
            if defaults[key] ~= nil then
                if type(value) == "table" then
                    self[key] = {}
                    for k, v in pairs(value) do
                        self[key][k] = v
                    end
                else
                    self[key] = value
                end
            end
        end
    end
    
    return true
end

-- Reset all settings to default values
function addon.AddonSettings:ResetToDefaults()
    for key, value in pairs(defaults) do
        if type(value) == "table" then
            self[key] = {}
            for k, v in pairs(value) do
                self[key][k] = v
            end
        else
            self[key] = value
        end
    end
    
    return true
end
