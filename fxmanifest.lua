fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'cdr_deathscreen'
author 'Cedar Scripts'
description 'Polished death / respawn screen: bleed-out ring, call EMS (ps-dispatch, cd_dispatch, qs-dispatch), nearest-hospital respawn with optional fee. Qbox / QBCore / ESX. EN / IT / AR (RTL) / DE / FR / ES / PT-BR / TR / PL / NL. Support: discord.gg/N7MJxzhPAS'
version '1.1.0'
license 'MIT'

dependencies {
    'ox_lib',
}

ox_libs {
    'locale',
}

shared_scripts {
    '@ox_lib/init.lua',
    'config.lua',
}

client_scripts {
    'bridge/client.lua',
    'client/main.lua',
}

server_scripts {
    'bridge/server.lua',
    'server/main.lua',
}

ui_page 'web/index.html'

files {
    'locales/*.json',
    'web/index.html',
    'web/style.css',
    'web/app.js',
}
