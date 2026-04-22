fx_version 'cerulean'
game 'gta5'
lua54 'yes'

author 'sobing (refactored)'
description 'EXTER-RADIO — NoPixel 4.0 style radio with multi-framework & multi-inventory support'
version '2.0.0'

ui_page 'html/index.html'

shared_scripts {
    'shared/config.lua',
    'shared/cores.lua',
    'shared/utils.lua'
}

client_scripts {
    'bridge/client/framework.lua',
    'bridge/client/inventory.lua',
    'bridge/client/voice.lua',
    'client/core.lua',
    'client/main.lua'
}

server_scripts {
    'bridge/server/framework.lua',
    'bridge/server/inventory.lua',
    'server/core.lua',
    'server/main.lua'
}

files {
    'html/index.html',
    'html/style.css',
    'html/index.js',
    'html/files/*.png',
    'html/files/*.jpg',
    'html/fonts/*.ttf',
    'html/fonts/*.otf'
}