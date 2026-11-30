fx_version 'cerulean'
game 'gta5'
lua54 'yes'

name 'halgo_blitzer'
author 'HalgoNet'
description 'Blitzer nach deutschem Bussgeldkatalog (ESX, QBCore, Qbox, Standalone)'
version '1.0.0'
repository 'https://github.com/zatotvdream/halgo_blitzer'

shared_scripts {
  'config.lua',
  'shared/fines.lua',
  'shared/locale.lua',
}

client_script 'client/main.lua'

server_scripts {
  'server/bridge.lua',
  'server/main.lua',
}
