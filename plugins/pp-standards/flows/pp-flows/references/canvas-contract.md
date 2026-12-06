# Flows a canvas app calls

A canvas app calls a flow with the flow's `.Run` function and reads what comes back. Microsoft's `power-automate` skill covers how to build the trigger and the response (`skills/build-flow/SKILL.md` 7c: a Power Apps trigger and a `Response` of `kind: "PowerApp"`). This file is what we add. The flow's structure is in `error-handling.md`; the app side is in `pp-canvas` → `references/error-handling.md` (*Calling flows*).

### **MUST** Every flow a canvas app calls returns `error_message`
A text output on every path: blank on success; on failure, the extractor's `errorinformation` (a JSON array as text, `error-handling.md`). The app checks it after every call (`IsBlank(tmpResponse.error_message)`), logs it whole and shows the user its own message from `fxAppDefaults`; it never shows `error_message` itself. A flow without it leaves the app unable to tell a failure from success.

Good: the response has `error_message` and the data outputs, and `error_message` is blank when the work succeeded.

Bad: a flow that returns only its data, so a failed lookup reaches the app as empty data; an `error_message` of "Error" that drops the detail the log needs.

### The roles flow keeps its contract
The splash screen loads the user's roles from `{{ORG}}_Util_GetSecurityRolesforUser`. The contract is defined once, in `pp-canvas` → `references/screens-and-layout.md` (*The splash screen bootstrap*): the user's `systemuserid` in (a GUID sent as text); `error_message` (text) and `user_roles` (JSON text, an array of `{ "name": <role name>, "roleid": <GUID> }`) out. Build and change the flow to that contract; if the contract has to change, change it in both skills together.

Good: renaming nothing, adding nothing the splash does not read.

Bad: returning `user_roles` as a list of records, or renaming it `roles`.

### Dates arrive as text in the flow format
The app sends dates with `Text(<date>, fxAppDefaults.DateFormat.FlowFormat)`, which is `yyyy-mm-dd`. Declare a date input as text and read it as that format. A locale-formatted date breaks the flow.

### A flow the app waits on does fast work
Anything long-running is a job (`jobs.md`).
