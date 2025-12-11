-- Property-based tests for achievement data collection
-- Feature: wow-ai-assistant, Property 8: Achievement data structure
-- Validates: Requirements 3.2

local TestHelper = require("tests.test_helper")

describe("AchievementCollector Properties", function()
    local addon
    
    before_each(function()
        TestHelper.SetupWoWMocks()
        
        -- Load the addon modules
        dofile("WoWAIAssistant/Core/Init.lua")
        dofile("WoWAIAssistant/Data/AchievementCollector.lua")
        
        addon = WoWAIAssistant
    end)
    
    -- Feature: wow-ai-assistant, Property 8: Achievement data structure
    -- Validates: Requirements 3.2
    describe("Property 8: Achievement data structure", function()
        it("should ensure all achievement entries have id, completed status, and completion date if completed", function()
            TestHelper.PropertyTest(function(iteration)
                -- Generate random achievement data
                local numAchievements = math.random(0, 20)
                local mockAchievements = {}
                
                -- Mock GetNumAchievements
                _G.GetNumAchievements = function()
                    return numAchievements
                end
                
                -- Mock GetAchievementInfo
                _G.GetAchievementInfo = function(index)
                    if index > numAchievements then
                        return nil
                    end
                    
                    local id = 1000 + index
                    local completed = TestHelper.GenerateRandomBoolean()
                    local month, day, year
                    
                    if completed then
                        month = math.random(1, 12)
                        day = math.random(1, 28)
                        year = math.random(2004, 2024)
                    end
                    
                    mockAchievements[id] = {
                        id = id,
                        completed = completed,
                        month = month,
                        day = day,
                        year = year
                    }
                    
                    return id, "Achievement " .. id, 10, completed, month, day, year, "Description", 0, "icon", "reward", false, true, nil
                end
                
                -- Mock GetAchievementNumCriteria
                _G.GetAchievementNumCriteria = function(id)
                    return 0
                end
                
                -- Collect achievements
                local achievements = addon.AchievementCollector:CollectAchievements()
                
                -- Verify property: each achievement entry has required fields
                for achievementId, achievementData in pairs(achievements) do
                    -- Must have id field
                    assert.is_not_nil(achievementData.id, "Achievement must have id field")
                    assert.equals(achievementId, achievementData.id, "Achievement id must match key")
                    
                    -- Must have completed field (boolean)
                    assert.is_not_nil(achievementData.completed, "Achievement must have completed field")
                    assert.is_boolean(achievementData.completed, "Completed field must be boolean")
                    
                    -- If completed, must have completedDate
                    if achievementData.completed then
                        local mockData = mockAchievements[achievementId]
                        if mockData and mockData.month and mockData.day and mockData.year then
                            assert.is_not_nil(achievementData.completedDate, "Completed achievement must have completedDate")
                            assert.is_number(achievementData.completedDate, "completedDate must be a number (timestamp)")
                        end
                    end
                end
            end, 100)
        end)
    end)
end)

