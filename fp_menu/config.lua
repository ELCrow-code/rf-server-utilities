-- =============================================================================
-- fp_menu settings  (Rank & File)
-- =============================================================================
-- This is the only file you normally need to edit.
-- After a change: save, then restart fp_menu (no other resources need a restart).
--
-- Lua tips:  true / false = on / off.   Words use quotes.   A line that starts
--            with -- is a comment.
-- =============================================================================

Config = {}

-- The name shown in the menu title.
Config.ServerName = 'Rank & File'

-- Chat command, without the slash. Players can also type /menu.
Config.Command = 'menu'

-- Default key. Players can rebind it in GTA: Settings > Key Bindings > FiveM.
-- F6 was the first choice, but it is already used (police radar toggle, and
-- cw-performance). F5 is the emote menu. F7 is seat shuffle, arena host
-- controls, and radar interact. F4 is the radio. The minus key (-) was free.
-- FiveM name: https://docs.fivem.net/docs/game-references/input-mapper-parameter-ids/keyboard/
Config.Key = 'MINUS'
Config.KeyLabel = '-' -- What we show in the menu ("Press - or /menu")

-- ---------------------------------------------------------------------------
-- What to show. Set any of these to false to hide that row.
-- A row is also hidden automatically if that resource is not running.
-- ---------------------------------------------------------------------------
Config.Show = {
    progress   = true, -- track levels and XP bars (fp_progression)
    perks      = true, -- current bonuses and the perk list (fp_perks)
    market     = true, -- Black Market unlocks (fp_blackmarket_tiers)
    radio      = true, -- opens /radio (fp_radio)
    boosting   = true, -- hint, or a reminder, about the Boosting Unit (XS-Boosting)
    hunting    = true, -- opens /hunting (xrb-hunting)
    racing     = true, -- racing app, only if the player has a Racing GPS (cw-racingapp)
    jobxp      = true, -- runs /xp (fp_leveling job and gang XP)
    help       = true, -- opens the player help guide (fp_help)
}

-- Item names. The menu never opens these systems if the player does not have
-- the item. It shows a short hint instead, so we do not bypass the item gate.
Config.Items = {
    boostingUnit = 'boosting_unit', -- XS-Boosting: the only way to open the tablet
    racingGps    = 'racing_gps',    -- cw-racingapp: use this item (or have it on you)
}

-- Hints shown when a player is missing the item (or when we will not open it
-- for them from this menu).
Config.Hints = {
    boostingMissing = 'You need a Boosting Unit in your inventory to open contracts. There is no command for it — use the item.',
    boostingHasItem = 'Use the Boosting Unit in your inventory to open the tablet. This menu will not open it for you, so the item stays required.',
    racingMissing   = 'You need a Racing GPS in your inventory to open the racing app.',
    resourceOff     = 'That is not available right now.',
}
