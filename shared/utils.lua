---------------------------------------------------------------
-- Small shared helpers
---------------------------------------------------------------

Utils = {}

function Utils.IsResourceRunning(name)
    if not name or name == "" then return false end
    local state = GetResourceState(name)
    return state == "starting" or state == "started"
end

function Utils.Round(value, numDecimalPlaces)
    value = tonumber(value) or 0
    if not numDecimalPlaces then return math.floor(value + 0.5) end
    local power = 10 ^ numDecimalPlaces
    return math.floor((value * power) + 0.5) / power
end

function Utils.SplitStr(inputstr, sep)
    if inputstr == nil then return {} end
    sep = sep or "%s"
    local t = {}
    for str in string.gmatch(tostring(inputstr), "([^" .. sep .. "]+)") do
        t[#t + 1] = str
    end
    return t
end

function Utils.SafeNumber(value)
    local n = tonumber(value)
    if n == nil or n ~= n then return nil end -- NaN check
    return n
end

function Utils.Trim(s)
    if not s then return "" end
    return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

function Utils.Log(level, msg)
    level = level or "INFO"
    print(("[exter-radio][%s] %s"):format(level, tostring(msg)))
end