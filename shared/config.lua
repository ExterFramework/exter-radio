---------------------------------------------------------------
-- EXTER-RADIO Configuration
-- Fully modular config for multi-framework & multi-inventory.
---------------------------------------------------------------

Config = {}

-----------------------------------------------------------------
-- General
-----------------------------------------------------------------

-- If true, periodically verify the player still has the radio item.
-- If the item is lost, the player will automatically leave the channel.
Config.ItemCheckLoop   = true
Config.ItemCheckTick   = 5000 -- ms

-- The inventory item name used as the radio
Config.RadioItem       = "radio"

-- Maximum selectable frequency (MHz)
Config.MaxFrequency    = 500

-- Command to open the radio UI (in addition to using the item)
Config.Command         = "radio"

-- Enable animation + prop when using the radio
Config.UseAnimation    = true

-----------------------------------------------------------------
-- Framework (auto-detect by default)
--   "auto"       -> auto-detect QBCore / ESX / Qbox / Standalone
--   "qb-core"    -> force QBCore
--   "qbx_core"   -> force Qbox
--   "es_extended"-> force ESX
--   "standalone" -> no framework (everyone can use the radio)
-----------------------------------------------------------------
Config.Framework       = "auto"

-----------------------------------------------------------------
-- Inventory (auto-detect by default)
--   "auto", "ox_inventory", "qb-inventory", "qs-inventory",
--   "ps-inventory", "core_inventory", "esx_inventory",
--   "codem-inventory", "tgiann-inventory", "origen_inventory",
--   "standalone"
-----------------------------------------------------------------
Config.Inventory       = "auto"

-----------------------------------------------------------------
-- Voice System
--   "auto", "pma-voice", "saltychat", "mumble-voip"
-----------------------------------------------------------------
Config.VoiceSystem     = "auto"

-----------------------------------------------------------------
-- Notifications
--   "auto"   -> use the detected framework's notify
--   "ox_lib" -> use ox_lib notifications
--   "okok"   -> use okokNotify
--   "custom" -> implement your own in bridge/client/framework.lua
-----------------------------------------------------------------
Config.Notify          = "auto"

-----------------------------------------------------------------
-- Integration toggles
-----------------------------------------------------------------
-- If you use exter-hud (original integration), set this to true.
-- It will call exports['exter-hud']:radioenter(...)
Config.UseExterHud     = false

-----------------------------------------------------------------
-- Restricted channels
-- Keyed by channel number. Value is a table of job names allowed
-- to join that channel. For QB/Qbox the player MUST be onduty.
-- For ESX the onduty flag is ignored (ESX has no native onduty).
-----------------------------------------------------------------
Config.RestrictedChannels = {
    [1]  = { police = true, ambulance = true },
    [2]  = { police = true, ambulance = true },
    [3]  = { police = true, ambulance = true },
    [4]  = { police = true, ambulance = true },
    [5]  = { police = true, ambulance = true },
    [6]  = { police = true, ambulance = true },
    [7]  = { police = true, ambulance = true },
    [8]  = { police = true, ambulance = true },
    [9]  = { police = true, ambulance = true },
    [10] = { police = true, ambulance = true },
}

-----------------------------------------------------------------
-- Internal / do not touch
-----------------------------------------------------------------
Config.ServerCallbacks = {}