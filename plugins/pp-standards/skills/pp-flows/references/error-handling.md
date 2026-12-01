# Flow structure and error handling

Standing rule: every failure is recorded. How depends on who started the flow: a flow a canvas app calls returns the failure and the app logs it; a flow nobody waits on (Dataverse or Recurrence trigger) logs it to `{{APP}}_Errors` itself and ends as failed. One row per failed stage, either way: within a stage, the first failed action stops the rest, so the first failure is the one recorded.

## Contents
- Every flow has the same frame
- Each stage has its own error scope, which calls the extractor
- The extractor flow `{{ORG}}_Util_ExtractErrorInformation`
- A flow the app calls returns the error; the app logs it
- A flow nobody waits on logs the error and ends as failed
- The log row a flow writes

### **MUST** Every flow has the same frame
In this order (a flow nobody waits on starts with `Compose - Flow ID`, *The log row a flow writes*):
1. `Initialize variable - <Name>` for each variable, including the one that collects errors: `vErrorMessages` (array) in a flow nobody waits on; `vErrorMessage` (text) in a flow the app calls.
2. `Compose - Flow Values`: the trigger inputs and the flow's constants (status values, role names, limits) in one record. Later actions read `outputs('Compose_-_Flow_Values')?['…']`, never the trigger or a literal again.
3. The work in stage scopes, in order: `Scope - Get Information` (reads), then any other stages, then `Scope - Do Action` (writes) — only when the flow writes; a read-only flow ends after `Scope - Get Information`. Each stage runs after the previous one succeeded.
4. After each stage, its error scope (next rule).
5. The end: a response (app-called) or the log-and-terminate block (background), below.

Why: every flow reads the same way, the failing stage is named in the run history and in the log, and a constant lives in one place.

```text
Compose - Flow ID                      (flow nobody waits on only)
Initialize variable - vErrorMessages
Compose - Flow Values
Scope - Get Information
Scope - Error - Get Information        runAfter: Scope - Get Information Failed, TimedOut
Scope - Do Action                      runAfter: Scope - Get Information Succeeded
Scope - Error - Do Action              runAfter: Scope - Do Action Failed, TimedOut
<the end: response, or log and terminate>
```

### **MUST** Each stage has its own error scope, which calls the extractor
`Scope - Error - <Stage>` runs after `Scope - <Stage>` has failed or timed out. Inside it:
1. `Run a Child Flow - Error - <Stage>` calls `{{ORG}}_Util_ExtractErrorInformation` with `@string(result('Scope_-_<Stage>'))`.
2. The result (`errorinformation`) is appended to `vErrorMessages` (`Append to array variable - <Stage> Errors`), or set into `vErrorMessage` in a flow the app calls.
3. A fallback runs after the child flow call **Failed or TimedOut** and keeps `@{string(result('Scope_-_<Stage>'))}` unparsed, so a failure is never lost when the extractor itself fails: `Append to array variable - <Stage> Error Fallback` into `vErrorMessages` in a flow nobody waits on; `Set variable - <Stage> Error Fallback` into `vErrorMessage` in a flow the app calls.

Read the extractor's result as `body('Run_a_Child_Flow_-_Error_-_<Stage>')?['errorinformation']`.

How to call the child flow in a definition: `extractor-flow.md` (*Calling it*).

Keep actions that can fail at the stage's top level, or give a loop or condition its own inner scope and error scope: `result()` returns only the scope's top-level actions, so a failure deep inside an `Apply to each` or a `Condition` reaches the extractor only as the generic "An action failed" of its container.

Bad: one catch for the whole flow; reading `actions('…')?['error']` of one action by hand; an error scope that also runs after Skipped (it then runs when an earlier stage failed and this one never ran, and records the same failure twice).

### **MUST** The extractor flow `{{ORG}}_Util_ExtractErrorInformation`
Every flow reads its errors through this one child flow, so every failure carries the same fields. Each environment has it (a `Util` flow, shared by the apps). If it doesn't exist yet, say so and ask the user; don't write the error parsing inline. Its contract (input: the failed scope's result as text; output: `errorinformation`, a JSON array of `ErrorCode`, `ErrorMessage`, `Source`, `result`) and how it is built: `extractor-flow.md`.

### **MUST** A flow the app calls returns the error; the app logs it
A flow with the Power Apps (V2) trigger:
- `Compose - Placeholder` runs after the last stage scope with every status (Succeeded, Failed, Skipped, TimedOut): the point where both paths meet.
- `Respond to a Power App or flow` runs after **every** error scope (Succeeded, Failed, Skipped, TimedOut) and `Compose - Placeholder` (Succeeded, Skipped), so it never answers before an error has been recorded, and still answers when an error scope itself fails. Its `error_message` output is `vErrorMessage`: blank on success, the extractor's `errorinformation` on failure. The other outputs carry the data, each from its own variable (`Initialize variable - v<Output>` in the frame, set as the last action of its stage): the response reads only variables, never an action inside a scope that may have failed or not run.
- The run succeeds either way. The app always gets an answer.
- The flow does **not** write a log row. The app checks `error_message` and logs it with `fnPatchError(tmpResponse.error_message, "<what the call was for>", JSON(tmpResponse), …)` (`pp-canvas` → `references/error-handling.md`, *Calling flows*).

Why: the app knows the screen and the user, and one failure gives one row. A flow that throws leaves the app with no message to log.

Bad: a failed run with no response; the flow and the app each writing a row for the same failure.

### **MUST** A flow nobody waits on logs the error and ends as failed
A flow with a Dataverse or Recurrence trigger has no one to answer. After its last error scope, `Condition - If Error Terminate Flow` runs after every stage and error scope (any status) and checks `length(variables('vErrorMessages'))`. If there are errors:
1. A job-processing flow sets its job row's status to Failed, in its own `Scope - Update Status as Failed` with its own error scope.
2. `Apply to each - vErrorMessages`: `Add a new row - Error Table`, one row per entry (next rule).
3. `Terminate - Failed` (run after the log loop with any status, so a failed log write still ends the run as failed): `runStatus` Failed, `runError` `{"code": "Error", "message": "@{join(variables('vErrorMessages'), ', ')}"}`.

A job-processing flow sets its job row to In Progress as the first action of `Scope - Get Information`, and to Completed as the last action of `Scope - Do Action` (`jobs.md`).

Why: the log row is the only record anyone will see, the job row shows it failed, and the run history shows it failed.

Bad: logging the error and letting the run end as succeeded; a job left In Progress after its flow failed.

### The log row a flow writes
`Compose - Flow ID` is the first action of a background flow: `@{workflow()?['tags/flowDisplayName']}_@{utcNow()}`.

| Column | Holds |
|---|---|
| Error Message | `string(coalesce(json(items('Apply_to_each_-_vErrorMessages'))?[0]?['ErrorMessage'], 'Error extractor failed: see Error Trace'))` |
| Error Trace | `items('Apply_to_each_-_vErrorMessages')` (the whole entry as text: the extractor's array, or the raw scope result from a fallback) |
| Function | `json(items('Apply_to_each_-_vErrorMessages'))?[0]?['Source']` (the failed action) |
| Location | `outputs('Compose_-_Flow_ID')`: the flow's name and the run's start time |
| Source Type | the option value of `Cloud Flow` in the local choice `Source Type ({{APP}}_Errors)`: the Dataverse connector takes the number, not the label (look it up with `dv-metadata`) |
| Timestamp | `utcNow()` |

User and Additional Details are left empty by a flow.

Why: Location tells which flow and which run; Function tells which action. Together they find the run in the history.
