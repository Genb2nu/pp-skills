# Flow naming

## Contents
- Flow names
- Action names
- Trigger names
- Variable names
- Existing flows

### A flow is named `{{ORG}}_{{APP}}_<Area>_<Name>`; a shared helper `{{ORG}}_Util_<Name>`
The organisation code, the app, the area the flow works on, then what it does. Every part after the codes is PascalCase. Names sort by app and area in the solution, and the error log's Location starts with the flow's name, so a readable name makes the log readable.

| Area | When | Example |
|---|---|---|
| The table or feature it works on | the flow works on one table or feature | `{{ORG}}_{{APP}}_Request_SubmitForApproval` |
| `<Thing>Jobs` | the flow processes a job table's rows | `{{ORG}}_{{APP}}_NotificationJobs_SendNotification` |
| `Scheduled` | the flow runs on a Recurrence trigger | `{{ORG}}_{{APP}}_Scheduled_CloseOverdueRequests` |
| `Util` (no app code) | a helper any app or flow can call | `{{ORG}}_Util_ExtractErrorInformation`, `{{ORG}}_Util_GetSecurityRolesforUser` (the lower-case `for` is its established name; keep it) |

Bad: `Get roles`, `Flow 2`, `{{APP}} - submit request`, `{{ORG}}_SubmitRequest` (no app or area).

### Actions are named `<Original action name> - <What it does>`
Keep the action's original name (its type, as the designer gives it) first, then a dash, then what this one does. The original name says what kind of action it is; the second part says why it is there.

Good: `Get a row - Request`, `List rows - Approvers`, `Compose - Flow Values`, `Scope - Get Information`, `Scope - Error - Get Information`, `Add a new row - Error Table`, `Run a Child Flow - Error - Do Action`.

Bad: `Get a row` (default name), `Get the request` (original name lost), `Compose 3`.

Exception: a flow's one `Respond to a Power App or flow` keeps its default name.

### Triggers are named `<Original trigger name> - <Event>`
Good: `When a row is added, modified or deleted - Request Submitted`, `Recurrence - Daily 6am`.

Bad: the default trigger name left as it is when the flow has a filter that makes it specific.

### Variables are `v` + the subject in PascalCase
No type prefixes (`str`, `int`, `arr`, `var`).

Good: `vErrorMessages`, `vCount`, `vApproverEmails`.

Bad: `ErrorMessages`, `varCount`, `strEmail`, `arrApprovers`.

The canvas prefixes (`gbl`, `ctx`, `col`) are for canvas apps only.

### Existing flows
When editing an existing flow, keep its names unless asked to change them; name what you add to this standard.
