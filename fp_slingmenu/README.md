# fp_slingmenu

A Rank & File add-on for [force-sling](https://github.com/Force-Developing/force-sling). It replaces `/sling` with one-click presets and fine-tune sliders. force-sling still stores the positions and still provides `/resetsling`.

This repository only contains our add-on code. It does not include force-sling.

## Install

1. Copy `fp_slingmenu` into your resources folder (we use `resources/[fp]/fp_slingmenu`).
2. Copy `patches/fp_slingmenu_bridge.lua` into `force-sling/client/misc/` (that folder is already started by force-sling).
3. In `force-sling/config.lua`:
   - Set `Config.Command.name` to `"slinggizmo"` so `/sling` is handled here. Leave `reset = "resetsling"`.
   - Add these bones to `Config.Bones` (keep the existing Back and Front values):

```lua
Chest = 24818,
Pelvis = 11816,
LeftThigh = 58271,
RightThigh = 51826,
```

4. In `server.cfg`, after `ensure force-sling`:

```cfg
# FiveM Project: /sling presets and fine-tune sliders
ensure fp_slingmenu
```

5. Restart the server, or run `ensure fp_slingmenu` after force-sling is already running and the config/bridge changes are loaded (`restart force-sling` then `ensure fp_slingmenu`).

## Use

- `/sling` opens the menu for the weapon in your hand, or asks you to pick one you are carrying.
- Presets: Back (default), Chest, Left hip, Right hip, Thigh. Rifles and pistols use different offsets.
- Fine tune: sliders for up/down, left/right, forward/back, pitch, roll, and yaw, with a live preview.
- Save stores the position for that weapon. Reset (or `/resetsling`) restores the default. Closing the menu without saving reverts the preview.
