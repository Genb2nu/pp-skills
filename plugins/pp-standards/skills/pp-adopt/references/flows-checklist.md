# Cloud flows checklist

What to extract from each cloud flow (`Workflows/*.json`: `properties.definition` holds `triggers` and `actions`; action keys use `_` for spaces). Record each item as: the project's convention, one example (flow and action), confidence (*consistent*, *mixed*, *thin*), and *same* / *differs* / *we have no rule* against `pp-flows`.

## Contents
- Flow names
- Inside a flow
- Errors
- Calls from the app and jobs
- Connections

## Flow names
| Look for | Where | Compare with |
|---|---|---|
| The name pattern: organisation and app codes, area, separators, case | Flow display names (file names before the GUID) | `pp-flows` → `naming.md` |
| Shared helper flows and how they are named | Flows called by others (`type: Workflow` actions) | `{{ORG}}_Util_<Name>` |
| Areas used (tables, jobs, scheduled) | The name parts | `<Thing>Jobs`, `Scheduled` |

## Inside a flow
| Look for | Where | Compare with |
|---|---|---|
| Action names: kept original name? separator? | Every action key | `<Original action name> - <What it does>` |
| Trigger names | `triggers` keys | `<Original trigger name> - <Event>` |
| Variable names and prefixes | `InitializeVariable` actions | `v` + subject |
| Frame: a compose for inputs and constants, stage scopes and their names | Top-level actions | `Compose - Flow Values`, `Scope - Get Information` / `Do Action` |

## Errors
| Look for | Where | Compare with |
|---|---|---|
| Error scopes: one per stage or one for the flow; their run-after statuses | Scopes and `runAfter` | `Scope - Error - <Stage>` on Failed, TimedOut |
| How the error is read: a child flow (which, and its inputs) or inline expressions | Actions inside error scopes | `{{ORG}}_Util_ExtractErrorInformation` (`pp-flows` → `extractor-flow.md`) |
| What a flow the app calls returns on failure | The `Response` action | `error_message`, run succeeds |
| What a background flow does on failure: logs where (table, columns), terminates? | The end of the flow | One error row per failure, `Terminate - Failed` |
| The Location / identifier written to the log | The log row's inputs | `<flow display name>_<UTC time>` |

## Calls from the app and jobs
| Look for | Where | Compare with |
|---|---|---|
| Trigger types: Power Apps, Dataverse, Recurrence, child | `triggers` | |
| Inputs and outputs of app-called flows, and their types (dates as text?) | Trigger schema, `Response` | `pp-flows` → `canvas-contract.md` |
| Job tables and how statuses are set | Dataverse-triggered flows that update a status | `pp-flows` → `jobs.md` |

## Connections
| Look for | Where | Compare with |
|---|---|---|
| Connection references: names, which connectors | `properties.connectionReferences`, `customizations.xml` | We have no rule yet: record them for the insight report |
