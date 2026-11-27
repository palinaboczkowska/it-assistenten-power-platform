# IT-assistenten – Power Platform-lösning som kod

Eget projekt i en Microsoft 365-sandlåda (påhittat företag: Nordljus AB). Hela lösningen – agent, flöden och app – är exporterad från Power Platform med **Power Platform CLI (`pac`)** och versionshanterad här.

## Vad lösningen gör
```
Användare i Teams ──► IT-assistenten (Copilot Studio)
                        ├─ svarar ur IT-handboken med källa
                        ├─ verktyg: Skapa IT-ärende ──────────┐
                        └─ verktyg: Beställ behörighet ───────┤
                                                              ▼
                                            SharePoint-lista "Begäran"
                                                              │ (nytt objekt)
                                                              ▼
                          Molnflöde: Godkännande av behörighet (Power Automate)
                            om Ärendetyp = Behörighet:
                              godkännande till chefen i Teams
                              → status Godkänd/Nekad + meddelande via Flow bot
                                                              ▲
IT-teamet ──► IT-ärenden (Power Apps, arbetsyteapp) ──────────┘ ser och hanterar ärenden
```

## Innehåll
| Mapp | Vad |
|---|---|
| `src/bots/` | Agenten: inställningar och instruktioner |
| `src/botcomponents/` | Agentens verktyg (indata/utdata som YAML), kunskapskälla (IT-handboken), ämnen |
| `src/Workflows/` | De tre flödena som JSON (Logic Apps-format): utlösare, villkor, åtgärder |
| `src/CanvasApps/` | Appen IT-ärenden som `.msapp` |
| `canvas-src/` | Appen uppackad till läsbar Power Fx/YAML, t.ex. `Src/MainScreen1.fx.yaml` |
| `src/Other/Solution.xml` | Lösningens namn, version och utgivare (prefix `pb`) |

## Arbetsflöde (ALM)
```bash
pac auth create --name sandlada          # logga in (en gång)
pac env select --environment <miljö-id>  # välj miljö

./hamta.sh            # exportera från miljön och packa upp till src/ → git diff → commit
./bygg.sh             # packa src/ till out/ITassistenten.zip
./bygg.sh importera   # packa och importera till vald miljö (t.ex. test eller produktion)
```

Nästa steg i ett riktigt projekt:
- exportera **hanterad** lösning till test/produktion
- anslutningsreferenser och miljövariabler för SharePoint-adressen per miljö
- köra hämta/bygga/importera automatiskt i **GitHub Actions** (Microsoft har färdiga actions för Power Platform)

## Lärdomar
- Agentflöden måste svara snabbt (ca 100 s); godkännanden som kan ta dagar ligger därför i ett separat molnflöde som triggas av listan – processen fungerar oavsett hur ärendet skapades.
- Instruktioner och verktygsbeskrivningar får inte säga emot varandra (agenten valde fel prioritet tills de stämde överens).
- Inloggning med enhetskod är blockerad som standard i nya tenanter (skydd mot nätfiske); `pac` loggar då in via webbläsaren.
