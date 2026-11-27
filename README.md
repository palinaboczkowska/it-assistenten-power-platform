# IT Assistant – a Power Platform solution as code

A personal project built in my own Microsoft 365 developer sandbox (fictional company: Nordljus AB). The whole solution, including the agent, flows and app, is exported from Power Platform with the **Power Platform CLI (`pac`)** and version-controlled here.

> The solution itself is in Swedish (agent instructions, IT handbook, field names), because it was built for a Swedish workplace scenario.

## What it does
```
Employee in Teams ──► IT Assistant (Copilot Studio agent)
                        ├─ answers from the IT handbook and cites the source
                        ├─ tool: Create IT ticket ────────────┐
                        └─ tool: Request access ──────────────┤
                                                              ▼
                                            SharePoint list "Begäran" (requests)
                                                              │ (new item)
                                                              ▼
                       Cloud flow: Access approval (Power Automate)
                         if ticket type = access request:
                           approval to the manager in Teams
                           → status Approved/Rejected + message via Flow bot
                                                              ▲
IT team ──► IT Tickets (Power Apps canvas app) ───────────────┘ view and handle tickets
```

- The agent says honestly when the handbook has no answer and offers to create a ticket instead of guessing. It was tested with trap questions, such as asking for the office Wi-Fi password.
- Requesting access creates a ticket with status *Waiting for approval* and returns the ticket number right away. A separate cloud flow, triggered by the list, sends the approval to the manager in Teams and updates the status when they answer.
- The IT team works the same list through a canvas app generated from the SharePoint data.

## Repository layout
| Path | Contents |
|---|---|
| `src/bots/` | The agent: settings and configuration |
| `src/botcomponents/` | Agent tools (inputs and outputs as YAML), knowledge source (the IT handbook) and topics |
| `src/Workflows/` | The three flows as JSON (Logic Apps format): triggers, conditions and actions |
| `src/CanvasApps/` | The IT Tickets app as `.msapp` |
| `canvas-src/` | The app unpacked to readable Power Fx/YAML, e.g. `Src/MainScreen1.fx.yaml` |
| `src/Other/Solution.xml` | Solution name, version and publisher (prefix `pb`) |

## ALM workflow
```bash
pac auth create --name sandbox             # sign in (once)
pac env select --environment <env-id>      # choose environment

./hamta.sh            # export from the environment and unpack to src/ → git diff → commit
./bygg.sh             # pack src/ into out/ITassistenten.zip
./bygg.sh importera   # pack and import into the selected environment (e.g. test or production)
```

Next steps in a real project:
- export a **managed** solution to test and production
- use connection references and environment variables, so the SharePoint address can differ per environment
- run export, build and import automatically in **GitHub Actions** with Microsoft's Power Platform actions

## Lessons learned
- **Agent flows** have to respond quickly, within about 100 seconds. An approval can take days, so it runs in a separate **cloud flow** triggered by the list. As a result, the approval process works no matter how the ticket was created.
- Agent instructions and tool descriptions must not contradict each other. The agent picked the wrong priority until they matched.
- Device code sign-in is blocked by default in new tenants as protection against phishing, so `pac` signs in through the browser instead.
- In the new flow designer, spaces before dynamic values can disappear, and a rich text column sends HTML into the approval card. The fix was to use plain text.
