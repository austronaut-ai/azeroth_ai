-- APIClient module
-- Handles HTTP communication with AI service

local addon = WoWAIAssistant

addon.APIClient = {}
addon.APIClient.__index = addon.APIClient

-- Default configuration
local DEFAULT_TIMEOUT = 30
local MAX_RETRIES = 3
local RETRY_DELAYS = {1, 2, 4} -- Exponential backoff in seconds

function addon.APIClient:New()
    local instance = {
        endpoint = "",
        apiKey = "",
        timeout = DEFAULT_TIMEOUT,
        activeRequests = {}
    }
    setmetatable(instance, self)
    return instance
end

-- Set API endpoint URL
function addon.APIClient:SetEndpoint(url)
    if not url or url == "" then
        addon:Error("API endpoint cannot be empty")
        return false
    end
    
    -- Enforce HTTPS protocol
    if not url:match("^https://") then
        addon:Error("API endpoint must use HTTPS protocol")
        return false
    end
    
    self.endpoint = url
    return true
end

-- Set API key for authentication
function addon.APIClient:SetAPIKey(key)
    if not key or key == "" then
        addon:Error("API key cannot be empty")
        return false
    end
    
    self.apiKey = key
    return true
end

-- Sanitize error messages to remove sensitive information
local function _sanitizeErrorMessage(message)
    if not message then
        return "Unknown error occurred"
    end
    
    -- Remove API keys (various patterns)
    message = message:gsub("api[_%-]?key[%s:=]+[%w%-_]+", "api_key=***")
    message = message:gsub("apikey[%s:=]+[%w%-_]+", "apikey=***")
    message = message:gsub("key[%s:=]+[%w%-_]+", "key=***")
    
    -- Remove URLs with credentials
    message = message:gsub("https?://[^%s@]+@[^%s]+", "https://***")
    
    -- Remove stack traces (Lua patterns)
    message = message:gsub("stack traceback:.-$", "")
    
    -- Remove file paths that might contain sensitive info
    message = message:gsub("[A-Z]:\\[^%s]+", "***")
    message = message:gsub("/[^%s]+/[^%s]+", "***")
    
    return message
end

-- Handle HTTP error codes
local function _handleHTTPError(statusCode, responseBody)
    local errorMessage
    
    if statusCode == 400 then
        errorMessage = "Invalid request. Please try rephrasing your question."
    elseif statusCode == 401 then
        errorMessage = "Authentication failed. Please check your API key in settings."
    elseif statusCode == 429 then
        errorMessage = "Too many requests. Please wait a moment and try again."
    elseif statusCode >= 500 and statusCode < 600 then
        errorMessage = "AI service encountered an error. Please try again."
    else
        errorMessage = "Request failed with status code " .. tostring(statusCode)
    end
    
    return _sanitizeErrorMessage(errorMessage)
end

-- Send query to AI service
function addon.APIClient:SendQuery(message, playerData, callback)
    if not self.endpoint or self.endpoint == "" then
        local error = "API endpoint not configured"
        if callback then
            callback(false, error, nil)
        end
        return nil
    end
    
    if not self.apiKey or self.apiKey == "" then
        local error = "API key not configured"
        if callback then
            callback(false, error, nil)
        end
        return nil
    end
    
    -- Create API request
    local request = addon.APIRequest:New(message, playerData, callback)
    
    -- Store active request
    self.activeRequests[request.id] = request
    
    -- Perform the HTTP request with retry logic
    self:_performRequest(request, 0)
    
    return request.id
end

-- Internal method to perform HTTP request with retry logic
function addon.APIClient:_performRequest(request, retryCount)
    -- Serialize player data
    local serializedData = addon.PlayerData:Serialize(request.playerData)
    
    -- Prepare request payload
    local payload = {
        message = request.message,
        playerData = serializedData,
        timestamp = request.timestamp
    }
    
    -- Mock HTTP request for WoW environment
    -- In real implementation, this would use C_HTTPRequest or similar
    local success, response = self:_mockHTTPRequest(self.endpoint, payload, self.apiKey, self.timeout)
    
    if success then
        -- Request succeeded
        self.activeRequests[request.id] = nil
        
        if request.callback then
            request.callback(true, nil, response)
        end
    else
        -- Request failed - determine if we should retry
        local shouldRetry = false
        local isNetworkError = response and response.isNetworkError
        local statusCode = response and response.statusCode
        
        -- Retry on network errors or 5xx server errors
        if isNetworkError or (statusCode and statusCode >= 500 and statusCode < 600) then
            shouldRetry = retryCount < MAX_RETRIES
        end
        
        if shouldRetry then
            -- Schedule retry with exponential backoff
            local delay = RETRY_DELAYS[retryCount + 1] or RETRY_DELAYS[#RETRY_DELAYS]
            request.retryCount = retryCount + 1
            
            -- In real implementation, use C_Timer.After for delayed retry
            -- For now, just retry immediately in tests
            self:_performRequest(request, retryCount + 1)
        else
            -- Max retries reached or non-retryable error
            self.activeRequests[request.id] = nil
            
            local errorMessage
            if statusCode then
                errorMessage = _handleHTTPError(statusCode, response.body)
            elseif isNetworkError then
                errorMessage = "Unable to reach AI service. Please check your connection."
            else
                errorMessage = _sanitizeErrorMessage(response and response.error or "Unknown error")
            end
            
            if request.callback then
                request.callback(false, errorMessage, nil)
            end
        end
    end
end

-- Mock HTTP request (to be replaced with actual WoW HTTP API)
function addon.APIClient:_mockHTTPRequest(url, payload, apiKey, timeout)
    -- This is a mock implementation for testing
    -- In production, this would use WoW's HTTP request API
    
    -- Simulate network request
    if _G.MockHTTPRequest then
        return _G.MockHTTPRequest(url, payload, apiKey, timeout)
    end
    
    -- Default mock response
    return true, {
        success = true,
        message = "Mock AI response",
        requestId = payload.timestamp
    }
end

-- Cancel pending request
function addon.APIClient:CancelRequest(requestId)
    if not requestId then
        return false
    end
    
    local request = self.activeRequests[requestId]
    if not request then
        return false
    end
    
    -- Remove from active requests
    self.activeRequests[requestId] = nil
    
    -- Call callback with cancellation
    if request.callback then
        request.callback(false, "Request cancelled", nil)
    end
    
    return true
end

-- Get timeout value
function addon.APIClient:GetTimeout()
    return self.timeout
end

-- Set timeout value
function addon.APIClient:SetTimeout(timeout)
    if timeout and timeout > 0 then
        self.timeout = timeout
        return true
    end
    return false
end
