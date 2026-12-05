-- =============================================================================
-- fp_discordlog settings
-- =============================================================================
-- This file is yours to edit. The Discord webhook URL is NOT here.
-- It is set only in server.cfg as:
--     set fp_discord_webhook "..."
-- That convar is server-only. Do not copy the URL into this file, into any
-- client script, or into a shared config.
--
-- After you change a toggle here, save the file and type in the txAdmin
-- Live Console:
--     restart fp_discordlog
-- (or Restart the server).
-- =============================================================================

Config = {}

-- Send server console script / resource errors to Discord.
Config.LogScriptErrors = true

-- Send a Discord message when a player drops for a crash-like reason
-- (the drop reason contains "crash" or "timed out").
Config.LogPlayerCrashes = true

-- Let any player type /report <text> to post a report to Discord.
Config.EnableReports = true

-- Seconds a player must wait between /report uses.
Config.ReportCooldownSeconds = 60

-- The same error text is sent at most once in this many minutes.
Config.DedupeMinutes = 10

-- Maximum Discord messages this resource will send in any 60-second window
-- (errors, crash drops, and reports share this budget).
Config.MaxMessagesPerMinute = 10

-- How many characters of error / report text to keep in the embed.
Config.MaxTextLength = 1500

-- Lines containing any of these strings (case-insensitive) are ignored.
-- These are known-noisy messages that are not useful as Discord alerts.
Config.IgnoreContains = {
    'server thread hitch warning',
    'argument count mismatch',
    'no such command',
    'you are currently running the latest version',
    'inventory has loaded',
    'database server connection established',
}

-- Embed colors (decimal). Red, orange, blue.
Config.ColorErrors = 15158332
Config.ColorCrashes = 15105570
Config.ColorReports = 3447003
