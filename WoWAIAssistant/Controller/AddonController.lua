-- AddonController module
-- Coordinates between UI, data, and communication layers

local addon = WoWAIAssistant

addon.Controller = {}

-- Initialize the controller
function addon.Controller:Initialize()
    addon:Debug("Initializing controller...")
    
    -- Initialize API client
    self.apiClient = addon.APIClient:New()
    
    -- Load API settings
    local apiEndpoint = addon.settings:GetSetting("apiEndpoint")
    local apiKey = addon.settings:GetSetting("apiKey")
    
    if apiEndpoint and apiEndpoint ~= "" then
        self.apiClient:SetEndpoint(apiEndpoint)
    end
    
    if apiKey and apiKey ~= "" then
        self.apiClient:SetAPIKey(apiKey)
    end
    
    -- Initialize chat frame
    self.chatFrame = addon.ChatFrame:New(addon.settings)
    
    -- Wire up input box to message handler
    if self.chatFrame and self.chatFrame.inputBox then
        self.chatFrame.inputBox:SetScript("OnEnterPressed", function(editBox)
            local text = editBox:GetText()
            self:HandleUserMessage(text)
            editBox:SetText("")
            editBox:ClearFocus()
        end)
    end
    
    -- Initialize settings panel
    self.settingsPanel = addon.SettingsPanel:New(addon.settings)
    
    addon:Debug("Controller initialized successfully")
end

-- Handle slash commands
function addon.Controller:HandleSlashCommand(msg)
    -- Trim whitespace from command
    msg = msg and msg:trim() or ""
    
    -- Handle settings command
    if msg == "settings" or msg == "config" then
        if not self.settingsPanel then
            addon:Error("Settings panel not initialized")
            return
        end
        
        -- Toggle settings panel visibility
        if self.settingsPanel.frame and self.settingsPanel.frame:IsShown() then
            self.settingsPanel:Hide()
        else
            self.settingsPanel:Show()
        end
        return
    end
    
    -- Default: toggle chat window
    if not self.chatFrame then
        addon:Error("Chat frame not initialized")
        return
    end
    
    -- Toggle chat window visibility
    if self.chatFrame.isVisible then
        self.chatFrame:Hide()
    else
        self.chatFrame:Show()
    end
end

-- Handle user message input
function addon.Controller:HandleUserMessage(message)
    -- Validate message is not empty/whitespace
    if not message or message:trim() == "" then
        -- Empty message - do nothing (requirement 2.4)
        return
    end
    
    -- Display user message in chat history (requirement 2.2)
    if self.chatFrame then
        self.chatFrame:AddMessage("player", message, time())
    end
    
    -- Show loading indicator (requirement 2.5)
    if self.chatFrame then
        self.chatFrame:SetLoading(true)
    end
    
    -- Collect player data (requirements 3.1, 4.1)
    local playerData = addon.PlayerData:New()
    
    -- Collect achievements
    local achievements = addon.AchievementCollector:CollectAchievements()
    playerData.achievements = achievements
    
    -- Collect collections
    local collections = addon.CollectionCollector:CollectAll()
    playerData.collections = collections
    
    -- Send query via APIClient (requirement 2.1)
    local requestId = self.apiClient:SendQuery(message, playerData, function(success, error, response)
        -- Hide loading indicator
        if self.chatFrame then
            self.chatFrame:SetLoading(false)
        end
        
        if success then
            self:HandleAPIResponse(response)
        else
            self:HandleError(error)
        end
    end)
    
    if not requestId then
        -- Failed to send request
        if self.chatFrame then
            self.chatFrame:SetLoading(false)
        end
        self:HandleError("Failed to send request. Please check your API settings.")
    end
end

-- Handle API response
function addon.Controller:HandleAPIResponse(response)
    if not response then
        self:HandleError("Received empty response from AI service")
        return
    end
    
    -- Extract message from response
    local message = response.message or response.content or tostring(response)
    
    -- Display AI response in chat history (requirement 2.3)
    if self.chatFrame and message then
        self.chatFrame:AddMessage("ai", message, time())
    end
end

-- Handle errors
function addon.Controller:HandleError(error)
    -- Ensure we have a valid error message
    local errorMessage = error or "An unknown error occurred"
    
    -- Convert to string if needed
    if type(errorMessage) ~= "string" then
        errorMessage = tostring(errorMessage)
    end
    
    -- Display user-friendly error message in chat interface (requirement 10.1)
    if self.chatFrame then
        self.chatFrame:AddMessage("system", "Error: " .. errorMessage, time())
    end
    
    -- Also log to addon error output (requirement 8.3)
    addon:Error(errorMessage)
    
    -- Route to specific error handlers based on error type
    if errorMessage:match("network") or errorMessage:match("connection") or errorMessage:match("reach") then
        -- Network connectivity error (requirement 10.2)
        self:_handleNetworkError(errorMessage)
    elseif errorMessage:match("timeout") or errorMessage:match("timed out") then
        -- Timeout error (requirement 10.3)
        self:_handleTimeoutError(errorMessage)
    elseif errorMessage:match("authentication") or errorMessage:match("API key") or errorMessage:match("401") then
        -- Authentication error
        self:_handleAuthError(errorMessage)
    elseif errorMessage:match("rate limit") or errorMessage:match("429") then
        -- Rate limiting error
        self:_handleRateLimitError(errorMessage)
    elseif errorMessage:match("service") or errorMessage:match("unavailable") or errorMessage:match("500") then
        -- Service error
        self:_handleServiceError(errorMessage)
    end
end

-- Handle network connectivity errors
function addon.Controller:_handleNetworkError(error)
    -- Inform user to check connection (requirement 10.2)
    if self.chatFrame then
        self.chatFrame:AddMessage("system", 
            "Unable to reach AI service. Please check your connection.", time())
    end
end

-- Handle timeout errors
function addon.Controller:_handleTimeoutError(error)
    -- Allow user to retry (requirement 10.3)
    if self.chatFrame then
        self.chatFrame:AddMessage("system", 
            "Request timed out. You can try sending your message again.", time())
    end
end

-- Handle authentication errors
function addon.Controller:_handleAuthError(error)
    if self.chatFrame then
        self.chatFrame:AddMessage("system", 
            "Authentication failed. Please check your API key in settings.", time())
    end
end

-- Handle rate limiting errors
function addon.Controller:_handleRateLimitError(error)
    if self.chatFrame then
        self.chatFrame:AddMessage("system", 
            "Too many requests. Please wait a moment before trying again.", time())
    end
end

-- Handle service errors
function addon.Controller:_handleServiceError(error)
    if self.chatFrame then
        self.chatFrame:AddMessage("system", 
            "AI service is experiencing issues. Please try again later.", time())
    end
end
