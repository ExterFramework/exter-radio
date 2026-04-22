---------------------------------------------------------------
-- EXTER-RADIO server main entry-point
---------------------------------------------------------------

CreateThread(function()
    Framework.WaitReady()
    RegisterUseableItem(Config.RadioItem)

    -- pma-voice restricted channel guard
    if Voice and false then end -- Voice bridge is client-side only, skip.

    if Utils.IsResourceRunning("pma-voice") and (Config.VoiceSystem == "auto" or Config.VoiceSystem == "pma-voice") then
        for channel, cfg in pairs(Config.RestrictedChannels or {}) do
            local ok, err = pcall(function()
                exports["pma-voice"]:addChannelCheck(channel, function(source)
                    local job = Framework.GetPlayerJob(source)
                    if not job or not cfg[job.name] then return false end
                    if Framework.IsESX() then
                        return true
                    end
                    return job.onduty == true
                end)
            end)
            if not ok then
                Utils.Log("WARN", ("addChannelCheck failed for ch %s: %s"):format(channel, tostring(err)))
            end
        end
    end
end)

---------------------------------------------------------------
-- Server callbacks
---------------------------------------------------------------

RegisterNetEvent("exter-radio:server:triggerCallback", function(name, ...)
    local src = source
    -- No built-in callbacks yet; placeholder for future extensions.
    TriggerClientEvent("exter-radio:client:triggerCallback", src, name)
end)