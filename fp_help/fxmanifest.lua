-- FiveM Project: player command help menu for The Nest
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fp_help'
author 'FiveM Project'
description 'In-game /help menu of player commands and keybinds (no admin commands)'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    'server/main.lua',
}

dependencies {
    'ox_lib',
    'qbx_core',
}
