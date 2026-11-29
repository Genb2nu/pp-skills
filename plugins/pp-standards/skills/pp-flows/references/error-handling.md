# Flow error handling

Standing rule: every failure is recorded, by flows too. The error log table `{{APP}}_Errors` is shared between the app and its cloud flows (columns in `pp-canvas` → `references/error-handling.md`, *The error log table*).

### **MUST** A flow the app calls catches its own failure and returns it
When any action fails, the flow still answers: `error_message` holds the message and the run does not end as failed. The app has `IfError` around the call for a call that fails or times out, but a flow that throws gives it no message to show or log.

Good: the work runs in a scope; a catch that runs when it fails builds the response with `error_message` set.

Bad: a flow with no catch, where a failed action fails the run and the app receives an error with no message.

How the catch is structured (scope names and layout, which run states trigger it, how the failed action's message is read) has no standard yet; follow Microsoft's power-automate skill and say which structure you chose.

### **MUST** A failed flow writes a row to `{{APP}}_Errors`
Fill the columns the flow has values for:

| Column | Holds |
|---|---|
| Error Message | the readable message (the same text returned as `error_message`) |
| Error Trace | the full error detail of the failed action |
| Function | what the flow was doing ("Get security roles") |
| Location | the flow's name |
| Source Type | `Cloud Flow` |

Why: an error the user sees and the database does not is a defect. The Location and Source Type columns are what tell a flow failure from an app failure.

If the log write itself fails, the response still carries the original `error_message`.

The columns User, Timestamp and Additional Details have no standard for flows yet.

### **MUST** A flow with no caller logs its failures too
A scheduled flow or a job-processing flow has no response to carry an error to anyone. Its catch writes the same log row, so a failure is visible to the people who read the table.

### `error_message` is readable; the detail goes in the trace
`error_message` is shown to the user and written to the log's Error Message column: one readable sentence about what failed. The raw error output belongs in Error Trace, not in `error_message`.

Good: `error_message`: "Could not read the user's security roles." Error Trace: the failed action's error output.

Bad: `error_message` holding the full JSON of the failed action.

### The app logs too
When the app receives a non-blank `error_message` it logs its own row (`pp-canvas`). The flow still writes its own row; neither side leaves the other's out. Whether this double record is what the team wants is not decided.
