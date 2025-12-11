-- Unit tests for data models
local TestHelper = require("tests.test_helper")

describe("Data Models", function()
    before_each(function()
        TestHelper.SetupWoWMocks()
        -- Load addon files
        dofile("Core/Init.lua")
        dofile("Models/PlayerData.lua")
        dofile("Models/ChatMessage.lua")
        dofile("Models/APIRequest.lua")
        dofile("Models/AddonSettings.lua")
    end)
    
    describe("PlayerData", function()
        it("should create a new PlayerData instance", function()
            local playerData = WoWAIAssistant.PlayerData:New()
            assert.is_not_nil(playerData)
            assert.is_table(playerData.achievements)
            assert.is_table(playerData.collections)
        end)
    end)
    
    describe("ChatMessage", function()
        it("should create a new ChatMessage instance", function()
            local message = WoWAIAssistant.ChatMessage:New("player", "Hello")
            assert.is_not_nil(message)
            assert.equals("player", message.sender)
            assert.equals("Hello", message.content)
            assert.is_not_nil(message.timestamp)
            assert.is_not_nil(message.id)
        end)
    end)
    
    describe("APIRequest", function()
        it("should create a new APIRequest instance", function()
            local playerData = WoWAIAssistant.PlayerData:New()
            local callback = function() end
            local request = WoWAIAssistant.APIRequest:New("test message", playerData, callback)
            assert.is_not_nil(request)
            assert.equals("test message", request.message)
            assert.equals(0, request.retryCount)
        end)
    end)
    
    describe("AddonSettings", function()
        it("should create settings with defaults", function()
            local settings = WoWAIAssistant.AddonSettings:New()
            assert.is_not_nil(settings)
            assert.is_not_nil(settings.apiEndpoint)
            assert.is_table(settings.windowPosition)
            assert.is_number(settings.fontSize)
        end)
        
        it("should save settings to database", function()
            -- Initialize database
            WoWAIAssistant.db = {}
            
            local settings = WoWAIAssistant.AddonSettings:New()
            settings:SetSetting("fontSize", 16)
            settings:SetSetting("colorScheme", "dark")
            
            local success = settings:SaveSettings()
            assert.is_true(success)
            assert.is_not_nil(WoWAIAssistant.db.settings)
            assert.equals(16, WoWAIAssistant.db.settings.fontSize)
            assert.equals("dark", WoWAIAssistant.db.settings.colorScheme)
        end)
        
        it("should load settings from database", function()
            -- Initialize database with saved settings
            WoWAIAssistant.db = {
                settings = {
                    fontSize = 18,
                    colorScheme = "light",
                    windowPosition = {x = 200, y = 300}
                }
            }
            
            local settings = WoWAIAssistant.AddonSettings:New()
            local success = settings:LoadSettings()
            
            assert.is_true(success)
            assert.equals(18, settings:GetSetting("fontSize"))
            assert.equals("light", settings:GetSetting("colorScheme"))
            assert.equals(200, settings.windowPosition.x)
            assert.equals(300, settings.windowPosition.y)
        end)
        
        it("should handle missing database gracefully", function()
            WoWAIAssistant.db = nil
            
            local settings = WoWAIAssistant.AddonSettings:New()
            local success = settings:SaveSettings()
            assert.is_false(success)
            
            success = settings:LoadSettings()
            assert.is_false(success)
        end)
        
        it("should preserve table values when saving", function()
            WoWAIAssistant.db = {}
            
            local settings = WoWAIAssistant.AddonSettings:New()
            settings:SetSetting("windowPosition", {x = 500, y = 600})
            settings:SaveSettings()
            
            assert.equals(500, WoWAIAssistant.db.settings.windowPosition.x)
            assert.equals(600, WoWAIAssistant.db.settings.windowPosition.y)
        end)
    end)
end)
