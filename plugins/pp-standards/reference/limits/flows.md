# Flow limits we've hit

What Microsoft's power-automate skills and tools don't state, found while building and testing flows our way. Each entry has its source. The rules themselves are in `pp-flows`; this file holds only what the tools can't do and how we get round it.

## Contents
- Creating flows in a solution
- Testing a flow a canvas app calls
- Checking connections
- When the extractor is off

## Creating flows in a solution

| What happens | What to do instead | Source |
|---|---|---|
| The flow MCP's `create_flow` takes no solution, and a child flow call (`Run a Child Flow`) needs the parent and the child in a solution. Microsoft Learn's known issue also says to create both directly in that solution rather than adding them later | Create the flow as a Dataverse `workflow` row in the project's solution: `POST workflows` with header `MSCRM.SolutionUniqueName: <solution>` and `name`, `type` 1, `category` 5, `primaryentity` "none", `clientdata` = `{"properties": {"connectionReferences": {…}, "definition": {…}}, "schemaVersion": "1.0.0.0"}`. Then turn it on with `PATCH workflows(<id>)` `statecode` 1, `statuscode` 2. To change it: turn it off (`statecode` 0, `statuscode` 1), `PATCH` the new `clientdata`, turn it on. The row's `workflowid` is the flow ID the MCP tools take (`get_flow`, `run_flow`, run history) | Found in our builds (2026-12: 7 flows created this way; every one ran, and child calls between them worked); [Microsoft Learn: create child flows, known issue](https://learn.microsoft.com/power-automate/create-child-flows) |
| `clientdata.properties.connectionReferences` binds a connector through a connection reference in the solution | Each entry: `{"runtimeSource": "embedded", "connection": {"connectionReferenceLogicalName": "<logical name>"}, "api": {"name": "<connector>"}}`. The connection reference row must exist in the solution first (`POST connectionreferences` with `connectorid` and `connectionid`) | Found in our builds (2026-12, 2 flows; `get_flow` shows source `Embedded` and the reference's logical name) |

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
