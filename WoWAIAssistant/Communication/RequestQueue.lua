-- RequestQueue module
-- Manages concurrent API requests

local addon = WoWAIAssistant

addon.RequestQueue = {}
addon.RequestQueue.__index = addon.RequestQueue

-- Maximum number of concurrent requests
local MAX_CONCURRENT_REQUESTS = 3

function addon.RequestQueue:New()
    local instance = {
        queue = {},
        processing = false,
        activeRequests = 0,
        maxConcurrent = MAX_CONCURRENT_REQUESTS
    }
    setmetatable(instance, self)
    return instance
end

-- Add request to queue
function addon.RequestQueue:Enqueue(request)
    if not request then
        return false
    end
    
    -- Add to queue
    table.insert(self.queue, request)
    
    -- Try to process immediately if not at max concurrent
    self:ProcessNext()
    
    return true
end

-- Process next request in queue
function addon.RequestQueue:ProcessNext()
    -- Check if we can process more requests
    if self.activeRequests >= self.maxConcurrent then
        return false
    end
    
    -- Check if queue is empty
    if #self.queue == 0 then
        return false
    end
    
    -- Get next request from queue
    local request = table.remove(self.queue, 1)
    
    if not request then
        return false
    end
    
    -- Increment active request count
    self.activeRequests = self.activeRequests + 1
    
    -- Wrap the original callback to decrement counter and process next
    local originalCallback = request.callback
    request.callback = function(success, error, response)
        -- Decrement active request count
        self.activeRequests = self.activeRequests - 1
        
        -- Call original callback
        if originalCallback then
            originalCallback(success, error, response)
        end
        
        -- Try to process next request in queue
        self:ProcessNext()
    end
    
    -- Execute the request
    if request.execute then
        request.execute()
    end
    
    return true
end

-- Clear all pending requests
function addon.RequestQueue:Clear()
    self.queue = {}
    return true
end

-- Get queue size
function addon.RequestQueue:Size()
    return #self.queue
end

-- Get number of active requests
function addon.RequestQueue:ActiveCount()
    return self.activeRequests
end

-- Set maximum concurrent requests
function addon.RequestQueue:SetMaxConcurrent(max)
    if max and max > 0 then
        self.maxConcurrent = max
        return true
    end
    return false
end
