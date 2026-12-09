# Live test: building our standard tables with Microsoft's dataverse tools (2026-12-09)

The team decided to build Dataverse with Microsoft's dataverse skills wherever they cost no Copilot Credits, to keep our own Web API calls as a last resort, and never to use the Dataverse MCP server (Microsoft Learn: its tool calls are billed in Copilot Credits). This test checks that route against `pp-dataverse` in the team test environment and solution, test names `PPTDv<run>`, prefix `yj`.

## Route used

- Microsoft's Python SDK (`PowerPlatform-Dataverse-Client` 1.2.0) through the dataverse plugin's `scripts/auth.py` → `get_client("dv-metadata")`, run from a working folder outside the repo, signed in through the Azure CLI.
- PAC (`pac solution add-solution-component`) for solution membership, as `dv-metadata` documents.
- No Dataverse MCP server, no `dataverse mcp`, no Dataverse CLI. Our own Web API code only **read** metadata back for the checks; it built nothing.

## Results

| Check | Result |
|---|---|
| Plural display names `…_Errors`, `…_Configs` | 3/3 (SDK adds "s" to `…_Error`, `…_Config`) |
| Error Message, Error Trace, Additional Details: memo, max length, display names | 3/3 |
| Function, Location: text 4,000 | 3/3 |
| Timestamp: date and time, user local | 3/3 |
| Source Type: local choice, labels Power Apps / Cloud Flow, values 128330000 / 128330001 | 3/3 |
| User: lookup to Users | 3/3 (with `create_one_to_many_relationship`) |
| Key is the Configs primary name column; Maintenance Mode yes/no | 3/3 |
| Both tables in the solution with all their columns (`rootcomponentbehavior` 0) | 0/3 from the SDK alone; 3/3 after PAC |
| Whole route in one script (build, lookup, PAC, check) | 1/1 (run 4): 19/19 checks |
| Tables deleted with the SDK afterwards | 4/4 runs |

## Findings that changed the plugin

- The Dataverse CLI's sign-in (`dataverse auth create`) asks for admin approval of "Access Dataverse MCP tools as organization users": not used. The SDK reuses `az login`; PAC has its own sign-in. Both had expired (PAC after 90 days unused) and needed the user to sign in again.
- `tables.create(solution=…)` doesn't add the table to the solution (3/3); a lookup created with `solution=` brings its table in without its columns. PAC adds the table with all its columns.
- `pac solution add-solution-component -c <SchemaName>` fails ("Failed to resolve entity metadata", 6/6); the lowercase logical name works.
- `create_lookup_field` to `systemuser` names the relationship `systemuser_<prefix>_…`, which Dataverse refuses (5/5 retries); `create_one_to_many_relationship` with our own name works (4/4).
- Column specs need explicit display names (the default drops spaces), lengths and the date-and-time format; a choice's labels come from `__labels__`.
- Yes/no columns get True/False labels; the SDK can't change them. Kept (apps read the value).
- "Cannot start another [EntityCustomization]" right after creating tables: wait and retry, as `dv-metadata` says.

All in `reference/limits/dataverse.md`; `pp-dataverse` now requires this route and forbids the Dataverse MCP server.

## Not changed / not tested

- Claude Code permissions can't deny MCP servers by a name pattern (`dataverse-<org>` varies), so the project settings template is unchanged; the rule lives in `pp-dataverse`.
- Flows are still created as `workflow` rows with our own Web API call (`reference/limits/flows.md`); whether the SDK's `records.create("workflow", …)` plus PAC (component type 29) can replace it is left to task `live-flows-dataverse-2`.
- Creating security roles: the dataverse plugin covers assigning roles only; left to `live-flows-dataverse-2`.
