-- ChatFrame UI component
-- Displays chat interface for interacting with AI assistant

local addon = WoWAIAssistant

addon.ChatFrame = {}

-- Default window position and size
local DEFAULT_WIDTH = 400
local DEFAULT_HEIGHT = 500
local DEFAULT_X = 100
local DEFAULT_Y = -100

function addon.ChatFrame:New(settings)
    local instance = {
        frame = nil,
        messageHistory = {},
        isVisible = false,
        inputBox = nil,
        scrollFrame = nil,
        messageContainer = nil,
        closeButton = nil,
        loadingIndicator = nil,
        settings = settings
    }
    setmetatable(instance, {__index = self})
    instance:_createFrame()
    instance:_restorePosition()
    return instance
end

function addon.ChatFrame:_createFrame()
    -- Create main frame
    self.frame = CreateFrame("Frame", "WoWAIAssistantChatFrame", UIParent, "BasicFrameTemplateWithInset")
    self.frame:SetSize(DEFAULT_WIDTH, DEFAULT_HEIGHT)
    self.frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", DEFAULT_X, DEFAULT_Y)
    self.frame:SetMovable(true)
    self.frame:EnableMouse(true)
    self.frame:RegisterForDrag("LeftButton")
    self.frame:SetClampedToScreen(true)
    self.frame:Hide()
    
    -- Set title
    self.frame.TitleText:SetText("WoW AI Assistant")
    
    -- Make frame draggable
    self.frame:SetScript("OnDragStart", function(frame)
        frame:StartMoving()
    end)
    self.frame:SetScript("OnDragStop", function(frame)
        frame:StopMovingOrSizing()
        self:_savePosition()
    end)
    
    -- Create close button (use the built-in one from BasicFrameTemplateWithInset)
    self.closeButton = self.frame.CloseButton
    self.closeButton:SetScript("OnClick", function()
        self:Hide()
    end)
    
    -- Create scroll frame for message history
    self.scrollFrame = CreateFrame("ScrollFrame", nil, self.frame, "UIPanelScrollFrameTemplate")
    self.scrollFrame:SetPoint("TOPLEFT", self.frame.InsetBg, "TOPLEFT", 10, -10)
    self.scrollFrame:SetPoint("BOTTOMRIGHT", self.frame.InsetBg, "BOTTOMRIGHT", -30, 50)
    
    -- Create message container
    self.messageContainer = CreateFrame("Frame", nil, self.scrollFrame)
    self.messageContainer:SetSize(DEFAULT_WIDTH - 50, 1)
    self.scrollFrame:SetScrollChild(self.messageContainer)
    
    -- Create input box
    self.inputBox = CreateFrame("EditBox", nil, self.frame, "InputBoxTemplate")
    self.inputBox:SetPoint("BOTTOMLEFT", self.frame, "BOTTOMLEFT", 20, 15)
    self.inputBox:SetPoint("BOTTOMRIGHT", self.frame, "BOTTOMRIGHT", -20, 15)
    self.inputBox:SetHeight(30)
    self.inputBox:SetAutoFocus(false)
    self.inputBox:SetMaxLetters(500)
    
    -- Handle Enter key to send message
    self.inputBox:SetScript("OnEnterPressed", function(editBox)
        local text = editBox:GetText()
        if text and text:trim() ~= "" then
            -- Message handling will be wired in task 7
            editBox:SetText("")
            editBox:ClearFocus()
        end
    end)
    
    self.inputBox:SetScript("OnEscapePressed", function(editBox)
        editBox:ClearFocus()
    end)
    
    -- Create loading indicator
    self.loadingIndicator = self.frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    self.loadingIndicator:SetPoint("BOTTOM", self.frame, "BOTTOM", 0, 50)
    self.loadingIndicator:SetText("|cFFFFFF00Loading...|r")
    self.loadingIndicator:Hide()
end

function addon.ChatFrame:Show()
    if self.frame then
        self.frame:Show()
        self.isVisible = true
    end
end

function addon.ChatFrame:Hide()
    if self.frame then
        self.frame:Hide()
        self.isVisible = false
    end
end

function addon.ChatFrame:AddMessage(sender, message, timestamp)
    -- Add message to history
    local messageData = {
        sender = sender,
        message = message,
        timestamp = timestamp or time()
    }
    table.insert(self.messageHistory, messageData)
    
    -- Create visual representation
    self:_renderMessages()
end

function addon.ChatFrame:_renderMessages()
    -- Clear existing message displays
    for _, child in ipairs(self.messageContainer.children) do
        child:Hide()
    end
    self.messageContainer.children = {}
    
    -- Calculate total height needed
    local yOffset = -5
    local messageSpacing = 5
    
    -- Render each message
    for i, msgData in ipairs(self.messageHistory) do
        -- Format timestamp
        local timeStr = date("%H:%M:%S", msgData.timestamp)
        
        -- Color code based on sender
        local senderColor = msgData.sender == "player" and "|cFF00FF00" or "|cFF00BFFF"
        
        -- Create message text
        local messageText = string.format("%s[%s] %s:|r %s", 
            senderColor, timeStr, msgData.sender, msgData.message)
        
        -- Create font string for this message
        local fontString = self.messageContainer:CreateFontString(nil, "OVERLAY", "GameFontNormal")
        fontString:SetPoint("TOPLEFT", self.messageContainer, "TOPLEFT", 5, yOffset)
        fontString:SetPoint("TOPRIGHT", self.messageContainer, "TOPRIGHT", -5, yOffset)
        fontString:SetJustifyH("LEFT")
        fontString:SetWordWrap(true)
        fontString:SetText(messageText)
        
        -- Track height for next message
        local height = fontString:GetStringHeight() or 20
        yOffset = yOffset - height - messageSpacing
        
        table.insert(self.messageContainer.children, fontString)
    end
    
    -- Update container height
    local totalHeight = math.abs(yOffset) + 10
    self.messageContainer:SetHeight(math.max(totalHeight, self.scrollFrame:GetHeight() or 400))
    
    -- Auto-scroll to bottom
    self.scrollFrame:SetVerticalScroll(totalHeight)
end

function addon.ChatFrame:SetLoading(isLoading)
    if self.loadingIndicator then
        if isLoading then
            self.loadingIndicator:Show()
        else
            self.loadingIndicator:Hide()
        end
    end
end

function addon.ChatFrame:ClearHistory()
    self.messageHistory = {}
    self:_renderMessages()
end

function addon.ChatFrame:_savePosition()
    if not self.frame or not self.settings then
        return
    end
    
    local point, relativeTo, relativePoint, xOfs, yOfs = self.frame:GetPoint()
    if point and xOfs and yOfs then
        self.settings:SetSetting("windowPosition", {x = xOfs, y = yOfs})
        self.settings:SaveSettings()
    end
end

function addon.ChatFrame:_restorePosition()
    if not self.frame or not self.settings then
        return
    end
    
    local position = self.settings:GetSetting("windowPosition")
    if position and position.x and position.y then
        self.frame:ClearAllPoints()
        self.frame:SetPoint("TOPLEFT", UIParent, "TOPLEFT", position.x, position.y)
    end
end
