-- Kleine Bruecke, damit das Script mit ESX, QBCore, Qbox oder ohne Framework laeuft
Bridge = { name = 'standalone' }

local ESX, QB

local function detect()
  local fw = Config.Framework
  if fw == 'auto' then
    if GetResourceState('es_extended') == 'started' then fw = 'esx'
    elseif GetResourceState('qbx_core') == 'started' then fw = 'qbx'
    elseif GetResourceState('qb-core') == 'started' then fw = 'qb'
    else fw = 'standalone' end
  end
  if fw == 'esx' then
    ESX = exports['es_extended']:getSharedObject()
  elseif fw == 'qb' then
    QB = exports['qb-core']:GetCoreObject()
  end
  Bridge.name = fw
  print(('[halgo_blitzer] Framework: %s'):format(fw))
end

local function getPlayer(src)
  if Bridge.name == 'esx' then return ESX.GetPlayerFromId(src)
  elseif Bridge.name == 'qb' then return QB.Functions.GetPlayer(src)
  elseif Bridge.name == 'qbx' then return exports.qbx_core:GetPlayer(src) end
  return nil
end

function Bridge.GetJob(src)
  local p = getPlayer(src)
  if not p then return nil end
  if Bridge.name == 'esx' then return p.job and p.job.name end
  return p.PlayerData and p.PlayerData.job and p.PlayerData.job.name
end

function Bridge.IsOnDuty(src)
  local p = getPlayer(src)
  if not p then return true end
  if Bridge.name == 'esx' then return true end
  local job = p.PlayerData and p.PlayerData.job
  return job == nil or job.onduty ~= false
end

local function balance(p, account)
  if Bridge.name == 'esx' then
    local acc = p.getAccount(account)
    return acc and acc.money or 0
  end
  return (p.PlayerData.money and p.PlayerData.money[account]) or 0
end

local function remove(p, account, amount)
  if amount <= 0 then return end
  if Bridge.name == 'esx' then p.removeAccountMoney(account, amount)
  else p.Functions.RemoveMoney(account, amount, 'blitzer') end
end

-- Bucht das Bussgeld ab. Gibt den tatsaechlich abgebuchten Betrag zurueck
function Bridge.Charge(src, amount)
  local p = getPlayer(src)
  if not p then return 0 end
  local main = Config.Account
  local cash = (Bridge.name == 'esx') and 'money' or 'cash'
  local fromMain = math.min(amount, balance(p, main))
  remove(p, main, fromMain)
  local rest = amount - fromMain
  if rest > 0 and Config.FallbackToCash and cash ~= main then
    local fromCash = math.min(rest, balance(p, cash))
    remove(p, cash, fromCash)
    return fromMain + fromCash
  end
  return fromMain
end

CreateThread(detect)
