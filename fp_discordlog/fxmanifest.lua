-- FiveM Project: Discord error and player-report log
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fp_discordlog'
author 'FiveM Project'
description 'Sends script errors, crash-like player drops, and /report to a Discord webhook'
version '1.0.0'

-- ox_lib is only used on the server (/report and notifies).
-- config.lua is a SERVER script on purpose so it is never sent to players.
-- The webhook URL is NOT in this resource. It lives in server.cfg:
--   set fp_discord_webhook "..."
shared_script '@ox_lib/init.lua'

server_scripts {
    'config.lua',
    'server/main.lua',
}

dependencies {
    'ox_lib',
}
