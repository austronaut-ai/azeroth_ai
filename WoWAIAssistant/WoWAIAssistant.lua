-- Main addon initialization file
-- Handles addon loading and event registration

local addon = WoWAIAssistant

-- Event frame for handling WoW events
local eventFrame = CreateFrame("Frame")

-- Event handler function
local function OnEvent(self, event, ...)
    if event == "ADDON_LOADED" then
        local addonName = ...
        if addonName == "WoWAIAssistant" then
            addon:OnAddonLoaded()
        end
    elseif event == "PLAYER_LOGIN" then
        addon:OnPlayerLogin()
    elseif event == "PLAYER_LOGOUT" then
        addon:OnPlayerLogout()
    elseif event == "ACHIEVEMENT_EARNED" then
        addon:OnAchievementEarned(...)
    elseif event == "NEW_MOUNT_ADDED" then
        addon:OnNewMountAdded(...)
    elseif event == "NEW_PET_ADDED" then
        addon:OnNewPetAdded(...)
    elseif event == "NEW_TOY_ADDED" then
        addon:OnNewToyAdded(...)
    end
end

-- Register events
eventFrame:RegisterEvent("ADDON_LOADED")
eventFrame:RegisterEvent("PLAYER_LOGIN")
eventFrame:RegisterEvent("PLAYER_LOGOUT")
eventFrame:RegisterEvent("ACHIEVEMENT_EARNED")
eventFrame:RegisterEvent("NEW_MOUNT_ADDED")
eventFrame:RegisterEvent("NEW_PET_ADDED")
eventFrame:RegisterEvent("NEW_TOY_ADDED")
eventFrame:SetScript("OnEvent", OnEvent)

-- Addon loaded callback
function addon:OnAddonLoaded()
    -- Initialize saved variables
    if not WoWAIAssistantDB then
        WoWAIAssistantDB = {}
    end
    self.db = WoWAIAssistantDB
    
    -- Initialize settings
    self.settings = self.AddonSettings:New()
    self.settings:LoadSettings()
    
    self:Debug("Addon loaded")
end

-- Player login callback
function addon:OnPlayerLogin()
    if self.Controller then
        self.Controller:Initialize()
        self.initialized = true
        self:Print("AI Assistant ready! Type /wowai to open the chat window.")
    end
end

-- Player logout callback
function addon:OnPlayerLogout()
    self:Debug("Saving data on logout")
    
    -- Save settings on logout
    if self.settings then
        self.settings:SaveSettings()
    end
end

-- Achievement earned callback - invalidate achievement cache
function addon:OnAchievementEarned(achievementId)
    self:Debug("Achievement earned: " .. tostring(achievementId))
    
    -- Invalidate achievement cache
    if self.AchievementCollector then
        self.AchievementCollector:UpdateCache()
    end
end

-- New mount added callback - invalidate collection cache
function addon:OnNewMountAdded(mountId)
    self:Debug("New mount added: " .. tostring(mountId))
    
    -- Invalidate collection cache
    if self.CollectionCollector then
        self.CollectionCollector:UpdateCache()
    end
end

-- New pet added callback - invalidate collection cache
function addon:OnNewPetAdded(petId)
    self:Debug("New pet added: " .. tostring(petId))
    
    -- Invalidate collection cache
    if self.CollectionCollector then
        self.CollectionCollector:UpdateCache()
    end
end

-- New toy added callback - invalidate collection cache
function addon:OnNewToyAdded(toyId)
    self:Debug("New toy added: " .. tostring(toyId))
    
    -- Invalidate collection cache
    if self.CollectionCollector then
        self.CollectionCollector:UpdateCache()
    end
end

-- Slash command registration
SLASH_WOWAI1 = "/wowai"
SLASH_WOWAI2 = "/aiassistant"
SlashCmdList["WOWAI"] = function(msg)
    if addon.Controller then
        addon.Controller:HandleSlashCommand(msg)
    else
        addon:Error("Addon not fully loaded yet")
    end
end

-- Settings slash command
SLASH_WOWAISETTINGS1 = "/wowaisettings"
SLASH_WOWAISETTINGS2 = "/aiassistantsettings"
SlashCmdList["WOWAISETTINGS"] = function(msg)
    if addon.Controller then
        addon.Controller:HandleSlashCommand("settings")
    else
        addon:Error("Addon not fully loaded yet")
    end
end
