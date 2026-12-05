-- FiveM Project: scroll wheel engine on/off for the driver
fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'fp_engineScroll'
author 'FiveM Project'
version '1.0.0'
description 'Scroll up starts the engine, scroll down stops it. Driver only. Rebind in Settings > Key Bindings.'

client_script 'client.lua'

dependencies {
    'qbx_core',
    'qbx_vehiclekeys',
}
