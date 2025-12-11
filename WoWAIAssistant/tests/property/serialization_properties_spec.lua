-- Property-based tests for PlayerData serialization
-- Feature: wow-ai-assistant, Property 10: Player data serialization round-trip
-- Validates: Requirements 3.3, 4.3

local TestHelper = require("tests.test_helper")

describe("PlayerData Serialization Properties", function()
    local addon
    
    before_each(function()
        TestHelper.SetupWoWMocks()
        
        -- Load the addon modules
        dofile("WoWAIAssistant/Core/Init.lua")
        dofile("WoWAIAssistant/Models/PlayerData.lua")
        
        addon = WoWAIAssistant
    end)
    
    -- Helper function to deeply compare tables
    local function deepCompare(t1, t2)
        if type(t1) ~= type(t2) then
            return false
        end
        
        if type(t1) ~= "table" then
            return t1 == t2
        end
        
        for k, v in pairs(t1) do
            if not deepCompare(v, t2[k]) then
                return false
            end
        end
        
        for k, v in pairs(t2) do
            if t1[k] == nil then
                return false
            end
        end
        
        return true
    end
    
    -- Feature: wow-ai-assistant, Property 10: Player data serialization round-trip
    -- Validates: Requirements 3.3, 4.3
    describe("Property 10: Player data serialization round-trip", function()
        it("should preserve all fields when serializing then deserializing", function()
            TestHelper.PropertyTest(function(iteration)
                -- Generate random PlayerData
                local playerData = {
                    characterName = TestHelper.GenerateRandomString(3, 12),
                    realm = TestHelper.GenerateRandomString(5, 15),
                    achievements = {},
                    collections = {
                        mounts = {},
                        pets = {},
                        toys = {},
                        transmog = {
                            appearances = TestHelper.GenerateRandomNumber(0, 1000),
                            sources = TestHelper.GenerateRandomNumber(0, 2000)
                        }
                    }
                }
                
                -- Add random achievements
                local numAchievements = math.random(0, 5)
                for i = 1, numAchievements do
                    local achievementId = 1000 + i
                    local completed = TestHelper.GenerateRandomBoolean()
                    
                    playerData.achievements[tostring(achievementId)] = {
                        id = achievementId,
                        completed = completed
                    }
                    
                    if completed then
                        playerData.achievements[tostring(achievementId)].completedDate = TestHelper.GenerateRandomNumber(1000000000, 2000000000)
                    end
                end
                
                -- Add random mounts
                local numMounts = math.random(0, 5)
                for i = 1, numMounts do
                    local mountId = 100 + i
                    playerData.collections.mounts[tostring(mountId)] = {
                        id = mountId,
                        collected = TestHelper.GenerateRandomBoolean(),
                        name = "Mount " .. i
                    }
                end
                
                -- Add random pets
                local numPets = math.random(0, 5)
                for i = 1, numPets do
                    local petId = "pet" .. i
                    playerData.collections.pets[petId] = {
                        id = petId,
                        collected = TestHelper.GenerateRandomBoolean(),
                        name = "Pet " .. i
                    }
                end
                
                -- Add random toys
                local numToys = math.random(0, 5)
                for i = 1, numToys do
                    local toyId = 200 + i
                    playerData.collections.toys[tostring(toyId)] = {
                        id = toyId,
                        collected = TestHelper.GenerateRandomBoolean()
                    }
                end
                
                -- Serialize then deserialize
                local serialized = addon.PlayerData:Serialize(playerData)
                assert.is_string(serialized, "Serialized data must be a string")
                assert.is_true(#serialized > 0, "Serialized data must not be empty")
                
                local deserialized = addon.PlayerData:Deserialize(serialized)
                assert.is_not_nil(deserialized, "Deserialized data must not be nil")
                
                -- Verify round-trip property: deserialized data equals original
                assert.equals(playerData.characterName, deserialized.characterName, "Character name must be preserved")
                assert.equals(playerData.realm, deserialized.realm, "Realm must be preserved")
                
                -- Verify achievements are preserved
                for achievementId, achievementData in pairs(playerData.achievements) do
                    local deserializedAchievement = deserialized.achievements[achievementId]
                    assert.is_not_nil(deserializedAchievement, "Achievement " .. achievementId .. " must be preserved")
                    assert.equals(achievementData.id, deserializedAchievement.id, "Achievement id must be preserved")
                    assert.equals(achievementData.completed, deserializedAchievement.completed, "Achievement completed status must be preserved")
                    
                    if achievementData.completedDate then
                        assert.equals(achievementData.completedDate, deserializedAchievement.completedDate, "Achievement completed date must be preserved")
                    end
                end
                
                -- Verify collections are preserved
                assert.equals(playerData.collections.transmog.appearances, deserialized.collections.transmog.appearances, "Transmog appearances must be preserved")
                assert.equals(playerData.collections.transmog.sources, deserialized.collections.transmog.sources, "Transmog sources must be preserved")
                
                -- Verify mounts are preserved
                for mountId, mountData in pairs(playerData.collections.mounts) do
                    local deserializedMount = deserialized.collections.mounts[mountId]
                    assert.is_not_nil(deserializedMount, "Mount " .. mountId .. " must be preserved")
                    assert.equals(mountData.id, deserializedMount.id, "Mount id must be preserved")
                    assert.equals(mountData.collected, deserializedMount.collected, "Mount collected status must be preserved")
                    assert.equals(mountData.name, deserializedMount.name, "Mount name must be preserved")
                end
                
                -- Verify pets are preserved
                for petId, petData in pairs(playerData.collections.pets) do
                    local deserializedPet = deserialized.collections.pets[petId]
                    assert.is_not_nil(deserializedPet, "Pet " .. petId .. " must be preserved")
                    assert.equals(petData.id, deserializedPet.id, "Pet id must be preserved")
                    assert.equals(petData.collected, deserializedPet.collected, "Pet collected status must be preserved")
                    assert.equals(petData.name, deserializedPet.name, "Pet name must be preserved")
                end
                
                -- Verify toys are preserved
                for toyId, toyData in pairs(playerData.collections.toys) do
                    local deserializedToy = deserialized.collections.toys[toyId]
                    assert.is_not_nil(deserializedToy, "Toy " .. toyId .. " must be preserved")
                    assert.equals(toyData.id, deserializedToy.id, "Toy id must be preserved")
                    assert.equals(toyData.collected, deserializedToy.collected, "Toy collected status must be preserved")
                end
            end, 100)
        end)
    end)
end)

