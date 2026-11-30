# halgo_blitzer – Blitzer nach deutschem Bußgeldkatalog

Kostenloses FiveM-Script für deutsche RP-Server. Läuft mit **ESX, QBCore, Qbox** oder ganz ohne Framework.

## Funktionen

- Feste Blitzer mit eigenem Tempolimit, Radius und Zone (innerorts/außerorts)
- Bußgeld, Punkte und Fahrverbot **angelehnt an den deutschen Bußgeldkatalog**
- Echter Toleranzabzug: bis 100 km/h minus 3 km/h, darüber minus 3 %
- Blitz-Effekt mit Kamerageräusch und deutscher Benachrichtigung
- Automatische Abbuchung vom Bankkonto, Rest optional vom Bargeld
- **Mobile Blitzer** für die Polizei: `/blitzer 50 innerorts`, entfernen mit `/blitzerweg`
- Einsatzfahrzeuge und Einsatzkräfte im Dienst werden nicht geblitzt
- Serverseitige Prüfung (Position, Cooldown, Plausibilität) gegen Missbrauch
- Optionales Discord-Protokoll per Webhook
- Event-Hook `halgo_blitzer:fined` für Punktekonto, Führerschein oder MDT

## Installation

1. Ordner `halgo_blitzer` in `resources/` kopieren
2. In der `server.cfg`: `ensure halgo_blitzer` (nach deinem Framework)
3. Blitzer und Preise in `config.lua` und `shared/fines.lua` anpassen

Ohne Framework dürfen Spieler mit der ACE-Berechtigung `halgo_blitzer.mobile` mobile Blitzer aufstellen:
`add_ace group.admin halgo_blitzer.mobile allow`

## Eigenes Script gewünscht?

Du brauchst ein Script genau für deinen Server oder einen Fehler behoben? Wir entwickeln FiveM-Scripts für ESX und QBCore, Kommunikation komplett auf Deutsch: https://www.fiverr.com/zatotv

---

# English

Free speed camera script based on the German fine catalogue. Works with ESX, QBCore, Qbox or standalone. Fixed and mobile cameras, German speed tolerance, fines/points/license ban, server-side validation, Discord log, `halgo_blitzer:fined` hook.

## Lizenz

MIT, siehe `LICENSE`.
