-- Property-based tests for cache invalidation
-- Feature: wow-ai-assistant, Property 11: Cache invalidation
-- Validates: Requirements 3.4, 4.4

local TestHelper = require("tests.test_helper")

describe("Cache Invalidation Properties", function()
    local addon
    
    before_each(function()
        TestHelper.SetupWoWMocks()
        
        -- Load the addon modules
        dofile("WoWAIAssistant/Core/Init.lua")
        dofile("WoWAIAssistant/Data/AchievementCollector.lua")
        dofile("WoWAIAssistant/Data/CollectionCollector.lua")
        
        addon = WoWAIAssistant
    end)
    
    -- Feature: wow-ai-assistant, Property 11: Cache invalidation
    -- Validates: Requirements 3.4, 4.4
    describe("Property 11: Cache invalidation", function()
        it("should return updated data after cache invalidation when underlying data changes", function()
            TestHelper.PropertyTest(function(iteration)
                -- Test achievement cache invalidation
                local initialAchievementCount = math.random(1, 10)
                local updatedAchievementCount = initialAchievementCount + math.random(1, 5)
                
                -- Mock initial achievement data
                _G.GetNumAchievements = function()
                    return initialAchievementCount
                end
                
                _G.GetAchievementInfo = function(index)
                    if index > initialAchievementCount then
                        return nil
                    end
                    local id = 1000 + index
                    return id, "Achievement " .. id, 10, false, nil, nil, nil, "Description", 0, "icon", "reward", false, true, nil
                end
                
                _G.GetAchievementNumCriteria = function(id)
                    return 0
                end
                
                -- Collect initial achievements
                local initialAchievements = addon.AchievementCollector:CollectAchievements()
                local initialCount = 0
                for _ in pairs(initialAchievements) do
                    initialCount = initialCount + 1
                end
                
                assert.equals(initialAchievementCount, initialCount, "Initial achievement count should match")
                
                -- Simulate game data change (new achievement earned)
                _G.GetNumAchievements = function()
                    return updatedAchievementCount
                end
                
                _G.GetAchievementInfo = function(index)
                    if index > updatedAchievementCount then
                        return nil
                    end
                    local id = 1000 + index
                    local completed = (index == updatedAchievementCount) -- New achievement is completed
                    return id, "Achievement " .. id, 10, completed, 12, 1, 2024, "Description", 0, "icon", "reward", false, true, nil
                end
                
                -- Update cache (invalidate and refresh)
                local updatedAchievements = addon.AchievementCollector:UpdateCache()
                local updatedCount = 0
                for _ in pairs(updatedAchievements) do
                    updatedCount = updatedCount + 1
                end
                
                -- Verify property: updated data reflects changes
                assert.equals(updatedAchievementCount, updatedCount, "Updated achievement count should reflect new data")
                
                -- Verify the new achievement is present and completed
                local newAchievementId = 1000 + updatedAchievementCount
                assert.is_not_nil(updatedAchievements[newAchievementId], "New achievement should be present")
                assert.is_true(updatedAchievements[newAchievementId].completed, "New achievement should be completed")
                
                -- Test collection cache invalidation
                local initialMountCount = math.random(1, 10)
                local updatedMountCount = initialMountCount + math.random(1, 5)
                
                -- Mock initial mount data
                _G.C_MountJournal = {
                    GetMountIDs = function()
                        local ids = {}
                        for i = 1, initialMountCount do
                            table.insert(ids, 100 + i)
                        end
                        return ids
                    end,
                    GetMountInfoByID = function(mountID)
                        local name = "Mount " .. mountID
                        return name, mountID, "icon", false, true, 1, false, false, nil, false, false
                    end
                }
                
                _G.C_PetJournal = {
                    GetNumPets = function() return 0, 0 end
                }
                
                _G.C_ToyBox = {
                    GetNumToys = function() return 0 end
                }
                
                _G.C_TransmogCollection = {
                    GetNumAppearances = function() return 0 end,
                    GetNumTransmogSources = function() return 0 end
                }
                
                -- Collect initial collections
                local initialCollections = addon.CollectionCollector:CollectAll()
                local initialMounts = 0
                for _ in pairs(initialCollections.mounts) do
                    initialMounts = initialMounts + 1
                end
                
                assert.equals(initialMountCount, initialMounts, "Initial mount count should match")
                
                -- Simulate game data change (new mount collected)
                _G.C_MountJournal = {
                    GetMountIDs = function()
                        local ids = {}
                        for i = 1, updatedMountCount do
                            table.insert(ids, 100 + i)
                        end
                        return ids
                    end,
                    GetMountInfoByID = function(mountID)
                        local name = "Mount " .. mountID
                        local isCollected = (mountID == 100 + updatedMountCount) -- New mount is collected
                        return name, mountID, "icon", false, true, 1, false, false, nil, false, isCollected
                    end
                }
                
                -- Update cache (invalidate and refresh)
                local updatedCollections = addon.CollectionCollector:UpdateCache()
                local updatedMounts = 0
                for _ in pairs(updatedCollections.mounts) do
                    updatedMounts = updatedMounts + 1
                end
                
                -- Verify property: updated data reflects changes
                assert.equals(updatedMountCount, updatedMounts, "Updated mount count should reflect new data")
                
                -- Verify the new mount is present and collected
                local newMountId = 100 + updatedMountCount
                assert.is_not_nil(updatedCollections.mounts[newMountId], "New mount should be present")
                assert.is_true(updatedCollections.mounts[newMountId].collected, "New mount should be collected")
            end, 100)
        end)
    end)
end)

