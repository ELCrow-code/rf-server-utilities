-- FiveM Project: player /unstuck and /stuck
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'fp_unstuck'
author 'FiveM Project'
version '1.0.0'
description 'Lets players unstuck themselves from the map or a flipped vehicle after a short wait.'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client/main.lua',
}

server_scripts {
    '@oxmysql/lib/MySQL.lua', -- FiveM Project: force-exit fallback reads the property door from the DB
    'server/main.lua',
}

dependencies {
    'ox_lib',
    'qbx_core',
}
