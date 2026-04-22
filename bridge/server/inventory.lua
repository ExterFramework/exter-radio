---------------------------------------------------------------
-- Server-side inventory bridge
-- Responsible for registering the radio item as usable across
-- every supported inventory / framework combination.
---------------------------------------------------------------

Inventory = {
    Name  = nil,
    Ready = false,
}

local CANDIDATES = {
    "ox_inventory",
    "qs-inventory",
    "ps-inventory",
    "qb-inventory",
    "codem-inventory",
    "tgiann-inventory",
    "origen_inventory",
    "core_inventory",
    "esx_inventory",
}

local function resolveInventory()
    local forced = Config.Inventory or "auto"
    if forced == "standalone" then
        Inventory.Name = "standalone"
        return
    end
    if forced ~= "auto" and Utils.IsResourceRunning(forced) then
        Inventory.Name = forced
        return
    end
    for _, res in ipairs(CANDIDATES) do
        if Utils.IsResourceRunning(res) then
            Inventory.Name = res
            return
        end
    end
    Inventory.Name = "framework"
end

CreateThread(function()
    Framework.WaitReady()
    resolveInventory()
    Inventory.Ready = true
    Utils.Log("INFO", ("[SV] Inventory detected: %s"):format(Inventory.Name or "unknown"))
end)

---------------------------------------------------------------
-- Register the usable item across all supported stacks
---------------------------------------------------------------

local registered = false

local function onUse(source)
    TriggerClientEvent("exter-radio:client:use", source)
end

local function registerQB(name)
    if not (Framework.Object and Framework.Object.Functions and Framework.Object.Functions.CreateUseableItem) then
        return false
    end
    Framework.Object.Functions.CreateUseableItem(name, function(source)
        onUse(source)
    end)
    return true
end

local function registerESX(name)
    if not (Framework.Object and Framework.Object.RegisterUsableItem) then
        return false
    end
    Framework.Object.RegisterUsableItem(name, function(source)
        onUse(source)
    end)
    return true
end

local function registerOx(name)
    if not Utils.IsResourceRunning("ox_inventory") then return false end
    -- ox_inventory uses its own usable item registration
    local ok = pcall(function()
        exports.ox_inventory:registerHook("usingItem", function(payload)
            if payload and payload.item and payload.item.name == name then
                onUse(payload.source)
                return false -- cancel default use animation
            end
        end, { itemFilter = { [name] = true } })
    end)
    if ok then return true end

    -- Some ox_inventory builds use "Items()" + onUse metadata only via items.lua.
    -- We still register a fallback so triggering the client event works:
    AddEventHandler("ox_inventory:usedItem", function(payload, slot, _source)
        local src = _source or source
        if payload and payload.name == name then onUse(src) end
    end)
    return true
end

function Inventory.RegisterUsable(name)
    if registered then return end
    registered = true

    Framework.WaitReady()

    -- Always try framework registration (works with qb/qs/ps/etc. too because
    -- they piggyback on the framework's usable item system).
    if Framework.IsQB() then
        registerQB(name)
    elseif Framework.IsESX() then
        registerESX(name)
    end

    -- Additionally register with ox_inventory if active
    if Utils.IsResourceRunning("ox_inventory") then
        registerOx(name)
    end

    -- qs-inventory reuses the framework usable-item API on ESX/QB so we're done.
    Utils.Log("INFO", ("[SV] Radio item '%s' registered as usable."):format(name))
end