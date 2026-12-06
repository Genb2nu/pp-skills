# The error log table

Standing rule: every failure is recorded. The canvas app writes its failures to this table (`pp-canvas` → `references/error-handling.md`: `App.OnError`, `fnPatchError`, `fnPatchErrorFromErrorsObject`) and so does every cloud flow of the app (`pp-flows` → `references/error-handling.md`). How to create the table, its columns and the choice is Microsoft's (`dv-metadata`).

### **MUST** Every app has `{{APP}}_Errors`, shared by the app and its flows
One error log table per app, named so the app and its flows refer to it as `{{APP}}_Errors`. `{{APP}}_Errors` is the table's **plural display name** (the name a canvas app shows); set it explicitly when creating the table, because Microsoft's `dv-metadata` builds the plural by adding "s" to the display name. The app and all its flows write to the same table; a flow does not get a log table of its own.

Why: one table is where people look when something fails. The Location and Source Type columns tell an app failure from a flow failure, so a second table adds nothing and splits the record.

Good: `{{APP}}_Errors` with rows from `App.OnError` (Source Type `Power Apps`) and from a scheduled flow (Source Type `Cloud Flow`).

Bad: a `{{APP}}_FlowErrors` table beside it; one error table shared by several apps; an app with no error log table, so `App.OnError` has nowhere to write.

### **MUST** The table has the standard columns, with these display names
The app writes the columns by display name (`'Error Message'`, `'Source Type'`), so a different display name stops the app compiling.

A flow a canvas app calls writes no row: it returns the failure, and the app logs it as a `Power Apps` row. Only flows nobody waits on (Dataverse or Recurrence trigger) write `Cloud Flow` rows (`pp-flows` → `references/error-handling.md`).

| Column | Type | Written by the app | Written by a flow |
|---|---|---|---|
| Error Message | multiple lines of text, maximum length | the readable message (for a flow it called: the flow's `error_message`) | the failed action's `ErrorMessage` from the extractor |
| Error Trace | multiple lines of text, maximum length | the full error JSON (for a flow it called: the whole response) | the extractor's entry for the failed action |
| Function | text, 4,000 | what the app was doing ("Submit request") | the failed action's name (the extractor's `Source`) |
| Location | text, 4,000 | the screen name | `<flow display name>_<UTC time>` (the flow's `Compose - Flow ID`) |
| Source Type | choice: `Power Apps` / `Cloud Flow` | `Power Apps` | `Cloud Flow` |
| Timestamp | date and time, behaviour User local (stored in UTC) | `Now()` | `utcNow()` |
| User | lookup to `Users` | `fxUser` (the signed-in user's `Users` row) | left empty |
| Additional Details | multiple lines of text, maximum length | error kind or extra context | left empty |

Why the long columns: a single line of text holds 100 characters by default, and an error JSON is longer, so the log write fails and the error is lost.

Add other columns only when a project needs them, and say so in your reply.

Good: Source Type as a **local** choice (defined on `{{APP}}_Errors`, not a global choice) with exactly the options `Power Apps` and `Cloud Flow`. The app refers to it as `'Source Type ({{APP}}_Errors)'`, the name a local choice gets.

Bad: Source Type as a global choice shared with other tables (its name in the app changes); Source Type as free text, or options labelled `PowerApps` / `Flow`: the app writes `'Source Type ({{APP}}_Errors)'.'Power Apps'` and no longer compiles. User as a text column holding an email: the app writes a `Users` record.

### Not decided
The schema and logical names of the table and columns, the primary name column (a separate text column: Error Message stays multiple lines of text) and what fills it, who can read other people's error rows or delete them, auditing, and how long rows are kept have no standard yet. Follow Microsoft's dataverse skills and say in your reply what you chose.
