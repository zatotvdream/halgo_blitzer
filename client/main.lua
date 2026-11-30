local mobile = {}
local lastSent = {}

local function notify(msg)
  BeginTextCommandThefeedPost('STRING')
  AddTextComponentSubstringPlayerName(msg)
  EndTextCommandThefeedPostTicker(false, true)
end

RegisterNetEvent('halgo_blitzer:notify', notify)

RegisterNetEvent('halgo_blitzer:mobile', function(list)
  mobile = list or {}
end)

-- Blitz-Effekt: weisser Bildschirm, der ausblendet, plus Kamerageraeusch
local function flashEffect()
  PlaySoundFrontend(-1, 'Camera_Shoot', 'Phone_Soundset_Franklin', true)
  CreateThread(function()
    local alpha = 230
    while alpha > 0 do
      DrawRect(0.5, 0.5, 1.0, 1.0, 255, 255, 255, alpha)
      alpha = alpha - 12
      Wait(0)
    end
  end)
end

RegisterNetEvent('halgo_blitzer:flash', function(d)
  flashEffect()
  local msg = Locale.caught:format(d.speed, d.limit, d.over) .. ' ' .. Locale.fine:format(d.fine)
  if d.points > 0 then msg = msg .. Locale.points:format(d.points) end
  if d.ban > 0 then msg = msg .. Locale.ban:format(d.ban) end
  notify(msg)
end)

local function check(cam, pos, speed, now)
  if #(pos - cam.coords) > cam.radius then return end
  if speed <= cam.limit then return end
  if lastSent[cam.id] and now - lastSent[cam.id] < Config.Cooldown * 1000 then return end
  -- Nur senden, wenn nach Toleranz wirklich zu schnell
  if ApplyTolerance(speed) <= cam.limit then return end
  lastSent[cam.id] = now
  TriggerServerEvent('halgo_blitzer:caught', cam.id, speed)
end

CreateThread(function()
  TriggerServerEvent('halgo_blitzer:requestMobile')

  if Config.ShowBlips then
    for _, c in ipairs(Config.Cameras) do
      local b = AddBlipForCoord(c.coords.x, c.coords.y, c.coords.z)
      SetBlipSprite(b, Config.Blip.sprite)
      SetBlipColour(b, Config.Blip.color)
      SetBlipScale(b, Config.Blip.scale)
      SetBlipAsShortRange(b, true)
      BeginTextCommandSetBlipName('STRING')
      AddTextComponentSubstringPlayerName(('%s %d'):format(Config.Blip.name, c.limit))
      EndTextCommandSetBlipName(b)
    end
  end

  while true do
    local sleep = 1000
    local ped = PlayerPedId()
    local veh = GetVehiclePedIsIn(ped, false)
    if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped
       and not (Config.ExemptEmergencyClass and GetVehicleClass(veh) == 18) then
      sleep = 200
      local pos = GetEntityCoords(ped)
      local speed = GetEntitySpeed(veh) * 3.6
      local now = GetGameTimer()
      for _, c in ipairs(Config.Cameras) do check(c, pos, speed, now) end
      for _, c in ipairs(mobile) do check(c, pos, speed, now) end
    end
    Wait(sleep)
  end
end)
