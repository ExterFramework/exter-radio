---------------------------------------------------------------
-- Client-side framework bridge
-- Provides a normalized API on top of QBCore / Qbox / ESX / Standalone.
---------------------------------------------------------------

Framework = {
    Name   = nil,   -- "qb-core" | "qbx_core" | "es_extended" | "standalone"
    Object = nil,   -- the core object (nil for standalone)
    Ready  = false,
}

-- Back-compat aliases (legacy code used CoreName / Core)
Core     = nil
CoreName = nil
CoreReady = false

local function resolveFramework()
    local forced = Config.Framework or "auto"
    if forced == "standalone" then
        Framework.Name   = "standalone"
        Framework.Object = nil
        Framework.Ready  = true
        return
    end

    if forced ~= "auto" then
        for _, entry in ipairs(Cores) do
            if entry.ResourceName == forced and Utils.IsResourceRunning(entry.ResourceName) then
                local obj = entry.GetFramework()
                if obj then
                    Framework.Name   = entry.ResourceName
                    Framework.Object = obj
                    Framework.Ready  = true
                    return
                end
            end
        end
    end

    -- auto-detect
    for _, entry in ipairs(Cores) do
        if Utils.IsResourceRunning(entry.ResourceName) then
            local ok, obj = pcall(entry.GetFramework)
            if ok and obj then
                Framework.Name   = entry.ResourceName
                Framework.Object = obj
                Framework.Ready  = true
                return
            end
        end
    end

    -- fallback
    Framework.Name   = "standalone"
    Framework.Object = nil
    Framework.Ready  = true
end

CreateThread(function()
    local tries = 0
    while not Framework.Ready and tries < 200 do
        resolveFramework()
        if Framework.Ready and Framework.Name ~= "standalone" then break end
        -- For standalone, also wait briefly to let frameworks start
        if Framework.Ready and Framework.Name == "standalone" and tries > 50 then break end
        tries = tries + 1
        Wait(100)
    end

    -- publish legacy aliases
    Core      = Framework.Object
    CoreName  = Framework.Name
    CoreReady = Framework.Ready

    Utils.Log("INFO", ("Framework detected: %s"):format(Framework.Name or "unknown"))
end)

function Framework.IsQB()
    return Framework.Name == "qb-core" or Framework.Name == "qbx_core"
end

function Framework.IsESX()
    return Framework.Name == "es_extended"
end

function Framework.IsStandalone()
    return Framework.Name == "standalone"
end

function Framework.WaitReady()
    while not Framework.Ready do Wait(50) end
end

---------------------------------------------------------------
-- Player data helpers
---------------------------------------------------------------

function Framework.GetPlayerData()
    if Framework.IsQB() then
        return Framework.Object and Framework.Object.Functions
            and Framework.Object.Functions.GetPlayerData() or {}
    elseif Framework.IsESX() then
        return Framework.Object and Framework.Object.GetPlayerData() or {}
    end
    return {}
end

function Framework.GetPlayerJob()
    local data = Framework.GetPlayerData()
    if not data then return { name = "unemployed", onduty = false } end
    local job = data.job
    if not job then return { name = "unemployed", onduty = false } end
    -- normalize
    if job.onduty == nil then job.onduty = true end -- ESX has no onduty natively
    job.name = job.name or "unemployed"
    return job
end

function Framework.IsPlayerLoaded()
    if Framework.IsESX() then
        local ok, res = pcall(function() return Framework.Object.IsPlayerLoaded() end)
        return ok and res or false
    end
    -- QB / standalone
    local data = Framework.GetPlayerData()
    return data ~= nil and (Framework.IsStandalone() or next(data) ~= nil)
end

---------------------------------------------------------------
-- Notifications
---------------------------------------------------------------

local function oxLibNotify(text, ntype)
    if Utils.IsResourceRunning("ox_lib") then
        exports.ox_lib:notify({
            title       = "Radio",
            description = text,
            type        = ntype == "error" and "error" or (ntype == "success" and "success" or "inform"),
        })
        return true
    end
    return false
end

local function okokNotify(text, ntype)
    if Utils.IsResourceRunning("okokNotify") then
        exports["okokNotify"]:Alert("Radio", text, 4000, ntype or "info")
        return true
    end
    return false
end

function Framework.Notify(text, ntype, length)
    length = length or 4000

    if Config.Notify == "ox_lib" and oxLibNotify(text, ntype) then return end
    if Config.Notify == "okok" and okokNotify(text, ntype) then return end

    if Config.Notify == "auto" then
        if Framework.IsQB() and Framework.Object and Framework.Object.Functions then
            Framework.Object.Functions.Notify(text, ntype or "primary", length)
            return
        elseif Framework.IsESX() and Framework.Object then
            Framework.Object.ShowNotification(text)
            return
        end
    end

    -- fallback
    if oxLibNotify(text, ntype) then return end
    if okokNotify(text, ntype) then return end

    -- last resort
    SetNotificationTextEntry("STRING")
    AddTextComponentString(text)
    DrawNotification(false, true)
end

-- Back-compat free function (legacy code)
function Notify(text, arg2, arg3)
    -- legacy signature from original: Notify(text, length, type) OR Notify(text, type)
    local ntype, length
    if type(arg2) == "number" then
        length = arg2; ntype = arg3
    else
        ntype = arg2; length = arg3
    end
    Framework.Notify(text, ntype, length)
end

function GetPlayerJob()
    return Framework.GetPlayerJob()
end

function GetPlayerData()
    return Framework.GetPlayerData()
end