-- FiveM Project: /sling presets and fine-tune sliders for force-sling
fx_version 'cerulean'
game 'gta5'
lua54 'yes'
name 'fp_slingmenu'
author 'FiveM Project'
version '1.0.0'
description 'Replaces /sling with one-click presets and fine-tune sliders.'

shared_scripts {
    '@ox_lib/init.lua',
}

client_scripts {
    'client.lua',
}

dependencies {
    'ox_lib',
    'force-sling',
}
