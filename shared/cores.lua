---------------------------------------------------------------
-- Known framework descriptors used by auto-detection.
-- Each entry describes how to resolve the core object.
---------------------------------------------------------------

Cores = {
    {
        Name          = "QBCore",
        ResourceName  = "qb-core",
        GetFramework  = function()
            return exports["qb-core"]:GetCoreObject()
        end,
    },
    {
        Name          = "QBXCore",
        ResourceName  = "qbx_core",
        GetFramework  = function()
            -- qbx_core exposes the qb-core API via GetCoreObject for compat,
            -- but newer builds expose it directly. Try both safely.
            local ok, obj = pcall(function()
                return exports["qbx_core"]:GetCoreObject()
            end)
            if ok and obj then return obj end
            return nil
        end,
    },
    {
        Name          = "ESX",
        ResourceName  = "es_extended",
        GetFramework  = function()
            local ok, obj = pcall(function()
                return exports["es_extended"]:getSharedObject()
            end)
            if ok and obj then return obj end
            return nil
        end,
    },
}