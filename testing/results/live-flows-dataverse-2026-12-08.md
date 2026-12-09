# Live test: pp-dataverse and pp-flows (2026-12-08)

Built a small test app end to end in the team test environment, inside the test solution, using Microsoft's dataverse and power-automate skills and tools (Dataverse Web API, the flow MCP, the canvas authoring MCP) and our standards. Test names: `{{APP}}` = `PPTest`, `{{ORG}}` = `PPT`, prefix `yj` (the test solution's publisher). Every claim below was checked, most 3 times.

## What was built

| Item | How |
|---|---|
| `PPTest_Errors` (every standard column, local Source Type choice, User lookup), `PPTest_Configs` (Key, Word Limit, Maintenance Mode), `PPTest_Requests` | Web API, `MSCRM.SolutionUniqueName` header, plural display names set explicitly |
| `PPT_Util_ExtractErrorInformation` | Our template, created as a `workflow` row in the solution |
| `PPT_PPTest_Requests_SubmitRequest` (Power Apps (V2) trigger) | Our frame: Get Information and Do Action stages, error scopes calling the extractor, `error_message` on every path |
| `PPT_PPTest_Requests_CountWordsOnCreate` (Dataverse trigger) | Our frame: Flow ID, `vErrorMessages`, log rows, Terminate Failed |
| A canvas test form on an existing test app | Calls the submit flow, checks `error_message`, logs with `fnPatchError` |

## Results

| Check | Result |
|---|---|
| Tables and columns against `pp-dataverse` (15 checks: plural names, column types and lengths, local choice and its labels, User lookup, Key as primary name, solution membership) | 15/15, 3 runs |
| Extractor as a child flow (Power Apps (V2) trigger), forced failure | 3/3: `errorinformation` with ErrorCode, ErrorMessage, Source, result |
| Extractor copy with a manual trigger | 3/3, same output |
| Fallback when the extractor is off | 3/3: the call fails ("trigger is not enabled"), the raw scope result is kept, the error scope ends Failed |
| Flow the app calls, success and failure (title over 200 characters), through a test flow | 3/3 each: blank `error_message` and a row ID on success; extractor output on failure; the run succeeds; 0 log rows written by the flow |
| Background flow, forced Dataverse validation failure | 3/3: one `PPTest_Errors` row per failed run (Source Type Cloud Flow value, Location = flow name and time, Function = the failed action), runs end Failed; the normal row succeeded with no log row |
| Canvas app calling the flow in Preview | 3/3 success (row ID and word count shown), 3/3 failure logged: Source Type Power Apps, Location `scr_Home`, User set, whole response in Error Trace |
| Connection reference binding | `get_flow` shows `Embedded` and the reference's logical name |
| Both frame templates, placeholders filled | Activated and ran once each |

## Findings that changed the plugin

- The flow MCP's `create_flow` can't choose a solution, and child flow calls need one: create flows as Dataverse `workflow` rows in the solution (`reference/limits/flows.md`).
- The flow MCP's `run_flow` can't pass inputs to a Power Apps (V2) trigger: test those flows as child flows of a manual-trigger test flow (`reference/limits/flows.md`).
- `validate_flow` warns about connection references that are in fact bound; check with `get_flow` (`reference/limits/flows.md`).
- Optional inputs of a Power Apps (V2) flow go in a record keyed by the input's key: `.Run(<title>, {text_1: <description>})` (`pp-flows` → `canvas-contract.md`, `pp-canvas` → `error-handling.md`).
- A column added after its table was added to the app needs **Refresh** in Studio before formulas can use it (`reference/limits/canvas.md`).
- Tables and flows can be added to an app by driving Studio with Playwright (once each; `reference/limits/canvas.md`).
- Both child-flow triggers work; our Power Apps (V2) choice is now checked, not just "found" (`pp-flows` *Where we differ*).
- New templates: `AppCalledFlow.definition.json`, `BackgroundFlow.definition.json`.

## Decided: how the app logs a flow's error

The app logs a flow failure with Error Message = the flow's whole `error_message` (the extractor's JSON array) and Error Trace = `JSON(<response>)`; a flow's own log row puts the parsed `ErrorMessage` there. The team's reference app does it the same way (`fnPatchError(<response>.error_message, "<what the call was for>", JSON(<response>), Blank())`), which is what `pp-canvas` → `error-handling.md` already says. Kept as it is; no change.

## Not tested

- Job flows (job row In Progress / Completed / Failed).
- The roles flow `{{ORG}}_Util_GetSecurityRolesforUser`.
- Security roles and the access rules for the two standard tables.
- Importing the solution into another environment.
