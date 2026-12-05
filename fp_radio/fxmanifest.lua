-- FiveM Project: GTA vanilla radio plus The Nest Radio and per-player streamer mode
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fp_radio'
author 'FiveM Project'
description 'GTA radio on by default, plus The Nest Radio (drop-in mp3s) and a per-player streamer mode'
version '2.0.0'

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'client.lua',
}

server_scripts {
    'server.lua',
}

ui_page 'html/index.html'

files {
    'html/index.html',
    'html/script.js',
    'html/songs/**',
}

dependencies {
    'ox_lib',
    'qbx_core',
}
