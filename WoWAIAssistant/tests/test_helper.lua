-- Test helper utilities
-- Provides mocks and utilities for testing WoW addon code

local TestHelper = {}

-- Mock WoW API functions
function TestHelper.SetupWoWMocks()
    -- Mock global WoW functions
    _G.CreateFrame = function(frameType, name, parent, template)
        return {
            SetScript = function() end,
            RegisterEvent = function() end,
            Show = function() end,
            Hide = function() end,
            SetPoint = function() end,
            SetSize = function() end
        }
    end
    
    _G.time = function()
        return os.time()
    end
    
    _G.date = function(format, timestamp)
        return os.date(format, timestamp)
    end
    
    _G.print = function(msg)
        -- Suppress print in tests
    end
    
    -- Mock slash command registration
    _G.SLASH_WOWAI1 = nil
    _G.SLASH_WOWAI2 = nil
    _G.SlashCmdList = {}
end

-- Mock date function
function TestHelper.SetupDateMock()
    _G.date = function(format, timestamp)
        return os.date(format, timestamp)
    end
end

-- Property-based testing helper
function TestHelper.GenerateRandomString(minLen, maxLen)
    local len = math.random(minLen or 1, maxLen or 50)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 "
    local str = ""
    for i = 1, len do
        local idx = math.random(1, #chars)
        str = str .. chars:sub(idx, idx)
    end
    return str
end

function TestHelper.GenerateWhitespaceString()
    local whitespace = {" ", "\t", "\n", "  ", "   ", "\t\t", " \n ", ""}
    return whitespace[math.random(1, #whitespace)]
end

function TestHelper.GenerateRandomNumber(min, max)
    return math.random(min or 1, max or 1000)
end

function TestHelper.GenerateRandomBoolean()
    return math.random() > 0.5
end

-- Run property test multiple times
function TestHelper.PropertyTest(testFunc, iterations)
    iterations = iterations or 100
    for i = 1, iterations do
        testFunc(i)
    end
end

return TestHelper
