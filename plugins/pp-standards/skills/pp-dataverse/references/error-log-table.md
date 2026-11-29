# The error log table

Standing rule: every failure is recorded. The canvas app writes its failures to this table (`pp-canvas` → `references/error-handling.md`: `App.OnError`, `fnPatchError`, `fnPatchErrorFromErrorsObject`) and so does every cloud flow of the app (`pp-flows` → `references/error-handling.md`). How to create the table, its columns and the choice is Microsoft's (`dv-metadata`).

### **MUST** Every app has `{{APP}}_Errors`, shared by the app and its flows
One error log table per app, named so the app and its flows refer to it as `{{APP}}_Errors`. The app and all its flows write to the same table; a flow does not get a log table of its own.

Why: one table is where people look when something fails. The Location and Source Type columns tell an app failure from a flow failure, so a second table adds nothing and splits the record.

Good: `{{APP}}_Errors` with rows from `App.OnError` (Source Type `Power Apps`) and from the roles flow (Source Type `Cloud Flow`).

Bad: a `{{APP}}_FlowErrors` table beside it; one error table shared by several apps; an app with no error log table, so `App.OnError` has nowhere to write.

### **MUST** The table has the standard columns, with these display names
The app writes the columns by display name (`'Error Message'`, `'Source Type'`), so a different display name stops the app compiling.

| Column | Type | Written by the app | Written by a flow |
|---|---|---|---|
| Error Message | text | the readable message | the readable message (the flow's `error_message`) |
| Error Trace | text | the full error JSON | the full error detail of the failed action |
| Function | text | what the app was doing ("Submit request") | what the flow was doing ("Get security roles") |
| Location | text | the screen name | the flow's name |
| Source Type | choice: `Power Apps` / `Cloud Flow` | `Power Apps` | `Cloud Flow` |
| Timestamp | date and time | `Now()` | no standard yet |
| User | lookup to `Users` | `fxUser` (the signed-in user's `Users` row) | no standard yet |
| Additional Details | text | error kind or extra context | no standard yet |

Add other columns only when a project needs them, and say so in your reply.

Good: a Source Type choice with exactly the options `Power Apps` and `Cloud Flow`.

Bad: Source Type as free text, or options labelled `PowerApps` / `Flow`: the app writes `'Source Type ({{APP}}_Errors)'.'Power Apps'` and no longer compiles. User as a text column holding an email: the app writes a `Users` record.

### Not decided
The schema and logical names of the table and columns, the length of the text columns, whether Source Type is a choice of its own or a shared (global) choice, who can read or delete error rows, auditing, and how long rows are kept have no standard yet. Follow Microsoft's dataverse skills and say in your reply what you chose.
