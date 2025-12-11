-- PlayerData model
-- Represents player achievement and collection data

local addon = WoWAIAssistant

addon.PlayerData = {}
addon.PlayerData.__index = addon.PlayerData

function addon.PlayerData:New()
    local instance = {
        characterName = "",
        realm = "",
        achievements = {},
        collections = {
            mounts = {},
            pets = {},
            toys = {},
            transmog = {
                appearances = 0,
                sources = 0
            }
        }
    }
    setmetatable(instance, self)
    return instance
end

-- Serialize PlayerData to JSON-like string format
function addon.PlayerData:Serialize(playerData)
    if not playerData then
        return "{}"
    end
    
    local function serializeValue(value)
        local valueType = type(value)
        
        if valueType == "nil" then
            return "null"
        elseif valueType == "boolean" then
            return value and "true" or "false"
        elseif valueType == "number" then
            return tostring(value)
        elseif valueType == "string" then
            -- Escape special characters
            local escaped = value:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\n", "\\n"):gsub("\r", "\\r"):gsub("\t", "\\t")
            return '"' .. escaped .. '"'
        elseif valueType == "table" then
            return serializeTable(value)
        else
            return "null"
        end
    end
    
    function serializeTable(tbl)
        local isArray = true
        local count = 0
        
        -- Check if table is an array
        for k, v in pairs(tbl) do
            count = count + 1
            if type(k) ~= "number" or k ~= count then
                isArray = false
                break
            end
        end
        
        if isArray and count > 0 then
            -- Serialize as array
            local parts = {}
            for i = 1, count do
                table.insert(parts, serializeValue(tbl[i]))
            end
            return "[" .. table.concat(parts, ",") .. "]"
        else
            -- Serialize as object
            local parts = {}
            for k, v in pairs(tbl) do
                local key = serializeValue(tostring(k))
                local value = serializeValue(v)
                table.insert(parts, key .. ":" .. value)
            end
            return "{" .. table.concat(parts, ",") .. "}"
        end
    end
    
    return serializeTable(playerData)
end

-- Deserialize JSON-like string to PlayerData table
function addon.PlayerData:Deserialize(jsonString)
    if not jsonString or jsonString == "" then
        return self:New()
    end
    
    local pos = 1
    
    local function skipWhitespace()
        while pos <= #jsonString do
            local char = jsonString:sub(pos, pos)
            if char ~= " " and char ~= "\t" and char ~= "\n" and char ~= "\r" then
                break
            end
            pos = pos + 1
        end
    end
    
    local function parseValue()
        skipWhitespace()
        
        local char = jsonString:sub(pos, pos)
        
        if char == "{" then
            return parseObject()
        elseif char == "[" then
            return parseArray()
        elseif char == '"' then
            return parseString()
        elseif char == "t" then
            pos = pos + 4
            return true
        elseif char == "f" then
            pos = pos + 5
            return false
        elseif char == "n" then
            pos = pos + 4
            return nil
        else
            return parseNumber()
        end
    end
    
    function parseObject()
        local obj = {}
        pos = pos + 1 -- skip '{'
        
        skipWhitespace()
        if jsonString:sub(pos, pos) == "}" then
            pos = pos + 1
            return obj
        end
        
        while pos <= #jsonString do
            skipWhitespace()
            
            -- Parse key
            local key = parseString()
            
            skipWhitespace()
            pos = pos + 1 -- skip ':'
            
            -- Parse value
            local value = parseValue()
            
            obj[key] = value
            
            skipWhitespace()
            local nextChar = jsonString:sub(pos, pos)
            if nextChar == "}" then
                pos = pos + 1
                break
            elseif nextChar == "," then
                pos = pos + 1
            end
        end
        
        return obj
    end
    
    function parseArray()
        local arr = {}
        pos = pos + 1 -- skip '['
        
        skipWhitespace()
        if jsonString:sub(pos, pos) == "]" then
            pos = pos + 1
            return arr
        end
        
        while pos <= #jsonString do
            local value = parseValue()
            table.insert(arr, value)
            
            skipWhitespace()
            local nextChar = jsonString:sub(pos, pos)
            if nextChar == "]" then
                pos = pos + 1
                break
            elseif nextChar == "," then
                pos = pos + 1
            end
        end
        
        return arr
    end
    
    function parseString()
        pos = pos + 1 -- skip opening '"'
        local startPos = pos
        local str = ""
        
        while pos <= #jsonString do
            local char = jsonString:sub(pos, pos)
            
            if char == "\\" then
                pos = pos + 1
                local escapeChar = jsonString:sub(pos, pos)
                if escapeChar == "n" then
                    str = str .. "\n"
                elseif escapeChar == "r" then
                    str = str .. "\r"
                elseif escapeChar == "t" then
                    str = str .. "\t"
                elseif escapeChar == "\\" then
                    str = str .. "\\"
                elseif escapeChar == '"' then
                    str = str .. '"'
                else
                    str = str .. escapeChar
                end
                pos = pos + 1
            elseif char == '"' then
                pos = pos + 1
                break
            else
                str = str .. char
                pos = pos + 1
            end
        end
        
        return str
    end
    
    function parseNumber()
        local startPos = pos
        
        while pos <= #jsonString do
            local char = jsonString:sub(pos, pos)
            if char:match("[0-9%.%-eE+]") then
                pos = pos + 1
            else
                break
            end
        end
        
        local numStr = jsonString:sub(startPos, pos - 1)
        return tonumber(numStr)
    end
    
    return parseValue()
end
