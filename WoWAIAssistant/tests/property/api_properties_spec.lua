-- Property-based tests for API communication
-- Tests universal properties of the APIClient module

local TestHelper = require("tests.test_helper")

describe("APIClient Properties", function()
    local addon
    
    before_each(function()
        TestHelper.SetupWoWMocks()
        
        -- Load addon modules
        require("Core.Init")
        require("Models.APIRequest")
        require("Models.PlayerData")
        require("Communication.APIClient")
        
        addon = WoWAIAssistant
    end)
    
    -- Feature: wow-ai-assistant, Property 12: HTTPS protocol enforcement
    -- Validates: Requirements 8.1
    describe("Property 12: HTTPS protocol enforcement", function()
        it("should enforce HTTPS for all API endpoints", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Generate various URL patterns
                local protocols = {"http://", "ftp://", "ws://", ""}
                local domains = {"example.com", "api.test.com", "localhost", "192.168.1.1"}
                local paths = {"", "/api", "/v1/chat", "/endpoint"}
                
                local protocol = protocols[math.random(1, #protocols)]
                local domain = domains[math.random(1, #domains)]
                local path = paths[math.random(1, #paths)]
                
                local url = protocol .. domain .. path
                
                -- Try to set non-HTTPS endpoint
                local result = client:SetEndpoint(url)
                
                -- Property: Only HTTPS URLs should be accepted
                if url:match("^https://") then
                    assert.is_true(result, "HTTPS URL should be accepted: " .. url)
                    assert.equals(url, client.endpoint)
                else
                    assert.is_false(result, "Non-HTTPS URL should be rejected: " .. url)
                    assert.equals("", client.endpoint)
                end
            end, 100)
        end)
        
        it("should accept valid HTTPS URLs", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Generate valid HTTPS URLs
                local domains = {"example.com", "api.openai.com", "test-api.example.org", "api123.test.net"}
                local paths = {"", "/", "/api", "/v1/chat", "/endpoint/query"}
                
                local domain = domains[math.random(1, #domains)]
                local path = paths[math.random(1, #paths)]
                local url = "https://" .. domain .. path
                
                local result = client:SetEndpoint(url)
                
                -- Property: All valid HTTPS URLs should be accepted
                assert.is_true(result, "Valid HTTPS URL should be accepted: " .. url)
                assert.equals(url, client.endpoint)
            end, 100)
        end)
    end)
    
    -- Feature: wow-ai-assistant, Property 13: API credential transmission
    -- Validates: Requirements 8.2
    describe("Property 13: API credential transmission", function()
        it("should include API key in all authenticated requests", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up valid endpoint and API key
                local endpoint = "https://api.example.com/chat"
                local apiKey = TestHelper.GenerateRandomString(20, 50)
                
                client:SetEndpoint(endpoint)
                client:SetAPIKey(apiKey)
                
                -- Mock HTTP request to capture the API key
                local capturedApiKey = nil
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    capturedApiKey = key
                    return true, {success = true, message = "Test response"}
                end
                
                -- Generate random message and player data
                local message = TestHelper.GenerateRandomString(10, 100)
                local playerData = addon.PlayerData:New()
                playerData.characterName = TestHelper.GenerateRandomString(5, 12)
                playerData.realm = TestHelper.GenerateRandomString(5, 15)
                
                -- Send query
                client:SendQuery(message, playerData, function() end)
                
                -- Property: API key should be transmitted with the request
                assert.equals(apiKey, capturedApiKey, "API key should be included in request")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should not send requests without API key configured", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set endpoint but not API key
                client:SetEndpoint("https://api.example.com/chat")
                
                -- Generate random message and player data
                local message = TestHelper.GenerateRandomString(10, 100)
                local playerData = addon.PlayerData:New()
                
                local callbackCalled = false
                local callbackSuccess = nil
                local callbackError = nil
                
                -- Send query
                client:SendQuery(message, playerData, function(success, error, response)
                    callbackCalled = true
                    callbackSuccess = success
                    callbackError = error
                end)
                
                -- Property: Request should fail when API key is not configured
                assert.is_true(callbackCalled, "Callback should be called")
                assert.is_false(callbackSuccess, "Request should fail without API key")
                assert.is_not_nil(callbackError, "Error message should be provided")
            end, 100)
        end)
    end)
    
    -- Feature: wow-ai-assistant, Property 7: Player data inclusion in requests
    -- Validates: Requirements 3.1, 4.1
    describe("Property 7: Player data inclusion in requests", function()
        it("should include both achievement and collection data in all requests", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Generate random player data with achievements and collections
                local playerData = addon.PlayerData:New()
                playerData.characterName = TestHelper.GenerateRandomString(5, 12)
                playerData.realm = TestHelper.GenerateRandomString(5, 15)
                
                -- Add random achievements
                local numAchievements = math.random(0, 20)
                for i = 1, numAchievements do
                    local achId = math.random(1, 10000)
                    playerData.achievements[achId] = {
                        id = achId,
                        completed = TestHelper.GenerateRandomBoolean(),
                        completedDate = TestHelper.GenerateRandomNumber(1000000, 2000000)
                    }
                end
                
                -- Add random collections
                local numMounts = math.random(0, 50)
                for i = 1, numMounts do
                    local mountId = math.random(1, 1000)
                    playerData.collections.mounts[mountId] = {
                        id = mountId,
                        collected = TestHelper.GenerateRandomBoolean(),
                        name = TestHelper.GenerateRandomString(5, 20)
                    }
                end
                
                local numPets = math.random(0, 50)
                for i = 1, numPets do
                    local petId = math.random(1, 1000)
                    playerData.collections.pets[petId] = {
                        id = petId,
                        collected = TestHelper.GenerateRandomBoolean(),
                        name = TestHelper.GenerateRandomString(5, 20)
                    }
                end
                
                local numToys = math.random(0, 30)
                for i = 1, numToys do
                    local toyId = math.random(1, 1000)
                    playerData.collections.toys[toyId] = {
                        id = toyId,
                        collected = TestHelper.GenerateRandomBoolean()
                    }
                end
                
                playerData.collections.transmog.appearances = TestHelper.GenerateRandomNumber(0, 5000)
                playerData.collections.transmog.sources = TestHelper.GenerateRandomNumber(0, 3000)
                
                -- Mock HTTP request to capture payload
                local capturedPayload = nil
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    capturedPayload = payload
                    return true, {success = true, message = "Test response"}
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 100)
                client:SendQuery(message, playerData, function() end)
                
                -- Property: Request payload should include player data
                assert.is_not_nil(capturedPayload, "Payload should be captured")
                assert.is_not_nil(capturedPayload.playerData, "Player data should be in payload")
                
                -- Deserialize and verify structure
                local deserializedData = addon.PlayerData:Deserialize(capturedPayload.playerData)
                
                -- Verify character info is present
                assert.equals(playerData.characterName, deserializedData.characterName)
                assert.equals(playerData.realm, deserializedData.realm)
                
                -- Verify achievements structure exists
                assert.is_not_nil(deserializedData.achievements, "Achievements should be present")
                
                -- Verify collections structure exists with all categories
                assert.is_not_nil(deserializedData.collections, "Collections should be present")
                assert.is_not_nil(deserializedData.collections.mounts, "Mounts should be present")
                assert.is_not_nil(deserializedData.collections.pets, "Pets should be present")
                assert.is_not_nil(deserializedData.collections.toys, "Toys should be present")
                assert.is_not_nil(deserializedData.collections.transmog, "Transmog should be present")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
    end)
    
    -- Feature: wow-ai-assistant, Property 14: Error message sanitization
    -- Validates: Requirements 8.3
    describe("Property 14: Error message sanitization", function()
        it("should sanitize API keys from error messages", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                local apiKey = TestHelper.GenerateRandomString(20, 40)
                client:SetAPIKey(apiKey)
                
                -- Mock HTTP request to return error with API key
                local errorPatterns = {
                    "Error: api_key=" .. apiKey .. " is invalid",
                    "Failed with apikey: " .. apiKey,
                    "Authentication error, key=" .. apiKey,
                    "API key " .. apiKey .. " not found"
                }
                
                local errorMessage = errorPatterns[math.random(1, #errorPatterns)]
                
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    return false, {
                        error = errorMessage,
                        isNetworkError = false
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local capturedError = nil
                client:SendQuery(message, playerData, function(success, error, response)
                    capturedError = error
                end)
                
                -- Property: Error message should not contain the actual API key
                assert.is_not_nil(capturedError, "Error should be captured")
                assert.is_false(capturedError:find(apiKey, 1, true), "Error should not contain API key: " .. capturedError)
                assert.is_true(capturedError:find("***", 1, true) or not capturedError:find("key", 1, true), "Error should be sanitized")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should sanitize URLs with credentials from error messages", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Mock HTTP request to return error with URL containing credentials
                local username = TestHelper.GenerateRandomString(5, 10)
                local password = TestHelper.GenerateRandomString(10, 20)
                local errorMessage = "Failed to connect to https://" .. username .. ":" .. password .. "@api.example.com/endpoint"
                
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    return false, {
                        error = errorMessage,
                        isNetworkError = false
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local capturedError = nil
                client:SendQuery(message, playerData, function(success, error, response)
                    capturedError = error
                end)
                
                -- Property: Error message should not contain credentials
                assert.is_not_nil(capturedError, "Error should be captured")
                assert.is_false(capturedError:find(username, 1, true), "Error should not contain username")
                assert.is_false(capturedError:find(password, 1, true), "Error should not contain password")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should sanitize stack traces from error messages", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Mock HTTP request to return error with stack trace
                local errorMessage = "Request failed\nstack traceback:\n\tfile.lua:123: in function 'doSomething'\n\tfile.lua:456: in main chunk"
                
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    return false, {
                        error = errorMessage,
                        isNetworkError = false
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local capturedError = nil
                client:SendQuery(message, playerData, function(success, error, response)
                    capturedError = error
                end)
                
                -- Property: Error message should not contain stack traces
                assert.is_not_nil(capturedError, "Error should be captured")
                assert.is_false(capturedError:find("stack traceback", 1, true), "Error should not contain stack trace")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
    end)
    
    -- Feature: wow-ai-assistant, Property 15: Service unavailability handling
    -- Validates: Requirements 8.4
    describe("Property 15: Service unavailability handling", function()
        it("should retry on network errors with exponential backoff", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Track retry attempts
                local attemptCount = 0
                local maxRetries = 3
                
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    attemptCount = attemptCount + 1
                    
                    -- Fail with network error
                    return false, {
                        isNetworkError = true,
                        error = "Connection refused"
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local callbackCalled = false
                local callbackSuccess = nil
                
                client:SendQuery(message, playerData, function(success, error, response)
                    callbackCalled = true
                    callbackSuccess = success
                end)
                
                -- Property: Should retry up to MAX_RETRIES times on network errors
                assert.is_true(callbackCalled, "Callback should be called")
                assert.is_false(callbackSuccess, "Request should ultimately fail")
                assert.equals(maxRetries + 1, attemptCount, "Should attempt initial request + " .. maxRetries .. " retries")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should retry on 5xx server errors", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Track retry attempts
                local attemptCount = 0
                local maxRetries = 3
                
                -- Random 5xx error code
                local errorCodes = {500, 502, 503, 504}
                local statusCode = errorCodes[math.random(1, #errorCodes)]
                
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    attemptCount = attemptCount + 1
                    
                    -- Fail with server error
                    return false, {
                        statusCode = statusCode,
                        body = "Internal server error"
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local callbackCalled = false
                local callbackSuccess = nil
                
                client:SendQuery(message, playerData, function(success, error, response)
                    callbackCalled = true
                    callbackSuccess = success
                end)
                
                -- Property: Should retry up to MAX_RETRIES times on 5xx errors
                assert.is_true(callbackCalled, "Callback should be called")
                assert.is_false(callbackSuccess, "Request should ultimately fail")
                assert.equals(maxRetries + 1, attemptCount, "Should attempt initial request + " .. maxRetries .. " retries")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should not retry on client errors (4xx)", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Track retry attempts
                local attemptCount = 0
                
                -- Random 4xx error code
                local errorCodes = {400, 401, 403, 404, 429}
                local statusCode = errorCodes[math.random(1, #errorCodes)]
                
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    attemptCount = attemptCount + 1
                    
                    -- Fail with client error
                    return false, {
                        statusCode = statusCode,
                        body = "Client error"
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local callbackCalled = false
                local callbackSuccess = nil
                
                client:SendQuery(message, playerData, function(success, error, response)
                    callbackCalled = true
                    callbackSuccess = success
                end)
                
                -- Property: Should NOT retry on 4xx errors (client errors)
                assert.is_true(callbackCalled, "Callback should be called")
                assert.is_false(callbackSuccess, "Request should fail")
                assert.equals(1, attemptCount, "Should only attempt once (no retries)")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should provide appropriate error message for service unavailability", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    -- Simulate network error
                    return false, {
                        isNetworkError = true,
                        error = "Connection timeout"
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local capturedError = nil
                client:SendQuery(message, playerData, function(success, error, response)
                    capturedError = error
                end)
                
                -- Property: Error message should inform user about connection issues
                assert.is_not_nil(capturedError, "Error should be provided")
                assert.is_true(
                    capturedError:find("connection", 1, true) or 
                    capturedError:find("reach", 1, true) or
                    capturedError:find("service", 1, true),
                    "Error should mention connection/service issue: " .. capturedError
                )
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
    end)
    
    -- Feature: wow-ai-assistant, Property 19: Request timeout handling
    -- Validates: Requirements 10.3
    describe("Property 19: Request timeout handling", function()
        it("should allow configuring timeout value", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Generate random timeout value
                local timeout = TestHelper.GenerateRandomNumber(5, 120)
                
                -- Set timeout
                local result = client:SetTimeout(timeout)
                
                -- Property: Valid timeout values should be accepted
                assert.is_true(result, "Valid timeout should be accepted")
                assert.equals(timeout, client:GetTimeout(), "Timeout should be set correctly")
            end, 100)
        end)
        
        it("should reject invalid timeout values", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Get initial timeout
                local initialTimeout = client:GetTimeout()
                
                -- Try invalid timeout values
                local invalidValues = {0, -1, -10, nil}
                local invalidValue = invalidValues[math.random(1, #invalidValues)]
                
                local result = client:SetTimeout(invalidValue)
                
                -- Property: Invalid timeout values should be rejected
                assert.is_false(result, "Invalid timeout should be rejected")
                assert.equals(initialTimeout, client:GetTimeout(), "Timeout should remain unchanged")
            end, 100)
        end)
        
        it("should pass timeout to HTTP request", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set random timeout
                local timeout = TestHelper.GenerateRandomNumber(10, 60)
                client:SetTimeout(timeout)
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Capture timeout passed to HTTP request
                local capturedTimeout = nil
                _G.MockHTTPRequest = function(url, payload, key, requestTimeout)
                    capturedTimeout = requestTimeout
                    return true, {success = true, message = "Test response"}
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                client:SendQuery(message, playerData, function() end)
                
                -- Property: Configured timeout should be passed to HTTP request
                assert.equals(timeout, capturedTimeout, "Timeout should be passed to HTTP request")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should handle timeout errors appropriately", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Mock timeout error
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    return false, {
                        isNetworkError = true,
                        error = "Request timeout"
                    }
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local callbackCalled = false
                local callbackSuccess = nil
                local capturedError = nil
                
                client:SendQuery(message, playerData, function(success, error, response)
                    callbackCalled = true
                    callbackSuccess = success
                    capturedError = error
                end)
                
                -- Property: Timeout should be handled as a network error with retries
                assert.is_true(callbackCalled, "Callback should be called")
                assert.is_false(callbackSuccess, "Request should fail on timeout")
                assert.is_not_nil(capturedError, "Error message should be provided")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
        
        it("should allow cancelling timed-out requests", function()
            TestHelper.PropertyTest(function()
                local client = addon.APIClient:New()
                
                -- Set up client
                client:SetEndpoint("https://api.example.com/chat")
                client:SetAPIKey(TestHelper.GenerateRandomString(20, 40))
                
                -- Mock slow request (simulated timeout scenario)
                _G.MockHTTPRequest = function(url, payload, key, timeout)
                    -- Don't return immediately - simulate pending request
                    return true, {success = true, message = "Delayed response"}
                end
                
                -- Send query
                local message = TestHelper.GenerateRandomString(10, 50)
                local playerData = addon.PlayerData:New()
                
                local requestId = client:SendQuery(message, playerData, function() end)
                
                -- Cancel the request
                local cancelResult = client:CancelRequest(requestId)
                
                -- Property: Should be able to cancel pending requests
                assert.is_not_nil(requestId, "Request ID should be returned")
                assert.is_true(cancelResult, "Should be able to cancel request")
                
                -- Cleanup
                _G.MockHTTPRequest = nil
            end, 100)
        end)
    end)
end)
