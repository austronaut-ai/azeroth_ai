-- SettingsPanel UI component
-- Displays and manages addon configuration

local addon = WoWAIAssistant

addon.SettingsPanel = {}

-- Default panel size
local PANEL_WIDTH = 500
local PANEL_HEIGHT = 600

function addon.SettingsPanel:New(settings)
    local instance = {
        frame = nil,
        settings = settings,
        controls = {}
    }
    setmetatable(instance, {__index = self})
    instance:_createFrame()
    return instance
end

function addon.SettingsPanel:_createFrame()
    -- Create main frame
    self.frame = CreateFrame("Frame", "WoWAIAssistantSettingsPanel", UIParent, "BasicFrameTemplateWithInset")
    self.frame:SetSize(PANEL_WIDTH, PANEL_HEIGHT)
    self.frame:SetPoint("CENTER", UIParent, "CENTER", 0, 0)
    self.frame:SetMovable(true)
    self.frame:EnableMouse(true)
    self.frame:RegisterForDrag("LeftButton")
    self.frame:SetClampedToScreen(true)
    self.frame:Hide()
    
    -- Set title
    self.frame.TitleText:SetText("WoW AI Assistant Settings")
    
    -- Make frame draggable
    self.frame:SetScript("OnDragStart", function(frame)
        frame:StartMoving()
    end)
    self.frame:SetScript("OnDragStop", function(frame)
        frame:StopMovingOrSizing()
    end)
    
    -- Close button
    self.frame.CloseButton:SetScript("OnClick", function()
        self:Hide()
    end)
    
    -- Create scroll frame for settings
    local scrollFrame = CreateFrame("ScrollFrame", nil, self.frame, "UIPanelScrollFrameTemplate")
    scrollFrame:SetPoint("TOPLEFT", self.frame.InsetBg, "TOPLEFT", 10, -10)
    scrollFrame:SetPoint("BOTTOMRIGHT", self.frame.InsetBg, "BOTTOMRIGHT", -30, 50)
    
    -- Create content container
    local content = CreateFrame("Frame", nil, scrollFrame)
    content:SetSize(PANEL_WIDTH - 60, 1)
    scrollFrame:SetScrollChild(content)
    
    local yOffset = -10
    
    -- API Endpoint input
    yOffset = self:_createTextInput(content, yOffset, "API Endpoint:", "apiEndpoint", 
        "Enter the AI service API endpoint URL")
    
    -- API Key input
    yOffset = self:_createTextInput(content, yOffset, "API Key:", "apiKey", 
        "Enter your API key for authentication", true)
    
    -- Window Width slider
    yOffset = self:_createSlider(content, yOffset, "Window Width:", "windowWidth", 
        300, 800, 1, "Adjust the chat window width")
    
    -- Window Height slider
    yOffset = self:_createSlider(content, yOffset, "Window Height:", "windowHeight", 
        300, 800, 1, "Adjust the chat window height")
    
    -- Font Size slider
    yOffset = self:_createSlider(content, yOffset, "Font Size:", "fontSize", 
        8, 20, 1, "Adjust the chat font size")
    
    -- Color Scheme dropdown
    yOffset = self:_createDropdown(content, yOffset, "Color Scheme:", "colorScheme",
        {"default", "dark", "light", "custom"}, "Select the UI color scheme")
    
    -- Add some spacing before buttons
    yOffset = yOffset - 20
    
    -- Reset button
    local resetButton = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    resetButton:SetSize(150, 30)
    resetButton:SetPoint("TOPLEFT", content, "TOPLEFT", 10, yOffset)
    resetButton:SetText("Reset to Defaults")
    resetButton:SetScript("OnClick", function()
        self:ResetToDefaults()
    end)
    
    -- Save button
    local saveButton = CreateFrame("Button", nil, content, "UIPanelButtonTemplate")
    saveButton:SetSize(150, 30)
    saveButton:SetPoint("TOPLEFT", content, "TOPLEFT", 170, yOffset)
    saveButton:SetText("Save Settings")
    saveButton:SetScript("OnClick", function()
        self:_saveAllSettings()
        addon:Print("Settings saved successfully!")
    end)
    
    yOffset = yOffset - 40
    
    -- Update content height
    content:SetHeight(math.abs(yOffset) + 20)
    
    -- Load current settings into UI
    self:_loadSettingsToUI()
end

function addon.SettingsPanel:_createTextInput(parent, yOffset, label, settingKey, tooltip, isPassword)
    -- Create label
    local labelText = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    labelText:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yOffset)
    labelText:SetText(label)
    
    -- Create input box
    local inputBox = CreateFrame("EditBox", nil, parent, "InputBoxTemplate")
    inputBox:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yOffset - 20)
    inputBox:SetSize(PANEL_WIDTH - 80, 30)
    inputBox:SetAutoFocus(false)
    inputBox:SetMaxLetters(500)
    
    if isPassword then
        inputBox:SetPassword(true)
    end
    
    if tooltip then
        inputBox:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip)
            GameTooltip:Show()
        end)
        inputBox:SetScript("OnLeave", function(self)
            GameTooltip:Hide()
        end)
    end
    
    -- Store reference
    self.controls[settingKey] = inputBox
    
    return yOffset - 60
end

function addon.SettingsPanel:_createSlider(parent, yOffset, label, settingKey, minVal, maxVal, step, tooltip)
    -- Create label
    local labelText = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    labelText:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yOffset)
    labelText:SetText(label)
    
    -- Create value display
    local valueText = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    valueText:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -10, yOffset)
    
    -- Create slider
    local slider = CreateFrame("Slider", nil, parent, "OptionsSliderTemplate")
    slider:SetPoint("TOPLEFT", parent, "TOPLEFT", 20, yOffset - 25)
    slider:SetSize(PANEL_WIDTH - 100, 20)
    slider:SetMinMaxValues(minVal, maxVal)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    
    -- Update value display
    slider:SetScript("OnValueChanged", function(self, value)
        valueText:SetText(string.format("%.0f", value))
    end)
    
    if tooltip then
        slider:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip)
            GameTooltip:Show()
        end)
        slider:SetScript("OnLeave", function(self)
            GameTooltip:Hide()
        end)
    end
    
    -- Store references
    self.controls[settingKey] = slider
    self.controls[settingKey .. "_value"] = valueText
    
    return yOffset - 60
end

function addon.SettingsPanel:_createDropdown(parent, yOffset, label, settingKey, options, tooltip)
    -- Create label
    local labelText = parent:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    labelText:SetPoint("TOPLEFT", parent, "TOPLEFT", 10, yOffset)
    labelText:SetText(label)
    
    -- Create dropdown button
    local dropdown = CreateFrame("Frame", nil, parent, "UIDropDownMenuTemplate")
    dropdown:SetPoint("TOPLEFT", parent, "TOPLEFT", 0, yOffset - 25)
    
    -- Initialize dropdown
    UIDropDownMenu_SetWidth(dropdown, PANEL_WIDTH - 100)
    UIDropDownMenu_Initialize(dropdown, function(self, level)
        local info = UIDropDownMenu_CreateInfo()
        for _, option in ipairs(options) do
            info.text = option
            info.value = option
            info.func = function(btn)
                UIDropDownMenu_SetSelectedValue(dropdown, btn.value)
            end
            UIDropDownMenu_AddButton(info)
        end
    end)
    
    if tooltip then
        dropdown:SetScript("OnEnter", function(self)
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:SetText(tooltip)
            GameTooltip:Show()
        end)
        dropdown:SetScript("OnLeave", function(self)
            GameTooltip:Hide()
        end)
    end
    
    -- Store reference
    self.controls[settingKey] = dropdown
    
    return yOffset - 60
end

function addon.SettingsPanel:_loadSettingsToUI()
    if not self.settings then
        return
    end
    
    -- Load text inputs
    if self.controls.apiEndpoint then
        self.controls.apiEndpoint:SetText(self.settings:GetSetting("apiEndpoint") or "")
    end
    if self.controls.apiKey then
        self.controls.apiKey:SetText(self.settings:GetSetting("apiKey") or "")
    end
    
    -- Load sliders
    local windowSize = self.settings:GetSetting("windowSize")
    if self.controls.windowWidth and windowSize then
        self.controls.windowWidth:SetValue(windowSize.width or 400)
    end
    if self.controls.windowHeight and windowSize then
        self.controls.windowHeight:SetValue(windowSize.height or 500)
    end
    if self.controls.fontSize then
        self.controls.fontSize:SetValue(self.settings:GetSetting("fontSize") or 12)
    end
    
    -- Load dropdown
    if self.controls.colorScheme then
        UIDropDownMenu_SetSelectedValue(self.controls.colorScheme, 
            self.settings:GetSetting("colorScheme") or "default")
    end
end

function addon.SettingsPanel:_saveAllSettings()
    if not self.settings then
        return
    end
    
    -- Save text inputs
    if self.controls.apiEndpoint then
        self.settings:SetSetting("apiEndpoint", self.controls.apiEndpoint:GetText())
    end
    if self.controls.apiKey then
        self.settings:SetSetting("apiKey", self.controls.apiKey:GetText())
    end
    
    -- Save sliders
    if self.controls.windowWidth and self.controls.windowHeight then
        self.settings:SetSetting("windowSize", {
            width = self.controls.windowWidth:GetValue(),
            height = self.controls.windowHeight:GetValue()
        })
    end
    if self.controls.fontSize then
        self.settings:SetSetting("fontSize", self.controls.fontSize:GetValue())
    end
    
    -- Save dropdown
    if self.controls.colorScheme then
        local selected = UIDropDownMenu_GetSelectedValue(self.controls.colorScheme)
        if selected then
            self.settings:SetSetting("colorScheme", selected)
        end
    end
    
    -- Persist to saved variables
    self.settings:SaveSettings()
    
    -- Apply API settings to controller if available
    if addon.Controller and addon.Controller.apiClient then
        local apiEndpoint = self.settings:GetSetting("apiEndpoint")
        local apiKey = self.settings:GetSetting("apiKey")
        
        if apiEndpoint and apiEndpoint ~= "" then
            addon.Controller.apiClient:SetEndpoint(apiEndpoint)
        end
        
        if apiKey and apiKey ~= "" then
            addon.Controller.apiClient:SetAPIKey(apiKey)
        end
    end
end

function addon.SettingsPanel:Show()
    if self.frame then
        self:_loadSettingsToUI()
        self.frame:Show()
    end
end

function addon.SettingsPanel:Hide()
    if self.frame then
        self.frame:Hide()
    end
end

function addon.SettingsPanel:GetSetting(key)
    if self.settings then
        return self.settings:GetSetting(key)
    end
    return nil
end

function addon.SettingsPanel:SetSetting(key, value)
    if self.settings then
        return self.settings:SetSetting(key, value)
    end
    return false
end

function addon.SettingsPanel:ResetToDefaults()
    if not self.settings then
        return
    end
    
    -- Reset settings in the model
    self.settings:ResetToDefaults()
    
    -- Reload UI to show defaults
    self:_loadSettingsToUI()
    
    -- Save the reset settings
    self.settings:SaveSettings()
    
    addon:Print("Settings reset to defaults!")
end
