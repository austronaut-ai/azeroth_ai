-- Unit tests for API error scenarios
local TestHelper = require("tests.test_helper")

describe("API Error Scenarios", function()
    local addon
    
    before_each(function()
        TestHelper.SetupWoWMocks()
        
        -- Load addon modules
        dofile("Core/Init.lua")
        dofile("Models/APIRequest.lua")
        dofile("Models/PlayerData.lua")
        dofile("Communication/APIClient.lua")
        
        addon = WoWAIAssistant
    end)
    
    describe("Network Connectivity Loss", function()
        -- Requirements: 10.2
        it("should handle connection refused error", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            -- Mock connection refused
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    isNetworkError = true,
                    error = "Connection refused"
                }
            end
            
            local callbackCalled = false
            local errorMessage = nil
            
            client:SendQuery("test message", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
                errorMessage = error
            end)
            
            assert.is_true(callbackCalled, "Callback should be called")
            assert.is_not_nil(errorMessage, "Error message should be provided")
            assert.is_true(
                errorMessage:find("connection", 1, true) or errorMessage:find("reach", 1, true),
                "Error should mention connection issue"
            )
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should handle DNS resolution failure", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            -- Mock DNS failure
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    isNetworkError = true,
                    error = "Could not resolve host"
                }
            end
            
            local callbackCalled = false
            local errorMessage = nil
            
            client:SendQuery("test message", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
                errorMessage = error
            end)
            
            assert.is_true(callbackCalled, "Callback should be called")
            assert.is_not_nil(errorMessage, "Error message should be provided")
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should handle network timeout", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            -- Mock timeout
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    isNetworkError = true,
                    error = "Request timeout"
                }
            end
            
            local callbackCalled = false
            local errorMessage = nil
            
            client:SendQuery("test message", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
                errorMessage = error
            end)
            
            assert.is_true(callbackCalled, "Callback should be called")
            assert.is_not_nil(errorMessage, "Error message should be provided")
            
            _G.MockHTTPRequest = nil
        end)
    end)
    
    describe("Invalid API Response Handling", function()
        -- Requirements: 10.4
        it("should handle malformed JSON response", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            -- Mock malformed response
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    error = "Invalid JSON: unexpected token at position 5"
                }
            end
            
            local callbackCalled = false
            local errorMessage = nil
            
            client:SendQuery("test message", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
                errorMessage = error
            end)
            
            assert.is_true(callbackCalled, "Callback should be called")
            assert.is_not_nil(errorMessage, "Error message should be provided")
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should handle empty response", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            -- Mock empty response
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return true, {}
            end
            
            local callbackCalled = false
            
            client:SendQuery("test message", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
            end)
            
            assert.is_true(callbackCalled, "Callback should be called")
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should handle response with missing required fields", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            -- Mock incomplete response
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return true, {
                    -- Missing 'message' field
                    success = true
                }
            end
            
            local callbackCalled = false
            
            client:SendQuery("test message", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
            end)
            
            assert.is_true(callbackCalled, "Callback should be called")
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should handle unexpected response structure", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            -- Mock unexpected structure
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return true, "This is a string, not a table"
            end
            
            local callbackCalled = false
            
            client:SendQuery("test message", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
            end)
            
            assert.is_true(callbackCalled, "Callback should be called")
            
            _G.MockHTTPRequest = nil
        end)
    end)
    
    describe("HTTP Error Code Handling", function()
        it("should provide user-friendly message for 400 Bad Request", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    statusCode = 400,
                    body = "Bad request"
                }
            end
            
            local errorMessage = nil
            client:SendQuery("test", addon.PlayerData:New(), function(success, error, response)
                errorMessage = error
            end)
            
            assert.is_not_nil(errorMessage)
            assert.is_true(errorMessage:find("Invalid request", 1, true) ~= nil)
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should provide user-friendly message for 401 Unauthorized", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    statusCode = 401,
                    body = "Unauthorized"
                }
            end
            
            local errorMessage = nil
            client:SendQuery("test", addon.PlayerData:New(), function(success, error, response)
                errorMessage = error
            end)
            
            assert.is_not_nil(errorMessage)
            assert.is_true(errorMessage:find("Authentication failed", 1, true) ~= nil)
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should provide user-friendly message for 429 Rate Limited", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    statusCode = 429,
                    body = "Too many requests"
                }
            end
            
            local errorMessage = nil
            client:SendQuery("test", addon.PlayerData:New(), function(success, error, response)
                errorMessage = error
            end)
            
            assert.is_not_nil(errorMessage)
            assert.is_true(errorMessage:find("Too many requests", 1, true) ~= nil)
            
            _G.MockHTTPRequest = nil
        end)
        
        it("should provide user-friendly message for 500 Server Error", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            client:SetAPIKey("test-key-123")
            
            _G.MockHTTPRequest = function(url, payload, key, timeout)
                return false, {
                    statusCode = 500,
                    body = "Internal server error"
                }
            end
            
            local errorMessage = nil
            client:SendQuery("test", addon.PlayerData:New(), function(success, error, response)
                errorMessage = error
            end)
            
            assert.is_not_nil(errorMessage)
            assert.is_true(errorMessage:find("AI service encountered an error", 1, true) ~= nil)
            
            _G.MockHTTPRequest = nil
        end)
    end)
    
    describe("Configuration Errors", function()
        it("should fail gracefully when endpoint is not configured", function()
            local client = addon.APIClient:New()
            -- Don't set endpoint
            client:SetAPIKey("test-key-123")
            
            local callbackCalled = false
            local errorMessage = nil
            
            client:SendQuery("test", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
                errorMessage = error
            end)
            
            assert.is_true(callbackCalled)
            assert.is_not_nil(errorMessage)
            assert.is_true(errorMessage:find("endpoint", 1, true) ~= nil)
        end)
        
        it("should fail gracefully when API key is not configured", function()
            local client = addon.APIClient:New()
            client:SetEndpoint("https://api.example.com/chat")
            -- Don't set API key
            
            local callbackCalled = false
            local errorMessage = nil
            
            client:SendQuery("test", addon.PlayerData:New(), function(success, error, response)
                callbackCalled = true
                errorMessage = error
            end)
            
            assert.is_true(callbackCalled)
            assert.is_not_nil(errorMessage)
            assert.is_true(errorMessage:find("API key", 1, true) ~= nil)
        end)
    end)
end)
