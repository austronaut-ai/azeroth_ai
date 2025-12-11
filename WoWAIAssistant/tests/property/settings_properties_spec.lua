-- Property-based tests for settings system
local TestHelper = require("tests.test_helper")

describe("Settings Properties", function()
    before_each(function()
        TestHelper.SetupWoWMocks()
        dofile("Core/Init.lua")
        dofile("Models/AddonSettings.lua")
    end)
    
    it("Property 16: Settings persistence round-trip", function()
        -- Feature: wow-ai-assistant, Property 16: Settings persistence round-trip
        -- Validates: Requirements 9.2, 9.3, 9.4
        
        TestHelper.PropertyTest(function(iteration)
            -- Create a new settings instance
            local settings = WoWAIAssistant.AddonSettings:New()
            
            -- Generate random setting values
            local testApiEndpoint = "https://test" .. iteration .. ".example.com/api"
            local testApiKey = TestHelper.GenerateRandomString(10, 50)
            local testFontSize = TestHelper.GenerateRandomNumber(8, 24)
            local testMaxHistory = TestHelper.GenerateRandomNumber(50, 500)
            local testTimeout = TestHelper.GenerateRandomNumber(10, 120)
            local testDebug = TestHelper.GenerateRandomBoolean()
            local testWindowPos = {x = TestHelper.GenerateRandomNumber(0, 1000), y = TestHelper.GenerateRandomNumber(0, 1000)}
            local testWindowSize = {width = TestHelper.GenerateRandomNumber(300, 800), height = TestHelper.GenerateRandomNumber(400, 900)}
            
            -- Set the random values
            settings:SetSetting("apiEndpoint", testApiEndpoint)
            settings:SetSetting("apiKey", testApiKey)
            settings:SetSetting("fontSize", testFontSize)
            settings:SetSetting("maxHistoryMessages", testMaxHistory)
            settings:SetSetting("requestTimeout", testTimeout)
            settings:SetSetting("debug", testDebug)
            settings:SetSetting("windowPosition", testWindowPos)
            settings:SetSetting("windowSize", testWindowSize)
            
            -- Save settings
            settings:SaveSettings()
            
            -- Create a new settings instance and load
            local loadedSettings = WoWAIAssistant.AddonSettings:New()
            loadedSettings:LoadSettings()
            
            -- Verify all values match (round-trip property)
            assert.are.equal(testApiEndpoint, loadedSettings:GetSetting("apiEndpoint"))
            assert.are.equal(testApiKey, loadedSettings:GetSetting("apiKey"))
            assert.are.equal(testFontSize, loadedSettings:GetSetting("fontSize"))
            assert.are.equal(testMaxHistory, loadedSettings:GetSetting("maxHistoryMessages"))
            assert.are.equal(testTimeout, loadedSettings:GetSetting("requestTimeout"))
            assert.are.equal(testDebug, loadedSettings:GetSetting("debug"))
            assert.are.equal(testWindowPos.x, loadedSettings:GetSetting("windowPosition").x)
            assert.are.equal(testWindowPos.y, loadedSettings:GetSetting("windowPosition").y)
            assert.are.equal(testWindowSize.width, loadedSettings:GetSetting("windowSize").width)
            assert.are.equal(testWindowSize.height, loadedSettings:GetSetting("windowSize").height)
        end, 100)
    end)
    
    it("Property 17: Settings reset to defaults", function()
        -- Feature: wow-ai-assistant, Property 17: Settings reset to defaults
        -- Validates: Requirements 9.5
        
        TestHelper.PropertyTest(function(iteration)
            -- Create a new settings instance
            local settings = WoWAIAssistant.AddonSettings:New()
            
            -- Get default values for comparison
            local defaults = settings:GetDefaults()
            
            -- Modify all settings with random values
            settings:SetSetting("apiEndpoint", "https://modified" .. iteration .. ".com")
            settings:SetSetting("apiKey", TestHelper.GenerateRandomString(20, 40))
            settings:SetSetting("fontSize", TestHelper.GenerateRandomNumber(8, 24))
            settings:SetSetting("maxHistoryMessages", TestHelper.GenerateRandomNumber(50, 500))
            settings:SetSetting("requestTimeout", TestHelper.GenerateRandomNumber(10, 120))
            settings:SetSetting("debug", not defaults.debug)
            settings:SetSetting("windowPosition", {x = TestHelper.GenerateRandomNumber(200, 800), y = TestHelper.GenerateRandomNumber(200, 800)})
            settings:SetSetting("windowSize", {width = TestHelper.GenerateRandomNumber(500, 1000), height = TestHelper.GenerateRandomNumber(600, 1000)})
            settings:SetSetting("colorScheme", "modified_scheme_" .. iteration)
            
            -- Reset to defaults
            settings:ResetToDefaults()
            
            -- Verify all values match defaults
            assert.are.equal(defaults.apiEndpoint, settings:GetSetting("apiEndpoint"))
            assert.are.equal(defaults.apiKey, settings:GetSetting("apiKey"))
            assert.are.equal(defaults.fontSize, settings:GetSetting("fontSize"))
            assert.are.equal(defaults.maxHistoryMessages, settings:GetSetting("maxHistoryMessages"))
            assert.are.equal(defaults.requestTimeout, settings:GetSetting("requestTimeout"))
            assert.are.equal(defaults.debug, settings:GetSetting("debug"))
            assert.are.equal(defaults.colorScheme, settings:GetSetting("colorScheme"))
            assert.are.equal(defaults.windowPosition.x, settings:GetSetting("windowPosition").x)
            assert.are.equal(defaults.windowPosition.y, settings:GetSetting("windowPosition").y)
            assert.are.equal(defaults.windowSize.width, settings:GetSetting("windowSize").width)
            assert.are.equal(defaults.windowSize.height, settings:GetSetting("windowSize").height)
        end, 100)
    end)
end)
