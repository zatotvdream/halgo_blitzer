-- Angelehnt an den deutschen Bussgeldkatalog fuer Pkw (Stand seit 11/2021).
-- Fuer Rollenspielzwecke, keine Rechtsauskunft. Werte frei anpassbar.
-- upTo = Ueberschreitung in km/h (nach Toleranzabzug), fine in Euro/$, points = Punkte, ban = Monate Fahrverbot
Fines = {
  innerorts = {
    { upTo = 10,  fine = 30,  points = 0, ban = 0 },
    { upTo = 15,  fine = 50,  points = 0, ban = 0 },
    { upTo = 20,  fine = 70,  points = 0, ban = 0 },
    { upTo = 25,  fine = 115, points = 1, ban = 0 },
    { upTo = 30,  fine = 180, points = 1, ban = 0 },
    { upTo = 40,  fine = 260, points = 2, ban = 1 },
    { upTo = 50,  fine = 400, points = 2, ban = 1 },
    { upTo = 60,  fine = 560, points = 2, ban = 2 },
    { upTo = 70,  fine = 700, points = 2, ban = 3 },
    { upTo = 999, fine = 800, points = 2, ban = 3 },
  },
  ausserorts = {
    { upTo = 10,  fine = 20,  points = 0, ban = 0 },
    { upTo = 15,  fine = 40,  points = 0, ban = 0 },
    { upTo = 20,  fine = 60,  points = 0, ban = 0 },
    { upTo = 25,  fine = 100, points = 1, ban = 0 },
    { upTo = 30,  fine = 150, points = 1, ban = 0 },
    { upTo = 40,  fine = 200, points = 1, ban = 0 },
    { upTo = 50,  fine = 320, points = 2, ban = 1 },
    { upTo = 60,  fine = 480, points = 2, ban = 1 },
    { upTo = 70,  fine = 600, points = 2, ban = 2 },
    { upTo = 999, fine = 700, points = 2, ban = 3 },
  },
}

-- Gemessene Geschwindigkeit minus Toleranz (abgerundet), wie bei echten Messungen
function ApplyTolerance(speed)
  if not Config.UseGermanTolerance then return math.floor(speed) end
  if speed <= 100 then return math.floor(speed - 3) end
  return math.floor(speed * 0.97)
end

-- Liefert Eintrag aus dem Katalog oder nil, wenn keine Ueberschreitung
function LookupFine(zone, limit, measured)
  local over = ApplyTolerance(measured) - limit
  if over <= 0 then return nil, over end
  local list = Fines[zone] or Fines.innerorts
  for _, row in ipairs(list) do
    if over <= row.upTo then return row, over end
  end
  return list[#list], over
end
