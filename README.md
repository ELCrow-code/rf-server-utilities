# Rank & File: server utilities and UI

Loading screen, help menu, player menu, Discord error log, custom radio, unstuck command, character-creation back-out, scroll-wheel engine, visible armor vest, repair kits, and a /sling menu with presets and sliders.

Part of the Rank & File ("The Nest") FiveM server, built on Qbox. Lua 5.4 resources using ox_lib, ox_inventory, ox_target, oxmysql and qbx_core.

| Resource | What it does | Commands | Depends on |
|---|---|---|---|
| `fp_loadscreen` | The Nest loading screen — burning nest, welcome panel, Discord QR, click to start | - | - |
| `fp_help` | In-game /help menu of player commands and keybinds (no admin commands) | - | `ox_lib`, `qbx_core` |
| `fp_menu` | Rank & File: one-key player menu for progress, perks, unlocks, radio, and help | - | `ox_lib`, `qbx_core` |
| `fp_discordlog` | Sends script errors, crash-like player drops, and /report to a Discord webhook | `/report` | `ox_lib` |
| `fp_radio` | GTA radio on by default, plus The Nest Radio (drop-in mp3s) and a per-player streamer mode | `/nestradio`, `/radio`, `/radionext`, `/radioprev`, `/radiorefresh` | `ox_lib`, `qbx_core` |
| `fp_unstuck` | Lets players unstuck themselves from the map or a flipped vehicle after a short wait. | `/stuck`, `/unstuck` | `ox_lib`, `qbx_core` |
| `fp_charback` | lets a brand-new character back out of creation (discard + return to character selection) | - | `oxmysql`, `qbx_core` |
| `fp_engineScroll` | Scroll up starts the engine, scroll down stops it. Driver only. Rebind in Settings > Key Bindings. | - | `qbx_core`, `qbx_vehiclekeys` |
| `fp_armorvest` | visible vest when the armour item is used | - | - |
| `fp_repairkit` | roadside repair kits for everyone | - | `ox_inventory`, `ox_lib`, `qbx_core` |
| `fp_slingmenu` | Replaces `/sling` with one-click presets and fine-tune sliders for force-sling | `/sling` | `ox_lib`, `force-sling` |

## Install

1. Copy the resource folder(s) you want into your server's `resources/` directory.
2. Import any `*.sql` file inside a resource into your database (see that resource's README or `HOW_TO_EDIT.txt`).
3. Add `ensure <resource>` to `server.cfg` after its dependencies (ox_lib, oxmysql, qbx_core and the others listed above).
4. Each resource keeps its tunable numbers in `config.lua`. Edit that, then `restart <resource>`.

## What is not included

No Rockstar / GTA files, no third-party scripts, no downloaded packs, no `server.cfg`, no secrets. Webhooks, passwords and IDs are read from server convars or config at runtime and are not stored here. Sample names in UI previews are made up.

Built by ElCrow (Dominic Gil) with AI assistance.
