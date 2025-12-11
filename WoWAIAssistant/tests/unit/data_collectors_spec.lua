-- Unit tests for data collectors edge cases
-- Tests empty achievement list handling, missing collection categories, and WoW API failures

local TestHelper = require("tests.test_helper")

describe("Data Collectors Edge Cases", function()
    local addon
    
    before_each(function()
        TestHelper.SetupWoWMocks()
        
        -- Load the addon modules
        dofile("WoWAIAssistant/Core/Init.lua")
        dofile("WoWAIAssistant/Data/AchievementCollector.lua")
        dofile("WoWAIAssistant/Data/CollectionCollector.lua")
        
        addon = WoWAIAssistant
    end)
    
    describe("AchievementCollector", function()
        -- Test empty achievement list handling (Requirement 3.5)
        it("should handle empty achievement list gracefully", function()
            -- Mock empty achievement list
            _G.GetNumAchievements = function()
                return 0
            end
            
            _G.GetAchievementInfo = function(index)
                return nil
            end
            
            _G.GetAchievementNumCriteria = function(id)
                return 0
            end
            
            local achievements = addon.AchievementCollector:CollectAchievements()
            
            assert.is_not_nil(achievements, "Should return a table even when empty")
            assert.is_table(achievements, "Should return a table")
            
            local count = 0
            for _ in pairs(achievements) do
                count = count + 1
            end
            
            assert.equals(0, count, "Should have no achievements")
        end)
        
        it("should handle nil return from GetNumAchievements", function()
            -- Mock nil return
            _G.GetNumAchievements = function()
                return nil
            end
            
            local achievements = addon.AchievementCollector:CollectAchievements()
            
            assert.is_not_nil(achievements, "Should return a table even when API returns nil")
            assert.is_table(achievements, "Should return a table")
            
            local count = 0
            for _ in pairs(achievements) do
                count = count + 1
            end
            
            assert.equals(0, count, "Should have no achievements")
        end)
        
        -- Test WoW API failure scenarios (Requirement 10.5)
        it("should handle GetAchievementInfo returning nil for some achievements", function()
            _G.GetNumAchievements = function()
                return 5
            end
            
            _G.GetAchievementInfo = function(index)
                -- Return nil for achievement 3
                if index == 3 then
                    return nil
                end
                
                local id = 1000 + index
                return id, "Achievement " .. id, 10, false, nil, nil, nil, "Description", 0, "icon", "reward", false, true, nil
            end
            
            _G.GetAchievementNumCriteria = function(id)
                return 0
            end
            
            local achievements = addon.AchievementCollector:CollectAchievements()
            
            assert.is_not_nil(achievements, "Should return achievements")
            
            -- Should have 4 achievements (skipping the nil one)
            local count = 0
            for _ in pairs(achievements) do
                count = count + 1
            end
            
            assert.equals(4, count, "Should have 4 valid achievements")
            assert.is_nil(achievements[1003], "Should not include achievement with nil data")
        end)
    end)
    
    describe("CollectionCollector", function()
        -- Test missing collection category handling (Requirement 4.5)
        it("should handle missing C_MountJournal API gracefully", function()
            -- Mock missing API
            _G.C_MountJournal = nil
            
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
            
            local collections = addon.CollectionCollector:CollectAll()
            
            assert.is_not_nil(collections, "Should return collections")
            assert.is_not_nil(collections.mounts, "Should have mounts table even if API missing")
            assert.is_table(collections.mounts, "Mounts should be a table")
            
            local mountCount = 0
            for _ in pairs(collections.mounts) do
                mountCount = mountCount + 1
            end
            
            assert.equals(0, mountCount, "Should have no mounts when API missing")
        end)
        
        it("should handle missing C_PetJournal API gracefully", function()
            _G.C_MountJournal = {
                GetMountIDs = function() return {} end
            }
            
            -- Mock missing API
            _G.C_PetJournal = nil
            
            _G.C_ToyBox = {
                GetNumToys = function() return 0 end
            }
            
            _G.C_TransmogCollection = {
                GetNumAppearances = function() return 0 end,
                GetNumTransmogSources = function() return 0 end
            }
            
            local collections = addon.CollectionCollector:CollectAll()
            
            assert.is_not_nil(collections, "Should return collections")
            assert.is_not_nil(collections.pets, "Should have pets table even if API missing")
            assert.is_table(collections.pets, "Pets should be a table")
            
            local petCount = 0
            for _ in pairs(collections.pets) do
                petCount = petCount + 1
            end
            
            assert.equals(0, petCount, "Should have no pets when API missing")
        end)
        
        it("should handle missing C_ToyBox API gracefully", function()
            _G.C_MountJournal = {
                GetMountIDs = function() return {} end
            }
            
            _G.C_PetJournal = {
                GetNumPets = function() return 0, 0 end
            }
            
            -- Mock missing API
            _G.C_ToyBox = nil
            _G.PlayerHasToy = nil
            
            _G.C_TransmogCollection = {
                GetNumAppearances = function() return 0 end,
                GetNumTransmogSources = function() return 0 end
            }
            
            local collections = addon.CollectionCollector:CollectAll()
            
            assert.is_not_nil(collections, "Should return collections")
            assert.is_not_nil(collections.toys, "Should have toys table even if API missing")
            assert.is_table(collections.toys, "Toys should be a table")
            
            local toyCount = 0
            for _ in pairs(collections.toys) do
                toyCount = toyCount + 1
            end
            
            assert.equals(0, toyCount, "Should have no toys when API missing")
        end)
        
        it("should handle missing C_TransmogCollection API gracefully", function()
            _G.C_MountJournal = {
                GetMountIDs = function() return {} end
            }
            
            _G.C_PetJournal = {
                GetNumPets = function() return 0, 0 end
            }
            
            _G.C_ToyBox = {
                GetNumToys = function() return 0 end
            }
            
            -- Mock missing API
            _G.C_TransmogCollection = nil
            
            local collections = addon.CollectionCollector:CollectAll()
            
            assert.is_not_nil(collections, "Should return collections")
            assert.is_not_nil(collections.transmog, "Should have transmog table even if API missing")
            assert.is_table(collections.transmog, "Transmog should be a table")
            assert.equals(0, collections.transmog.appearances, "Should have 0 appearances when API missing")
            assert.equals(0, collections.transmog.sources, "Should have 0 sources when API missing")
        end)
        
        -- Test WoW API failure scenarios (Requirement 10.5)
        it("should handle API errors during collection", function()
            -- Mock API that throws errors
            _G.C_MountJournal = {
                GetMountIDs = function()
                    error("API Error")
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
            
            -- Should not crash, should handle error gracefully
            local collections = addon.CollectionCollector:CollectAll()
            
            assert.is_not_nil(collections, "Should return collections even with API errors")
            assert.is_table(collections.mounts, "Should have mounts table")
            assert.is_table(collections.pets, "Should have pets table")
            assert.is_table(collections.toys, "Should have toys table")
            assert.is_table(collections.transmog, "Should have transmog table")
        end)
        
        it("should handle all APIs missing", function()
            -- Mock all APIs as missing
            _G.C_MountJournal = nil
            _G.C_PetJournal = nil
            _G.C_ToyBox = nil
            _G.C_TransmogCollection = nil
            _G.PlayerHasToy = nil
            
            local collections = addon.CollectionCollector:CollectAll()
            
            assert.is_not_nil(collections, "Should return collections")
            assert.is_table(collections.mounts, "Should have mounts table")
            assert.is_table(collections.pets, "Should have pets table")
            assert.is_table(collections.toys, "Should have toys table")
            assert.is_table(collections.transmog, "Should have transmog table")
            
            -- All should be empty
            local mountCount = 0
            for _ in pairs(collections.mounts) do mountCount = mountCount + 1 end
            assert.equals(0, mountCount, "Should have no mounts")
            
            local petCount = 0
            for _ in pairs(collections.pets) do petCount = petCount + 1 end
            assert.equals(0, petCount, "Should have no pets")
            
            local toyCount = 0
            for _ in pairs(collections.toys) do toyCount = toyCount + 1 end
            assert.equals(0, toyCount, "Should have no toys")
            
            assert.equals(0, collections.transmog.appearances, "Should have 0 appearances")
            assert.equals(0, collections.transmog.sources, "Should have 0 sources")
        end)
    end)
end)

