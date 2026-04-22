---------------------------------------------------------------
-- Client-side voice system bridge
---------------------------------------------------------------

Voice = {
    Name  = nil, -- "pma-voice" | "saltychat" | "mumble-voip" | "none"
    Ready = false,
}

local function resolveVoice()
    local forced = Config.VoiceSystem or "auto"
    if forced ~= "auto" then
        Voice.Name = forced
        return
    end

    if Utils.IsResourceRunning("pma-voice") then
        Voice.Name = "pma-voice"
    elseif Utils.IsResourceRunning("saltychat") then
        Voice.Name = "saltychat"
    elseif Utils.IsResourceRunning("mumble-voip") then
        Voice.Name = "mumble-voip"
    else
        Voice.Name = "none"
    end
end

CreateThread(function()
    resolveVoice()
    Voice.Ready = true
    Utils.Log("INFO", ("Voice system: %s"):format(Voice.Name))
end)

local function safeExport(resource, method, ...)
    if not Utils.IsResourceRunning(resource) then return end
    local ok, err = pcall(function(...) exports[resource][method](exports[resource], ...) end, ...)
    if not ok then
        Utils.Log("WARN", ("voice export %s:%s failed: %s"):format(resource, method, tostring(err)))
    end
end

function Voice.SetRadioChannel(channel)
    channel = tonumber(channel) or 0
    if Voice.Name == "pma-voice" then
        safeExport("pma-voice", "setVoiceProperty", "radioEnabled", channel ~= 0)
        safeExport("pma-voice", "setRadioChannel", channel)
    elseif Voice.Name == "saltychat" then
        safeExport("saltychat", "SetRadioChannel", channel == 0 and "" or tostring(channel), true)
    elseif Voice.Name == "mumble-voip" then
        -- Basic mumble handling: use channel number as subchannel
        if channel == 0 then
            NetworkSetVoiceChannel(-1)
        else
            NetworkSetVoiceChannel(channel)
        end
    end
end

function Voice.LeaveRadio()
    if Voice.Name == "pma-voice" then
        safeExport("pma-voice", "removePlayerFromRadio")
        safeExport("pma-voice", "setVoiceProperty", "radioEnabled", false)
    elseif Voice.Name == "saltychat" then
        safeExport("saltychat", "SetRadioChannel", "", true)
    elseif Voice.Name == "mumble-voip" then
        NetworkClearVoiceChannel()
    end
end

function Voice.SetVolume(volume)
    volume = tonumber(volume) or 50
    if Voice.Name == "pma-voice" then
        safeExport("pma-voice", "setRadioVolume", volume)
    elseif Voice.Name == "saltychat" then
        safeExport("saltychat", "SetRadioVolume", volume)
    end
end