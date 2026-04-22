---------------------------------------------------------------
-- Client-side inventory bridge
-- Detects the active inventory system and exposes HasItem(name).
---------------------------------------------------------------

Inventory = {
    Name  = nil,   -- resolved inventory resource name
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

    if forced ~= "auto" then
        if Utils.IsResourceRunning(forced) then
            Inventory.Name = forced
            return
        end
        -- forced but not running -> fall through to auto
    end

    for _, res in ipairs(CANDIDATES) do
        if Utils.IsResourceRunning(res) then
            Inventory.Name = res
            return
        end
    end

    -- If none detected, fall back to framework-default inventory behavior.
    Inventory.Name = "framework"
end

CreateThread(function()
    Framework.WaitReady()
    resolveInventory()
    Inventory.Ready = true
    Utils.Log("INFO", ("Inventory detected: %s"):format(Inventory.Name or "unknown"))
end)

local function hasItemOx(name)
    local ok, items = pcall(function() return exports.ox_inventory:Search("count", name) end)
    if ok and type(items) == "number" then
        return items > 0
    end
    -- Fallback: iterate GetPlayerItems
    local ok2, list = pcall(function() return exports.ox_inventory:GetPlayerItems() end)
    if ok2 and type(list) == "table" then
        for _, v in pairs(list) do
            if v and v.name == name and (v.count or v.amount or 0) > 0 then
                return true
            end
        end
    end
    return false
end

local function hasItemQs(name)
    local ok, list = pcall(function() return exports["qs-inventory"]:getUserInventory() end)
    if ok and type(list) == "table" then
        for _, v in pairs(list) do
            if v and v.name == name and (v.amount or v.count or 0) > 0 then
                return true
            end
        end
    end
    return false
end

local function hasItemFromTable(items, name)
    if type(items) ~= "table" then return false end
    for _, item in pairs(items) do
        if type(item) == "table" and item.name == name then
            local count = item.count or item.amount or 0
            if count > 0 then return true end
        end
    end
    return false
end

local function hasItemFramework(name)
    if Framework.IsQB() then
        local data = Framework.GetPlayerData()
        if data and data.items then
            return hasItemFromTable(data.items, name)
        end
    elseif Framework.IsESX() then
        if not Framework.Object then return false end
        -- ESX inventory via xPlayer
        local ok, xp = pcall(function() return Framework.Object.GetPlayerData() end)
        if ok and xp and xp.inventory then
            return hasItemFromTable(xp.inventory, name)
        end
        -- Or via SearchInventory (some ESX versions)
        local ok2, count = pcall(function() return Framework.Object.SearchInventory(name, 1) end)
        if ok2 and type(count) == "number" then
            return count >= 1
        end
    end
    return false
end

function Inventory.HasItem(name)
    name = name or Config.RadioItem
    if not name then return false end

    -- Standalone: always true (no inventory check)
    if Inventory.Name == "standalone" then return true end

    -- ox_inventory is the most popular and takes priority when present
    if Inventory.Name == "ox_inventory" then
        return hasItemOx(name)
    end

    if Inventory.Name == "qs-inventory" then
        return hasItemQs(name)
    end

    -- For qb-inventory, ps-inventory, codem, tgiann, origen, core_inventory
    -- we read from the framework's player data (they share the QBCore items layout).
    if Inventory.Name == "qb-inventory"
        or Inventory.Name == "ps-inventory"
        or Inventory.Name == "codem-inventory"
        or Inventory.Name == "tgiann-inventory"
        or Inventory.Name == "origen_inventory"
        or Inventory.Name == "core_inventory"
    then
        return hasItemFramework(name)
    end

    if Inventory.Name == "esx_inventory" then
        return hasItemFramework(name)
    end

    -- framework-default
    return hasItemFramework(name)
end

-- Legacy free function used elsewhere in the codebase
function DoRadioCheck()
    return Inventory.HasItem(Config.RadioItem)
end