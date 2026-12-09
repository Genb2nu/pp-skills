# Flow limits we've hit

What Microsoft's power-automate skills and tools don't state, found while building and testing flows our way. Each entry has its source. The rules themselves are in `pp-flows`; this file holds only what the tools can't do and how we get round it.

## Contents
- Creating flows in a solution
- Testing a flow a Dataverse row starts
- Testing a flow a canvas app calls
- Checking connections
- When the extractor is off
- Reading a user's roles

## Creating flows in a solution

| What happens | What to do instead | Source |
|---|---|---|
| The flow MCP's `create_flow` takes no solution, and a child flow call (`Run a Child Flow`) needs the parent and the child in a solution. Microsoft Learn's known issue also says to create both directly in that solution rather than adding them later | Create the flow as a Dataverse `workflow` row with Microsoft's Python SDK (`pp-dataverse` → *Building with Microsoft's tools*): `client.records.create("workflow", {"name": …, "type": 1, "category": 5, "primaryentity": "none", "clientdata": …})`, where `clientdata` = `{"properties": {"connectionReferences": {…}, "definition": {…}}, "schemaVersion": "1.0.0.0"}`. The SDK takes no solution: add the flow with PAC, `pac solution add-solution-component -env <url> -sn <solution> -c <workflowid> -ct 29`. Then turn it on with `client.records.update("workflow", <id>, {"statecode": 1, "statuscode": 2})`. To change it: turn it off (`statecode` 0, `statuscode` 1), update `clientdata`, turn it on. The row's `workflowid` is the flow ID the MCP tools take (`get_flow`, `run_flow`, run history). Our own Web API call (`POST workflows` with header `MSCRM.SolutionUniqueName`) also works; use it only when the SDK or PAC can't be used | Found in our builds (2026-12: 3 flows with the SDK and PAC, 7 earlier with our own Web API call; every one ran, and child calls between them worked); [Microsoft Learn: create child flows, known issue](https://learn.microsoft.com/power-automate/create-child-flows) |
| `clientdata.properties.connectionReferences` binds a connector through a connection reference in the solution | Each entry: `{"runtimeSource": "embedded", "connection": {"connectionReferenceLogicalName": "<logical name>"}, "api": {"name": "<connector>"}}`. The connection reference row must exist in the solution first (`POST connectionreferences` with `connectorid` and `connectionid`) | Found in our builds (2026-12, 2 flows; `get_flow` shows source `Embedded` and the reference's logical name) |

## Testing a flow a Dataverse row starts

| What happens | What to do instead | Source |
|---|---|---|
| A flow with the Dataverse trigger (*When a row is added, modified or deleted*) can start minutes after the row is written: runs for 6 rows written together started between 5 seconds and 13 minutes later, and rows written in the first minute after the flow was turned on or updated took longest. Meanwhile a job row still shows its first status | When testing, wait for every run (check the run history) for up to 15 minutes before calling a row failed; don't judge a job by its status after a minute or two. Wait a few minutes after turning the flow on before writing test rows | Found in our builds (2026-12, 2 batches of 6 rows) |

## Testing a flow a canvas app calls

| What happens | What to do instead | Source |
|---|---|---|
| The MCP's `run_flow` can't pass inputs to a Power Apps (V2) trigger: it refuses with `DirectApiTriggerInputsUnsupported`, even for the flow's owner | Test it as a child flow: a test flow with a manual trigger (`kind: "Button"`, which `run_flow` runs) calls it with `Run a Child Flow` and the inputs in `body` (`text`, `text_1` …). Read what came back with `get_run_action_content` on the child call (`which: outputs`). Then test it once from the app | Found in our builds (2026-12: refused 1 of 1; the child-flow route ran 6 of 6, success and failure paths) |

## Checking connections

| What happens | What to do instead | Source |
|---|---|---|
| `validate_flow` with `inSolution: true` warns "Solution flow binds connections without connection references" even when every connector is bound through a connection reference as above | Check the created flow with `get_flow` (`path: "properties.connectionReferences"`): each entry should show `source` `Embedded` and a `connectionReferenceLogicalName`. If it does, the warning is wrong for this flow; say so in your reply | Found in our builds (2026-12, 1 of 1) |

| The flow MCP's `list_connections` can hang: it sent nothing for 30 minutes and was aborted | Find the connection through Dataverse instead: `GET connectionreferences?$filter=connectorid eq '/providers/Microsoft.PowerApps/apis/<connector>'&$select=connectionreferencelogicalname,connectionid`, then reuse that `connectionid` | Found in our builds (2026-12, 1 of 1) |

## When the extractor is off

| What happens | What to do instead | Source |
|---|---|---|
| A child flow that is turned off fails every call to it with 400 `WorkflowTriggerIsNotEnabled` ("trigger is not enabled"). The caller's error scope then ends as Failed | Keep the fallback in every error scope (`pp-flows` → `error-handling.md`): it kept the raw scope result each time. After an import, check the extractor is on before testing anything else | Found in our builds (2026-12, 3 of 3) |

## Reading a user's roles

| What happens | What to do instead | Source |
|---|---|---|
| The roles flow's `List rows` on `roles` linked through `systemuserroles` returns only roles given to the user directly; a role the user holds through a team is missing, so that user lands on `scr_NonAuthorized` | When the project gives roles through teams, read those too and merge them into `user_roles`: a second `List rows` with FetchXML `role` → `teamroles` (from `roleid`) → `teammembership` (from `teamid`, filtered on `systemuserid`). Ask which way the project gives roles if `AGENTS.md` doesn't say | Found in our builds (2026-12: team role missing 3 of 3; the team query found it 1 of 1) |
