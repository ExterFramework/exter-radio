---------------------------------------------------------------
-- EXTER-RADIO client core
-- Handles player-data sync, item-check loop, and legacy events.
---------------------------------------------------------------

PlayerData = {}

---------------------------------------------------------------
-- Server callbacks (legacy API kept for compatibility)
---------------------------------------------------------------

function TriggerCallback(name, cb, ...)
    Config.ServerCallbacks = Config.ServerCallbacks or {}
    Config.ServerCallbacks[name] = cb
    TriggerServerEvent("exter-radio:server:triggerCallback", name, ...)
end

RegisterNetEvent("exter-radio:client:triggerCallback", function(name, ...)
    if Config.ServerCallbacks and Config.ServerCallbacks[name] then
        Config.ServerCallbacks[name](...)
        Config.ServerCallbacks[name] = nil
    end
end)

---------------------------------------------------------------
-- Player data sync
---------------------------------------------------------------

local function refreshPlayerData()
    PlayerData = Framework.GetPlayerData() or {}
end

RegisterNetEvent("QBCore:Client:OnPlayerLoaded", function()
    refreshPlayerData()
end)

RegisterNetEvent("QBCore:Client:OnPlayerUnload", function()
    PlayerData = {}
    if onRadio and RadioChannel ~= 0 and leaveRadio then leaveRadio() end
end)

RegisterNetEvent("QBCore:Player:SetPlayerData", function(val)
    PlayerData = val or {}
end)

RegisterNetEvent("esx:playerLoaded", function(xPlayer)
    PlayerData = xPlayer or {}
end)

RegisterNetEvent("esx:setJob", function(job)
    if PlayerData then PlayerData.job = job end
end)

AddEventHandler("onResourceStart", function(resource)
    if GetCurrentResourceName() ~= resource then return end
    CreateThread(function()
        Framework.WaitReady()
        refreshPlayerData()
    end)
end)

---------------------------------------------------------------
-- Item-check loop
---------------------------------------------------------------

CreateThread(function()
    Framework.WaitReady()
    while not Inventory.Ready do Wait(100) end

    if not Config.ItemCheckLoop then return end

    while true do
        Wait(Config.ItemCheckTick or 5000)
        if onRadio and leaveRadio then
            local hasRadio = Inventory.HasItem(Config.RadioItem)

            -- Check incapacitated state for QB
            local incapacitated = false
            if Framework.IsQB() then
                local md = PlayerData and PlayerData.metadata or {}
                if md.isdead or md.inlaststand then incapacitated = true end
            end

            if not hasRadio or incapacitated then
                if RadioChannel ~= 0 then leaveRadio() end
            end
        end
    end
end)