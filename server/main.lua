local lastHit = {}      -- [src][camId] = os.time()
local mobile = {}       -- [id] = { id, coords, radius, limit, zone, owner, expires }
local mobileCount = 0

local function camById(id)
  for _, c in ipairs(Config.Cameras) do
    if c.id == id then return c end
  end
  return mobile[id]
end

local function syncMobile(target)
  local list = {}
  for _, c in pairs(mobile) do
    list[#list + 1] = { id = c.id, coords = c.coords, radius = c.radius, limit = c.limit, zone = c.zone }
  end
  TriggerClientEvent('halgo_blitzer:mobile', target or -1, list)
end

local function discordLog(msg)
  if Config.DiscordWebhook == '' then return end
  PerformHttpRequest(Config.DiscordWebhook, function() end, 'POST',
    json.encode({ username = 'Blitzer', content = msg }), { ['Content-Type'] = 'application/json' })
end

RegisterNetEvent('halgo_blitzer:caught', function(camId, speed)
  local src = source
  local cam = camById(camId)
  speed = tonumber(speed)
  if not cam or not speed or speed < 0 or speed > 500 then return end

  -- Plausibilitaet: Spieler muss wirklich am Blitzer sein (OneSync)
  local ped = GetPlayerPed(src)
  if ped == 0 or #(GetEntityCoords(ped) - cam.coords) > cam.radius + 15.0 then return end

  -- Einsatzkraefte im Dienst werden nicht geblitzt
  local job = Bridge.GetJob(src)
  if job and Config.ExemptJobs[job] and Bridge.IsOnDuty(src) then return end

  -- Doppelte Treffer verhindern
  local now = os.time()
  lastHit[src] = lastHit[src] or {}
  if lastHit[src][camId] and now - lastHit[src][camId] < Config.Cooldown then return end
  lastHit[src][camId] = now

  local row, over = LookupFine(cam.zone, cam.limit, speed)
  if not row then return end

  local charged = Bridge.Charge(src, row.fine)
  local data = {
    camera = camId, zone = cam.zone, limit = cam.limit, speed = math.floor(speed),
    over = over, fine = row.fine, charged = charged, points = row.points, ban = row.ban,
  }
  TriggerClientEvent('halgo_blitzer:flash', src, data)

  -- Hook fuer andere Scripts (Punktekonto, Fuehrerschein, MDT ...)
  TriggerEvent('halgo_blitzer:fined', src, data)

  discordLog(('**%s** (ID %d) geblitzt bei `%s`: %d km/h bei %d erlaubt, %d $ (abgebucht %d $), %d Punkte, %d Monate FV')
    :format(GetPlayerName(src) or '?', src, camId, data.speed, cam.limit, row.fine, charged, row.points, row.ban))
end)

RegisterNetEvent('halgo_blitzer:requestMobile', function()
  syncMobile(source)
end)

local function notify(src, msg)
  TriggerClientEvent('halgo_blitzer:notify', src, msg)
end

RegisterCommand('blitzer', function(src, args)
  if src == 0 then return end
  local job = Bridge.GetJob(src)
  if Bridge.name ~= 'standalone' and not (job and Config.MobileJobs[job]) then
    return notify(src, Locale.no_perm)
  end
  if Bridge.name == 'standalone' and not IsPlayerAceAllowed(src, 'halgo_blitzer.mobile') then
    return notify(src, Locale.no_perm)
  end
  local limit = tonumber(args[1])
  local zone = args[2] == 'ausserorts' and 'ausserorts' or 'innerorts'
  if not limit or limit < 10 or limit > 250 then return notify(src, Locale.usage) end

  local own = 0
  for _, c in pairs(mobile) do if c.owner == src then own = own + 1 end end
  if own >= Config.MaxMobilePerPlayer then return notify(src, Locale.too_many:format(own)) end

  mobileCount = mobileCount + 1
  local id = 'mobil_' .. mobileCount
  mobile[id] = {
    id = id, coords = GetEntityCoords(GetPlayerPed(src)), radius = Config.MobileRadius,
    limit = math.floor(limit), zone = zone, owner = src,
    expires = os.time() + Config.MobileLifetimeMinutes * 60,
  }
  syncMobile()
  notify(src, Locale.placed:format(math.floor(limit), zone))
end, false)

RegisterCommand('blitzerweg', function(src)
  if src == 0 then return end
  local pos = GetEntityCoords(GetPlayerPed(src))
  for id, c in pairs(mobile) do
    if c.owner == src and #(pos - c.coords) < 30.0 then
      mobile[id] = nil
      syncMobile()
      return notify(src, Locale.removed)
    end
  end
  notify(src, Locale.none_near)
end, false)

-- Abgelaufene mobile Blitzer aufraeumen
CreateThread(function()
  while true do
    Wait(60000)
    local now, changed = os.time(), false
    for id, c in pairs(mobile) do
      if c.expires <= now then mobile[id] = nil; changed = true end
    end
    if changed then syncMobile() end
  end
end)

AddEventHandler('playerDropped', function()
  local src = source
  lastHit[src] = nil
  local changed = false
  for id, c in pairs(mobile) do
    if c.owner == src then mobile[id] = nil; changed = true end
  end
  if changed then syncMobile() end
end)
