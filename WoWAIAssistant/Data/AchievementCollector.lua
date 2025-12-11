-- AchievementCollector module
-- Collects and caches player achievement data

local addon = WoWAIAssistant

addon.AchievementCollector = {}
local AchievementCollector = addon.AchievementCollector

-- Cache for achievement data
local achievementCache = nil
local cacheTimestamp = 0
local CACHE_DURATION = 60 -- Cache for 60 seconds

-- Private function to check if cache is valid
local function _isCacheValid()
    return achievementCache ~= nil and (time() - cacheTimestamp) < CACHE_DURATION
end

-- Collect all achievement data from WoW API
function AchievementCollector:CollectAchievements()
    -- Return cached data if valid
    if _isCacheValid() then
        return achievementCache
    end
    
    local achievements = {}
    
    -- Get total number of achievements
    local totalAchievements = GetNumAchievements()
    
    -- Handle empty achievement list
    if not totalAchievements or totalAchievements == 0 then
        achievementCache = achievements
        cacheTimestamp = time()
        return achievements
    end
    
    -- Iterate through all achievements
    for i = 1, totalAchievements do
        local id, name, points, completed, month, day, year, description, flags, icon, rewardText, isGuild, wasEarnedByMe, earnedBy = GetAchievementInfo(i)
        
        if id then
            local achievementData = {
                id = id,
                completed = completed or false
            }
            
            -- Add completion date if completed
            if completed and month and day and year then
                achievementData.completedDate = time({year=year, month=month, day=day, hour=0, min=0, sec=0})
            end
            
            -- Get progress information
            local numCriteria = GetAchievementNumCriteria(id)
            if numCriteria and numCriteria > 0 then
                local totalRequired = 0
                local totalCurrent = 0
                
                for criteriaIndex = 1, numCriteria do
                    local criteriaString, criteriaType, criteriaCompleted, quantity, reqQuantity = GetAchievementCriteriaInfo(id, criteriaIndex)
                    if reqQuantity then
                        totalRequired = totalRequired + reqQuantity
                        totalCurrent = totalCurrent + (quantity or 0)
                    end
                end
                
                if totalRequired > 0 then
                    achievementData.progress = {
                        current = totalCurrent,
                        required = totalRequired
                    }
                end
            end
            
            achievements[id] = achievementData
        end
    end
    
    -- Update cache
    achievementCache = achievements
    cacheTimestamp = time()
    
    return achievements
end

-- Get status of a specific achievement
function AchievementCollector:GetAchievementStatus(achievementId)
    if not achievementId then
        return false
    end
    
    local achievements = self:CollectAchievements()
    local achievement = achievements[achievementId]
    
    if achievement then
        return achievement.completed or false
    end
    
    return false
end

-- Update the achievement cache (invalidate and refresh)
function AchievementCollector:UpdateCache()
    achievementCache = nil
    cacheTimestamp = 0
    return self:CollectAchievements()
end

