-- Property-based tests for collection data collection
-- Feature: wow-ai-assistant, Property 9: Collection data structure
-- Validates: Requirements 4.2

local TestHelper = require("tests.test_helper")

describe("CollectionCollector Properties", function()
    local addon
    
    before_each(function()
        TestHelper.SetupWoWMocks()
        
        -- Load the addon modules
        dofile("WoWAIAssistant/Core/Init.lua")
        dofile("WoWAIAssistant/Data/CollectionCollector.lua")
        
        addon = WoWAIAssistant
    end)
    
    -- Feature: wow-ai-assistant, Property 9: Collection data structure
    -- Validates: Requirements 4.2
    describe("Property 9: Collection data structure", function()
        it("should include all four categories with item IDs and collection status", function()
            TestHelper.PropertyTest(function(iteration)
                -- Generate random collection data
                local numMounts = math.random(0, 10)
                local numPets = math.random(0, 10)
                local numToys = math.random(0, 10)
                local numAppearances = math.random(0, 1000)
                local numSources = math.random(0, 2000)
                
                -- Mock C_MountJournal API
                _G.C_MountJournal = {
                    GetMountIDs = function()
                        local ids = {}
                        for i = 1, numMounts do
                            table.insert(ids, 100 + i)
                        end
                        return ids
                    end,
                    GetMountInfoByID = function(mountID)
                        local name = "Mount " .. mountID
                        local isCollected = TestHelper.GenerateRandomBoolean()
                        return name, mountID, "icon", false, true, 1, false, false, nil, false, isCollected
                    end
                }
                
                -- Mock C_PetJournal API
                _G.C_PetJournal = {
                    GetNumPets = function()
                        return numPets, math.floor(numPets / 2)
                    end,
                    GetPetInfoByIndex = function(index)
                        if index > numPets then
                            return nil
                        end
                        local petID = "pet" .. index
                        local speciesName = "Pet " .. index
                        local owned = TestHelper.GenerateRandomBoolean()
                        return petID, index, owned, nil, 1, false, false, speciesName, "icon", 1, nil, nil, nil, false, true, false, false, true
                    end
                }
                
                -- Mock C_ToyBox API
                _G.C_ToyBox = {
                    GetNumToys = function()
                        return numToys
                    end,
                    GetToyFromIndex = function(index)
                        if index > numToys then
                            return nil
                        end
                        return 200 + index
                    end
                }
                
                _G.PlayerHasToy = function(itemID)
                    return TestHelper.GenerateRandomBoolean()
                end
                
                -- Mock C_TransmogCollection API
                _G.C_TransmogCollection = {
                    GetNumAppearances = function()
                        return numAppearances
                    end,
                    GetNumTransmogSources = function()
                        return numSources
                    end
                }
                
                -- Collect all collections
                local collections = addon.CollectionCollector:CollectAll()
                
                -- Verify property: data includes all four categories
                assert.is_not_nil(collections.mounts, "Collections must include mounts category")
                assert.is_not_nil(collections.pets, "Collections must include pets category")
                assert.is_not_nil(collections.toys, "Collections must include toys category")
                assert.is_not_nil(collections.transmog, "Collections must include transmog category")
                
                -- Verify mounts have item IDs and collection status
                for mountID, mountData in pairs(collections.mounts) do
                    assert.is_not_nil(mountData.id, "Mount must have id field")
                    assert.is_not_nil(mountData.collected, "Mount must have collected field")
                    assert.is_boolean(mountData.collected, "Mount collected field must be boolean")
                    assert.is_not_nil(mountData.name, "Mount must have name field")
                end
                
                -- Verify pets have item IDs and collection status
                for petID, petData in pairs(collections.pets) do
                    assert.is_not_nil(petData.id, "Pet must have id field")
                    assert.is_not_nil(petData.collected, "Pet must have collected field")
                    assert.is_boolean(petData.collected, "Pet collected field must be boolean")
                    assert.is_not_nil(petData.name, "Pet must have name field")
                end
                
                -- Verify toys have item IDs and collection status
                for toyID, toyData in pairs(collections.toys) do
                    assert.is_not_nil(toyData.id, "Toy must have id field")
                    assert.is_not_nil(toyData.collected, "Toy must have collected field")
                    assert.is_boolean(toyData.collected, "Toy collected field must be boolean")
                end
                
                -- Verify transmog has appearance and source counts
                assert.is_not_nil(collections.transmog.appearances, "Transmog must have appearances field")
                assert.is_number(collections.transmog.appearances, "Transmog appearances must be a number")
                assert.is_not_nil(collections.transmog.sources, "Transmog must have sources field")
                assert.is_number(collections.transmog.sources, "Transmog sources must be a number")
            end, 100)
        end)
    end)
end)

