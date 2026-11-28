-- Load Folio's Lua DSL and serialize the collected settings for QML.
local config = {}

local function isArray(value)
    local count = 0
    for key in pairs(value) do
        if type(key) ~= "number" or key < 1 or key % 1 ~= 0 then return false end
        count = count + 1
    end
    if count == 0 then return false end
    for i = 1, count do
        if value[i] == nil then return false end
    end
    return true
end

local function merge(target, source)
    if type(source) ~= "table" then error("fl.config expects a table") end
    for key, value in pairs(source) do
        if type(key) ~= "string" then error("config keys must be strings") end
        local current = target[key]
        if type(value) == "table" and type(current) == "table"
                and not isArray(value) and not isArray(current) then
            merge(current, value)
        else
            target[key] = value
        end
    end
end

fl = {
    config = function(options)
        merge(config, options)
    end,
}

local loaded, problem = pcall(dofile, arg[1])
if not loaded then
    io.stderr:write("Folio config: ", tostring(problem), "\n")
    os.exit(1)
end

local function quote(value)
    return '"' .. value:gsub('[%z\1-\31\\"]', function(char)
        local escapes = {
            ['"'] = '\\"', ['\\'] = '\\\\', ['\b'] = '\\b',
            ['\f'] = '\\f', ['\n'] = '\\n', ['\r'] = '\\r', ['\t'] = '\\t',
        }
        return escapes[char] or string.format('\\u%04x', char:byte())
    end) .. '"'
end

local function encode(value)
    local kind = type(value)
    if kind == "nil" then return "null" end
    if kind == "boolean" then return value and "true" or "false" end
    if kind == "number" then
        if value ~= value or value == math.huge or value == -math.huge then return "null" end
        return tostring(value)
    end
    if kind == "string" then return quote(value) end
    if kind ~= "table" then error("unsupported config value: " .. kind) end

    local items = {}
    if isArray(value) then
        for i = 1, #value do items[#items + 1] = encode(value[i]) end
        return "[" .. table.concat(items, ",") .. "]"
    end
    for key, item in pairs(value) do
        if type(key) ~= "string" then error("config object keys must be strings") end
        items[#items + 1] = quote(key) .. ":" .. encode(item)
    end
    return "{" .. table.concat(items, ",") .. "}"
end

local encoded, result = pcall(encode, config)
if not encoded then
    io.stderr:write("Folio config: ", tostring(result), "\n")
    os.exit(1)
end
io.write(result)
