-- CollectionCollector module
-- Collects and caches player collection data (mounts, pets, toys, transmog)

local addon = WoWAIAssistant

addon.CollectionCollector = {}
local CollectionCollector = addon.CollectionCollector

-- Cache for collection data
local collectionCache = nil
local cacheTimestamp = 0
local CACHE_DURATION = 60 -- Cache for 60 seconds

-- Private function to check if cache is valid
local function _isCacheValid()
    return collectionCache ~= nil and (time() - cacheTimestamp) < CACHE_DURATION
end

-- Collect mount data using C_MountJournal API
function CollectionCollector:CollectMounts()
    local mounts = {}
    
    -- Check if C_MountJournal is available
    if not C_MountJournal then
        return mounts
    end
    
    -- Get all mount IDs
    local mountIDs = C_MountJournal.GetMountIDs()
    
    if not mountIDs then
        return mounts
    end
    
    for _, mountID in ipairs(mountIDs) do
        local name, spellID, icon, isActive, isUsable, sourceType, isFavorite, isFactionSpecific, faction, shouldHideOnChar, isCollected = C_MountJournal.GetMountInfoByID(mountID)
        
        if mountID and name then
            mounts[mountID] = {
                id = mountID,
                collected = isCollected or false,
                name = name
            }
        end
    end
    
    return mounts
end

-- Collect pet data using C_PetJournal API
function CollectionCollector:CollectPets()
    local pets = {}
    
    -- Check if C_PetJournal is available
    if not C_PetJournal then
        return pets
    end
    
    -- Get number of pets
    local numPets, numOwned = C_PetJournal.GetNumPets()
    
    if not numPets or numPets == 0 then
        return pets
    end
    
    for i = 1, numPets do
        local petID, speciesID, owned, customName, level, favorite, isRevoked, speciesName, icon, petType, companionID, tooltip, description, isWild, canBattle, isTradeable, isUnique, obtainable = C_PetJournal.GetPetInfoByIndex(i)
        
        if petID and speciesName then
            pets[petID] = {
                id = petID,
                collected = owned or false,
                name = speciesName
            }
        end
    end
    
    return pets
end

-- Collect toy data using C_ToyBox API
function CollectionCollector:CollectToys()
    local toys = {}
    
    -- Check if C_ToyBox is available
    if not C_ToyBox then
        return toys
    end
    
    -- Get number of toys
    local numToys = C_ToyBox.GetNumToys()
    
    if not numToys or numToys == 0 then
        return toys
    end
    
    for i = 1, numToys do
        local itemID = C_ToyBox.GetToyFromIndex(i)
        
        if itemID then
            local hasToy = PlayerHasToy(itemID)
            
            toys[itemID] = {
                id = itemID,
                collected = hasToy or false
            }
        end
    end
    
    return toys
end

-- Collect transmog data using C_TransmogCollection API
function CollectionCollector:CollectTransmog()
    local transmog = {
        appearances = 0,
        sources = 0
    }
    
    -- Check if C_TransmogCollection is available
    if not C_TransmogCollection then
        return transmog
    end
    
    -- Get appearance counts
    local numAppearances = C_TransmogCollection.GetNumAppearances()
    local numSources = C_TransmogCollection.GetNumTransmogSources()
    
    transmog.appearances = numAppearances or 0
    transmog.sources = numSources or 0
    
    return transmog
end

-- Collect all collection data
function CollectionCollector:CollectAll()
    -- Return cached data if valid
    if _isCacheValid() then
        return collectionCache
    end
    
    local collections = {
        mounts = {},
        pets = {},
        toys = {},
        transmog = {
            appearances = 0,
            sources = 0
        }
    }
    
    -- Collect each category, handling missing APIs gracefully
    local success, result
    
    -- Collect mounts
    success, result = pcall(function() return self:CollectMounts() end)
    if success and result then
        collections.mounts = result
    end
    
    -- Collect pets
    success, result = pcall(function() return self:CollectPets() end)
    if success and result then
        collections.pets = result
    end
    
    -- Collect toys
    success, result = pcall(function() return self:CollectToys() end)
    if success and result then
        collections.toys = result
    end
    
    -- Collect transmog
    success, result = pcall(function() return self:CollectTransmog() end)
    if success and result then
        collections.transmog = result
    end
    
    -- Update cache
    collectionCache = collections
    cacheTimestamp = time()
    
    return collections
end

-- Update the collection cache (invalidate and refresh)
function CollectionCollector:UpdateCache()
    collectionCache = nil
    cacheTimestamp = 0
    return self:CollectAll()
end

