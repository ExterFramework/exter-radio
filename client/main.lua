---------------------------------------------------------------
-- EXTER-RADIO client main
-- Handles UI, animations, channel joining/leaving, and NUI.
---------------------------------------------------------------

local radioMenu   = false
onRadio           = false
RadioChannel      = 0
local RadioVolume = 30
local radioProp   = nil

---------------------------------------------------------------
-- Helpers
---------------------------------------------------------------

function Round(value, numDecimalPlaces)
    return Utils.Round(value, numDecimalPlaces)
end

local function playCloseSound()
    if Utils.IsResourceRunning("InteractSound") then
        TriggerEvent("InteractSound_CL:PlayOnOne", "click", 0.6)
    end
end

local function loadAnimDict(dict)
    if HasAnimDictLoaded(dict) then return end
    RequestAnimDict(dict)
    local timeout = GetGameTimer() + 3000
    while not HasAnimDictLoaded(dict) and GetGameTimer() < timeout do
        Wait(10)
    end
end

-- Expose loader for retro-compat
function LoadAnimDict(dict) loadAnimDict(dict) end

---------------------------------------------------------------
-- Animation / prop
---------------------------------------------------------------

local function toggleRadioAnimation(state)
    if not Config.UseAnimation then return end
    local ped = PlayerPedId()
    loadAnimDict("cellphone@")

    if state then
        TaskPlayAnim(ped, "cellphone@", "cellphone_text_read_base", 2.0, 3.0, -1, 49, 0, false, false, false)
        if radioProp and DoesEntityExist(radioProp) then
            DeleteEntity(radioProp)
            radioProp = nil
        end
        radioProp = CreateObject(`prop_cs_hand_radio`, 1.0, 1.0, 1.0, true, true, false)
        AttachEntityToEntity(
            radioProp, ped, GetPedBoneIndex(ped, 57005),
            0.14, 0.01, -0.02, 110.0, 120.0, -15.0,
            true, true, false, true, 2, true
        )
    else
        StopAnimTask(ped, "cellphone@", "cellphone_text_read_base", 1.0)
        ClearPedTasks(ped)
        if radioProp and DoesEntityExist(radioProp) then
            DeleteEntity(radioProp)
            radioProp = nil
        end
    end
end

---------------------------------------------------------------
-- Radio logic
---------------------------------------------------------------

local function canJoinChannel(channel)
    local restricted = Config.RestrictedChannels and Config.RestrictedChannels[channel]
    if not restricted then return true end

    -- Standalone: restricted channels cannot be entered (no job system).
    if Framework.IsStandalone() then return false end

    local job = Framework.GetPlayerJob() or {}
    if not restricted[job.name] then return false end

    if Framework.IsQB() then
        return job.onduty == true
    end
    -- ESX: onduty not required
    return true
end

local function formatChannel(channel)
    local parts = Utils.SplitStr(tostring(channel), ".")
    if parts[2] and parts[2] ~= "" then
        return tostring(channel)
    end
    return tostring(channel) .. ".00"
end

local function connectToRadio(channel)
    RadioChannel = channel
    onRadio = true

    Voice.SetRadioChannel(channel)

    if Config.UseExterHud and Utils.IsResourceRunning("exter-hud") then
        pcall(function() exports["exter-hud"]:radioenter(true, channel) end)
    end

    Framework.Notify(("You are now connected to: %s MHz"):format(formatChannel(channel)), "success")
end

function leaveRadio()
    playCloseSound()
    RadioChannel = 0
    onRadio = false

    Voice.LeaveRadio()

    if Config.UseExterHud and Utils.IsResourceRunning("exter-hud") then
        pcall(function() exports["exter-hud"]:radioenter(false) end)
    end

    Framework.Notify("You left the channel.", "error")
end

local function handleJoinRequest(rawChannel)
    local channel = Utils.SafeNumber(rawChannel)
    if not channel then
        Framework.Notify("This frequency is not available.", "error")
        return
    end
    if channel <= 0 or channel > (Config.MaxFrequency or 500) then
        Framework.Notify("This frequency is not available.", "error")
        return
    end
    if channel == RadioChannel then
        Framework.Notify("You're already connected to this channel.", "error")
        return
    end
    if not canJoinChannel(channel) then
        Framework.Notify("You can not connect to this signal!", "error")
        return
    end
    connectToRadio(channel)
end

local function toggleRadio(toggle)
    radioMenu = toggle and true or false
    SetNuiFocus(radioMenu, radioMenu)
    if radioMenu then
        toggleRadioAnimation(true)
        SendNUIMessage({
            action = "openRadio",
            volume = RadioVolume,
            max    = Config.MaxFrequency or 500,
        })
    else
        toggleRadioAnimation(false)
        SendNUIMessage({ action = "closeRadio" })
    end
end

local function IsRadioOn()
    return onRadio
end

---------------------------------------------------------------
-- Exports (public API)
---------------------------------------------------------------

exports("IsRadioOn",     IsRadioOn)
exports("GetChannel",    function() return RadioChannel end)
exports("JoinChannel",   function(ch) handleJoinRequest(ch) end)
exports("LeaveChannel",  function() if onRadio then leaveRadio() end end)
exports("OpenRadio",     function()
    if not DoRadioCheck() then
        Framework.Notify("You don't have a radio.", "error")
        return
    end
    toggleRadio(true)
end)

---------------------------------------------------------------
-- Events
---------------------------------------------------------------

RegisterNetEvent("exter-radio:client:use", function()
    if not DoRadioCheck() then
        Framework.Notify("You don't have a radio.", "error")
        return
    end
    toggleRadio(not radioMenu)
end)

-- legacy event name used by the original script
RegisterNetEvent("exter-radio:use:client", function()
    TriggerEvent("exter-radio:client:use")
end)

RegisterNetEvent("qb-radio:onRadioDrop", function()
    if RadioChannel ~= 0 then leaveRadio() end
end)

AddEventHandler("onResourceStop", function(resource)
    if GetCurrentResourceName() ~= resource then return end
    if RadioChannel ~= 0 then pcall(leaveRadio) end
    if radioMenu then pcall(toggleRadio, false) end
    if radioProp and DoesEntityExist(radioProp) then
        DeleteEntity(radioProp)
        radioProp = nil
    end
end)

---------------------------------------------------------------
-- Volume persistence
---------------------------------------------------------------

CreateThread(function()
    local volumeData = GetResourceKvpString("volume-exter-radio")
    if volumeData then
        local n = tonumber(volumeData)
        if n and n >= 1 and n <= 100 then
            RadioVolume = Utils.Round(n)
        end
    end
end)

---------------------------------------------------------------
-- Command
---------------------------------------------------------------

if Config.Command and Config.Command ~= "" then
    RegisterCommand(Config.Command, function()
        TriggerEvent("exter-radio:client:use")
    end, false)
end

---------------------------------------------------------------
-- NUI callbacks
---------------------------------------------------------------

RegisterNUICallback("callback", function(data, cb)
    data = data or {}
    if data.action == "nuiFocus" then
        SetNuiFocus(false, false)
        toggleRadio(false)

    elseif data.action == "powerOff" then
        if RadioChannel ~= 0 then leaveRadio() end

    elseif data.action == "volumeDown" then
        if RadioVolume > 1 then
            RadioVolume = RadioVolume - 1
            Voice.SetVolume(RadioVolume)
            SendNUIMessage({ action = "updateVolume", volume = RadioVolume })
            SetResourceKvp("volume-exter-radio", tostring(RadioVolume))
        end

    elseif data.action == "volumeUp" then
        if RadioVolume < 100 then
            RadioVolume = RadioVolume + 1
            Voice.SetVolume(RadioVolume)
            SendNUIMessage({ action = "updateVolume", volume = RadioVolume })
            SetResourceKvp("volume-exter-radio", tostring(RadioVolume))
        end

    elseif data.action == "joinRadio" then
        handleJoinRequest(data.channel)
    end

    cb and cb("ok")
end)

---------------------------------------------------------------
-- Public join events (retain legacy naming)
---------------------------------------------------------------

CreateThread(function()
    for channel, _ in pairs(Config.RestrictedChannels or {}) do
        local evt = "qb-radio:joinRadioChannel:client-" .. tostring(channel)
        RegisterNetEvent(evt, function()
            if not DoRadioCheck() then
                Framework.Notify("You don't have a radio.", "error")
                return
            end
            handleJoinRequest(channel)
        end)
    end
end)