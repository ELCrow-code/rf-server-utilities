-- FiveM Project: Rank & File player hub menu (one key, no typing)
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fp_menu'
author 'FiveM Project'
description 'Rank & File: one-key player menu for progress, perks, unlocks, radio, and help'
version '1.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/menu.lua',
}

server_scripts {
    'server/main.lua',
}

dependencies {
    'ox_lib',
    'qbx_core',
}
