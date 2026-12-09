# Live test 2: roles flow, job flow, security role, export (2026-12-09)

Follows `live-flows-dataverse-2026-12-08.md`, in the same test environment and solution, reusing its tables, extractor and connection reference. Built the `pp-dataverse` way: Microsoft's Python SDK and PAC, our own Web API call only where neither has a route, no Dataverse MCP server. Flows run and read through the Power Automate flow MCP.

## Results

| Check | Result |
|---|---|
| Flows created with the SDK (`records.create("workflow")`), added with PAC (`-ct 29`), turned on with the SDK | 3/3 flows (roles flow, its test flow, job flow), plus one update; child calls between them and to the extractor worked |
| Roles flow `{{ORG}}_Util_GetSecurityRolesforUser` (Power Apps (V2) trigger, read-only frame), called as a child with a real user id | 3/3: blank `error_message`, `user_roles` as JSON text of `{name, roleid}` |
| Same flow with an id that isn't a GUID | 3/3: the extractor's error in `error_message`, `user_roles` `[]`, the run succeeds |
| Job table built with the SDK + PAC | 1/1, in the solution with its columns |
| Job flow: job set In Progress, then Completed with its result | 3/3 (second batch) |
| Job flow, forced failure: job set Failed, one error row (Source Type Cloud Flow, Function = the failed action), run ends Failed | 3/3 (second batch) |
| Security role with the minimum access from `security-roles.md` | Created and read back: Create, Read, Append on the error log at User level; Append To on Users, Read on the config and on Users at Organization level |
| Solution export with PAC, unpacked | 1/1: every flow, table, the role and the connection reference are in it |

## Findings that changed the plugin

- Flows can be built on Microsoft's route: the SDK creates the `workflow` row, PAC adds it to the solution (component type 29), the SDK turns it on (`reference/limits/flows.md`; `pp-flows`).
- A Dataverse-triggered flow can start minutes after the row is written: up to 13 minutes, longest for rows written in the first minute after the flow was turned on or updated. A first test that judged jobs after 4 minutes reported 3 of 6 as stuck; all were processed later (`reference/limits/flows.md`; `pp-flows`).
- A forced failure inside a Condition reached the extractor as the Condition's "An action failed": the existing frame rule (keep actions that can fail at the stage's top level) held; moving the failing action to the top level gave the real message.
- Creating a role: the SDK creates the row and PAC adds it (component type 20), but no SDK or PAC call sets privileges: `AddPrivilegesRole` is our own Web API call. Its `Depth` takes a name (`"Basic"`, `"Global"`), not a number; privilege names use the table's schema name with its capitals and the name filter is case-sensitive; a new role already holds 9 Microsoft default read privileges (`reference/limits/dataverse.md`).
- Append To on Users can't be User level; the standard now says Organization level (`pp-dataverse`, `security-roles.md`).
- An export succeeds even when the solution needs components only this environment has; they show as missing dependencies in `Other/Solution.xml` and would fail an import (here: two apps of another project in the test solution) (`reference/limits/dataverse.md`).

- Roles given through a team: with the app role on a test team and the tester as its only extra role source, the roles flow left the role out 3 of 3 (it reads `systemuserroles`, roles given directly). A second FetchXML through `teamroles` and `teammembership` found it (1 of 1). The team was deleted afterwards (`reference/limits/flows.md`; `pp-flows`).

## Waiting for the owner (asked on the tracker)

Decided by the owner (9 Dec): no import test (the export check stands); the role's access stays checked on paper, no colleague's access is used.

## Checked after the owner signed in

- The Power Apps (V2) trigger's *Add an input* offers Text, Yes/No, File, Email, Number and Date: no GUID. So the roles flow's input is text and the app sends `Text(fxUser.User)` (`pp-canvas` → `screens-and-layout.md`, `pp-flows` → `canvas-contract.md`).
- The test app's splash called the real roles flow with `Text(fxUser.User)` in Preview, 3 of 3: the app reached Home, the flag for a role the tester holds was true, the flag for a role the tester doesn't hold was false, and every role came back by name.

## Not tested

- Importing the solution (skipped by decision).
- The role's access as a user who holds only that role (paper check by decision).
