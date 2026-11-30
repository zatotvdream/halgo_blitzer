Config = {}

-- 'auto' erkennt ESX, QBCore oder Qbox. Alternativ: 'esx', 'qb', 'qbx', 'standalone'
Config.Framework = 'auto'

-- Konto, von dem das Bussgeld abgebucht wird ('bank' oder 'money'/'cash')
Config.Account = 'bank'

-- Wenn das Konto nicht reicht: Rest vom Bargeld nehmen (true) oder nur so viel wie da ist (false)
Config.FallbackToCash = true

-- Toleranzabzug wie in Deutschland: bis 100 km/h 3 km/h, darueber 3 Prozent
Config.UseGermanTolerance = true

-- Sekunden, bevor derselbe Blitzer denselben Spieler erneut blitzen kann
Config.Cooldown = 30

-- Jobs, die nie geblitzt werden (Einsatzfahrten)
Config.ExemptJobs = { police = true, ambulance = true, fire = true }

-- Fahrzeugklasse 18 = Einsatzfahrzeuge. Werden ebenfalls nicht geblitzt
Config.ExemptEmergencyClass = true

-- Blitzer auf der Karte anzeigen
Config.ShowBlips = true
Config.Blip = { sprite = 184, color = 1, scale = 0.6, name = 'Blitzer' }

-- Optional: Discord-Webhook fuer ein Blitzer-Protokoll (leer lassen = aus)
Config.DiscordWebhook = ''

-- Mobile Blitzer (/blitzer <limit> [innerorts|ausserorts]) fuer diese Jobs
Config.MobileJobs = { police = true }
Config.MobileRadius = 25.0
Config.MobileLifetimeMinutes = 30
Config.MaxMobilePerPlayer = 2

-- Feste Blitzer. zone: 'innerorts' oder 'ausserorts'
Config.Cameras = {
  { id = 'legion',   coords = vector3(195.2, -1023.4, 29.3),  radius = 20.0, limit = 50,  zone = 'innerorts' },
  { id = 'vinewood', coords = vector3(281.6, 166.9, 104.4),   radius = 20.0, limit = 50,  zone = 'innerorts' },
  { id = 'highway1', coords = vector3(1184.0, -1197.0, 36.8), radius = 30.0, limit = 120, zone = 'ausserorts' },
  { id = 'sandy',    coords = vector3(1700.5, 3590.0, 35.5),  radius = 25.0, limit = 70,  zone = 'ausserorts' },
}
