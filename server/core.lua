---------------------------------------------------------------
-- EXTER-RADIO server core
-- Back-compat helper functions (thin wrappers around Framework.*).
---------------------------------------------------------------

function RegisterUseableItem(name)
    Framework.WaitReady()
    while not Inventory.Ready do Wait(50) end
    Inventory.RegisterUsable(name)
end