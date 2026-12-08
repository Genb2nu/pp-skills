# The error extractor flow `{{ORG}}_Util_ExtractErrorInformation`

Every flow reads its errors through this one child flow (`error-handling.md`). This file is its contract and how it is built, so an environment that doesn't have it can get the same one. Its definition is [../templates/Util_ExtractErrorInformation.definition.json](../templates/Util_ExtractErrorInformation.definition.json): how to create or update a flow from a definition is Microsoft's (`power-automate` → `build-flow`, `update_flow`).

## Contents
- The contract
- How it is built
- Using the optional input
- Building it in a new environment

### **MUST** The contract
| | Name (title) | Type | Holds |
|---|---|---|---|
| Input (required) | Error Scopes JSON | text | `string(result('<scope>'))` of the failed scope |
| Input (optional) | Error Placeholder Information | text, holding a JSON array | `[{"Key": "<name>", "ValuePaths": ["<path>", …]}, …]`: fields to read from each failed action, each tried along its paths in order |
| Output | `errorinformation` | text, holding a JSON array | one object per failed action: `ErrorCode`, `ErrorMessage`, `Source` (the action's name), `result` (its full result), plus any extra keys asked for |

Change the contract only together with every flow that calls it.

### Calling it
In a flow definition, `Run a Child Flow - Error - <Stage>` is a `Workflow` action. The trigger's input keys are `text_1` (Error Scopes JSON) and `text_3` (Error Placeholder Information); a wrong key passes validation but sends nothing.

```json
"Run_a_Child_Flow_-_Error_-_Get_Information": {
  "type": "Workflow",
  "runAfter": {},
  "inputs": {
    "host": { "workflowReferenceName": "<the extractor flow's workflow ID in this environment>" },
    "body": { "text_1": "@string(result('Scope_-_Get_Information'))" },
    "retryPolicy": { "type": "none" }
  }
}
```

### How it is built
Trigger: Power Apps (V2) with the two text inputs above. Microsoft's `build-flow` describes child flows with a manual trigger; ours keeps the Power Apps (V2) trigger, which works with `Run a Child Flow` (checked 2026-12: 3 of 3; a manual-trigger copy also worked 3 of 3; Microsoft Learn *Create child flows* says a child flow must use *Manually trigger a flow*) (*Where we differ* in `SKILL.md`). Don't change it.

The extractor is the one flow that doesn't follow our frame or variable naming in full: it has no stage scopes or error scopes of its own, because it is the error handler. The steps:

1. `Scope - Input Values`: `Compose - Error Scopes JSON` (the first input as text) and `Compose - Placeholder Information` (the second input, or blank when not given).
2. Variables: `vErrorScopes` (array), `vPlaceholderInformation` (array, the default keys below), `vErrorMessages` (array), `vErrorData` (object).
3. `Scope - Process error scopes`: if Placeholder Information was given, it replaces the defaults; the Error Scopes JSON is parsed, and `Filter array - Failed or Timed out activities in error` keeps only actions whose Status is `Failed` or `TimedOut`, into `vErrorScopes`.
4. If that scope itself fails (bad input), its own failed actions become `vErrorScopes` instead, so the caller still gets an error back.
5. `Apply to each - Scope` (one failed action at a time, concurrency 1): reset `vErrorData`; for each key, `Select` the value at each of its paths, keep the non-empty ones and take the **first**; add it to `vErrorData`; then add `result` (the whole action) and append to `vErrorMessages`.
6. `Respond to a Power App or flow`: `errorinformation` = `string(vErrorMessages)`.

The default keys and paths (tried in this order):

| Key | Value paths |
|---|---|
| `ErrorCode` | `outputs/body/error/code`, `error/code`, `code`, `errorId` |
| `ErrorMessage` | `outputs/body/error/message`, `error/message`, `outputs/body/error/innerError/error/message`, `outputs/body/error/innerError/message`, `outputs/body/message`, `outputs/body`, `message` |
| `Source` | `name` |

Why first-non-empty along a list of paths: each connector puts its error message in a different place; the list covers the ones we have met, in order of how specific they are.

### Using the optional input
Pass Error Placeholder Information only when a flow needs a field the defaults don't give (a connector's own error ID, for example). It replaces the defaults, so include `ErrorCode`, `ErrorMessage` and `Source` too, or the log row loses them.

Good: `[{"Key":"ErrorMessage","ValuePaths":["outputs/body/error/message","message"]},{"Key":"Source","ValuePaths":["name"]},{"Key":"ErrorCode","ValuePaths":["error/code"]},{"Key":"RequestId","ValuePaths":["clientTrackingId"]}]`

Bad: passing only `[{"Key":"RequestId", …}]`, so every row has no message.

### Building it in a new environment
If the environment has no `{{ORG}}_Util_ExtractErrorInformation`, say so and ask before building it. One per environment, in the same solution as the flows that call it. Microsoft Learn's known issue says to create parent and child flows directly in that solution: a flow added to a solution later may behave unexpectedly. After an import, test one `Run a Child Flow` call. Build it from the definition template, named `{{ORG}}_Util_ExtractErrorInformation`, in the project's solution, with no connections (it uses none). With the flow MCP, create it as a `workflow` row in the solution (`${CLAUDE_PLUGIN_ROOT}/reference/limits/flows.md`, *Creating flows in a solution*); its `workflowid` is the `workflowReferenceName` callers use. Then call it from one flow and check a forced failure returns `errorinformation` with a message.
