---------------------------------------------------------------
-- Server-side framework bridge
---------------------------------------------------------------

Framework = {
    Name   = nil,
    Object = nil,
    Ready  = false,
}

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

    Framework.Name   = "standalone"
    Framework.Object = nil
    Framework.Ready  = true
end

CreateThread(function()
    local tries = 0
    while not Framework.Ready and tries < 200 do
        resolveFramework()
        if Framework.Ready and Framework.Name ~= "standalone" then break end
        if Framework.Ready and Framework.Name == "standalone" and tries > 50 then break end
        tries = tries + 1
        Wait(100)
    end

    Core      = Framework.Object
    CoreName  = Framework.Name
    CoreReady = Framework.Ready

    Utils.Log("INFO", ("[SV] Framework detected: %s"):format(Framework.Name or "unknown"))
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
-- Player resolution
---------------------------------------------------------------

function Framework.GetPlayer(source)
    if not source then return nil end
    if Framework.IsQB() and Framework.Object and Framework.Object.Functions then
        return Framework.Object.Functions.GetPlayer(source)
    elseif Framework.IsESX() and Framework.Object then
        return Framework.Object.GetPlayerFromId(source)
    end
    return nil
end

function Framework.GetPlayerJob(source)
    local p = Framework.GetPlayer(source)
    if not p then return { name = "unemployed", onduty = false } end
    if Framework.IsQB() then
        local job = p.PlayerData and p.PlayerData.job or {}
        job.name   = job.name or "unemployed"
        job.onduty = job.onduty == nil and false or job.onduty
        return job
    elseif Framework.IsESX() then
        local job = p.job or {}
        job.name   = job.name or "unemployed"
        if job.onduty == nil then job.onduty = true end
        return job
    end
    return { name = "unemployed", onduty = false }
end

function Framework.GetCharName(source)
    local p = Framework.GetPlayer(source)
    if not p then return ("Player-%s"):format(tostring(source)) end
    if Framework.IsQB() and p.PlayerData and p.PlayerData.charinfo then
        local ci = p.PlayerData.charinfo
        return ("%s %s"):format(ci.firstname or "", ci.lastname or "")
    elseif Framework.IsESX() and p.getName then
        return p.getName()
    end
    return GetPlayerName(source) or ("Player-%s"):format(source)
end

-- Legacy free-function aliases
function GetPlayer(source)     return Framework.GetPlayer(source) end
function GetPlayerJob(source)  return Framework.GetPlayerJob(source) end
function GetCharName(source)   return Framework.GetCharName(source) end

---------------------------------------------------------------
-- Notify
---------------------------------------------------------------

function Framework.Notify(source, text, ntype, length)
    length = length or 4000
    if Config.Notify == "ox_lib" and Utils.IsResourceRunning("ox_lib") then
        TriggerClientEvent("ox_lib:notify", source, {
            title = "Radio", description = text,
            type = ntype == "error" and "error" or (ntype == "success" and "success" or "inform"),
        })
        return
    end

    if Framework.IsQB() and Framework.Object and Framework.Object.Functions then
        Framework.Object.Functions.Notify(source, text, ntype or "primary", length)
        return
    elseif Framework.IsESX() then
        local p = Framework.GetPlayer(source)
        if p and p.showNotification then p.showNotification(text) end
        return
    end

    -- standalone / fallback
    TriggerClientEvent("chat:addMessage", source, {
        color = {255, 160, 0}, multiline = true, args = { "Radio", text },
    })
end

function Notify(source, text, arg3, arg4)
    local ntype, length
    if type(arg3) == "number" then
        length = arg3; ntype = arg4
    else
        ntype = arg3; length = arg4
    end
    Framework.Notify(source, text, ntype, length)
end