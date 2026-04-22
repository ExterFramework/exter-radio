# EXTER-RADIO 📻

**A NoPixel 4.0-style radio script for FiveM with full multi-framework and multi-inventory support.**

[![Version](https://img.shields.io/badge/version-2.0.0-blue.svg)](#)
[![FiveM](https://img.shields.io/badge/FiveM-compatible-success.svg)](#)
[![License](https://img.shields.io/badge/license-MIT-green.svg)](#)

---

## ✨ Features

- 🎛️ **Clean NoPixel 4.0-style UI** with power toggle, volume control, and frequency input
- 🧩 **Multi-framework support** — works out of the box with **QBCore**, **Qbox (qbx_core)**, **ESX**, and **Standalone**
- 🎒 **Multi-inventory support** — **ox_inventory**, **qb-inventory**, **qs-inventory**, **ps-inventory**, **esx_inventory**, **codem-inventory**, **tgiann-inventory**, **origen_inventory**, **core_inventory**
- 🗣️ **Voice-system agnostic** — auto-detects **pma-voice**, **saltychat**, or **mumble-voip**
- 🔔 **Pluggable notifications** — framework default, **ox_lib**, or **okokNotify**
- 🔒 **Restricted frequencies by job** (police / ambulance / whatever you want) with on-duty enforcement
- 🛠️ **Modular bridge architecture** — add a new framework or inventory in a single file, no conflicts
- 💾 **Volume persistence** across sessions (KVP)
- 🎞️ **Animation & radio prop** when the UI is open
- 🐞 Robust **error handling**, **edge-case validation**, and graceful degradation when an integration is missing
- 📤 Useful **exports** you can call from other scripts
- 🎮 `/radio` command in addition to item-use

---

## 📦 Installation

### 1. Download & drop in

```
resources/
└── [custom]/
    └── exter-radio/
```

### 2. Add to `server.cfg`

```cfg
ensure exter-radio
```

Make sure it loads **after** your framework and inventory:

```cfg
ensure qb-core          # or es_extended / qbx_core
ensure ox_inventory     # or qb-inventory / qs-inventory / ...
ensure pma-voice        # or saltychat / mumble-voip
ensure exter-radio
```

### 3. Add the `radio` item (see [Adding the radio item](#-adding-the-radio-item))

### 4. Restart the server ✅

---

## ⚙️ Configuration

Everything is in **`shared/config.lua`**.

```lua
Config.ItemCheckLoop = true        -- Auto-leave channel if you lose the radio
Config.ItemCheckTick = 5000        -- How often to verify (ms)
Config.RadioItem     = "radio"     -- Inventory item name
Config.MaxFrequency  = 500         -- Max channel number
Config.Command       = "radio"     -- Chat command (set to "" to disable)
Config.UseAnimation  = true        -- Play animation + attach prop

Config.Framework     = "auto"      -- "auto" | "qb-core" | "qbx_core" | "es_extended" | "standalone"
Config.Inventory     = "auto"      -- "auto" | "ox_inventory" | "qb-inventory" | ... | "standalone"
Config.VoiceSystem   = "auto"      -- "auto" | "pma-voice" | "saltychat" | "mumble-voip"
Config.Notify        = "auto"      -- "auto" | "ox_lib" | "okok" | "custom"

Config.UseExterHud   = false       -- true if you use exter-hud

Config.RestrictedChannels = {
    [1] = { police = true, ambulance = true },
    [2] = { police = true, ambulance = true },
    -- ...
}
```

All values are **hot-swappable** — set `"auto"` and the script will detect what's running.

---

## 📡 Adding the radio item

### QBCore (`qb-core/shared/items.lua`)

```lua
radio = {
    name        = 'radio',
    label       = 'Radio',
    weight      = 100,
    type        = 'item',
    image       = 'radio.png',
    unique      = false,
    useable     = true,
    shouldClose = true,
    combinable  = nil,
    description = 'A portable two-way radio.',
},
```

### Qbox (`qbx_core/shared/items.lua`)

```lua
radio = {
    name        = 'radio',
    label       = 'Radio',
    weight      = 100,
    stack       = true,
    close       = true,
    description = 'A portable two-way radio.',
    client = {
        image = 'radio.png',
    },
},
```

### ESX — Legacy (SQL)

```sql
INSERT INTO items (name, label, weight, rare, can_remove)
VALUES ('radio', 'Radio', 1, 0, 1);
```

Make sure the item is `usable` in your items table or registered via `esx:registerUsableItem` (our script handles this automatically via `Core.RegisterUsableItem`).

### ox_inventory (`ox_inventory/data/items.lua`)

```lua
['radio'] = {
    label       = 'Radio',
    weight      = 100,
    stack       = false,
    close       = true,
    description = 'A portable two-way radio.',
    client = {
        image = 'radio.png',
    },
},
```

Put the image in `ox_inventory/web/images/radio.png`.

### qs-inventory

Open `qs-inventory/shared/items.lua` and add:

```lua
['radio'] = {
    ['name']        = 'radio',
    ['label']       = 'Radio',
    ['weight']      = 100,
    ['type']        = 'item',
    ['image']       = 'radio.png',
    ['unique']      = false,
    ['useable']     = true,
    ['shouldClose'] = true,
    ['combinable']  = nil,
    ['description'] = 'A portable two-way radio.'
},
```

Drop the icon in `qs-inventory/html/images/radio.png`.

### ps-inventory / codem-inventory / tgiann-inventory / origen_inventory / core_inventory

They all share the QBCore layout — add the same entry you added to `qb-core/shared/items.lua` and copy the icon into their `html/images` (or `ui/images`) folder.

### Giving the item

- **QB / Qbox**: `/giveitem <id> radio 1`
- **ESX**: `/giveitem <id> radio 1`
- **ox_inventory**: `/giveitem <id> radio 1`
- **qs-inventory**: `/giveitem <id> radio 1`

---

## 🎮 Usage

| Action           | How                                                               |
| ---------------- | ----------------------------------------------------------------- |
| Open the radio   | Use the `radio` item from your inventory, or type `/radio`        |
| Power on         | Click the **OFF** button                                          |
| Change frequency | Type a number into the MHz field and press **Enter**              |
| Leave channel    | Click the **ON** button to power off                              |
| Change volume    | Click the `+` / `-` buttons                                       |
| Close UI         | Press `Esc`                                                       |

---

## 🔌 Exports

### Client

```lua
exports['exter-radio']:IsRadioOn()          -- boolean
exports['exter-radio']:GetChannel()         -- number (0 if not connected)
exports['exter-radio']:JoinChannel(5)       -- join channel 5 programmatically
exports['exter-radio']:LeaveChannel()       -- leave the current channel
exports['exter-radio']:OpenRadio()          -- force-open the UI (requires the item)
```

### Events

```lua
-- Trigger the "use radio" flow from anywhere on the client
TriggerEvent('exter-radio:client:use')
```

---

## 🧱 Architecture

```
exter-radio/
├── fxmanifest.lua
├── shared/
│   ├── config.lua          ← all configuration
│   ├── cores.lua           ← framework descriptors
│   └── utils.lua           ← shared helpers
├── bridge/
│   ├── client/
│   │   ├── framework.lua   ← QB / Qbox / ESX / standalone abstraction
│   │   ├── inventory.lua   ← ox / qb / qs / ps / … abstraction
│   │   └── voice.lua       ← pma-voice / saltychat / mumble-voip abstraction
│   └── server/
│       ├── framework.lua
│       └── inventory.lua   ← usable-item registration
├── client/
│   ├── core.lua            ← player-data sync + item-check loop
│   └── main.lua            ← UI, animations, NUI callbacks, channel logic
├── server/
│   ├── core.lua
│   └── main.lua            ← registers the usable item + pma-voice guards
└── html/                   ← NUI (unchanged)
```

Each bridge exposes a **uniform API** (`Framework.*`, `Inventory.*`, `Voice.*`) so the rest of the code never branches on the underlying system. To add a new framework/inventory/voice stack, drop a new block into the matching bridge file.

---

## 🛠️ Troubleshooting

| Symptom                                           | Likely cause / Fix                                                                                  |
| ------------------------------------------------- | --------------------------------------------------------------------------------------------------- |
| `You don't have a radio.` even though I have one  | Your inventory isn't detected. Set `Config.Inventory` explicitly in `shared/config.lua`.            |
| Using the item does nothing                       | Make sure the item is `useable = true` in your framework/inventory's `items.lua`.                   |
| `You can not connect to this signal!`             | The channel is restricted. Join the required job or go on duty (`/duty`).                           |
| No voice on the channel                           | Your voice system isn't detected. Set `Config.VoiceSystem` explicitly.                              |
| Notifications are invisible                       | Switch `Config.Notify` to `"ox_lib"` or `"okok"` depending on what you run.                         |

The script logs its detection result at startup — check your server console for lines starting with `[exter-radio][INFO]`.

---

## 📝 Changelog

### 2.0.0 — Refactor

- Full modular bridge architecture (framework / inventory / voice)
- Added **Qbox (qbx_core)** and **standalone** modes
- Added support for **qs-inventory**, **ps-inventory**, **codem-inventory**, **tgiann-inventory**, **origen_inventory**, **core_inventory**
- Added **saltychat** and **mumble-voip** parity for voice bridge
- Added **ox_lib** / **okokNotify** support for notifications
- `/radio` command
- Public exports (`JoinChannel`, `LeaveChannel`, `OpenRadio`, …)
- Volume persistence hardening, NaN-safe frequency parser
- Fixed double-delete on radio prop, restored focus on resource stop
- Fixed onduty check bypass on ESX
- Hardened all framework/inventory calls with `pcall`
- Full English + structured documentation

---

## 📄 License

MIT — do whatever you want, but credit appreciated. ❤️