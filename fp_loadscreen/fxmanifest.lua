-- FiveM Project: The Nest loading screen.
-- Edit html/patchnotes.json for patch notes, html/starter.json for the new-player panel, html/config.js for settings.
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fp_loadscreen'
author 'FiveM Project'
description 'The Nest loading screen — burning nest, welcome panel, Discord QR, click to start'
version '2.1.3' -- FiveM Project: 2.1.3 New here? steps + updated starter guide

client_script 'client.lua'

files {
    'html/index.html',
    'html/style.css',
    'html/script.js',
    'html/config.js',
    'html/patchnotes.json',
    'html/starter.json',
    'html/**',
}

loadscreen 'html/index.html'
loadscreen_cursor 'yes'
loadscreen_manual_shutdown 'yes'
