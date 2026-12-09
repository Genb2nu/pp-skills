# Flows a canvas app calls

A canvas app calls a flow with the flow's `.Run` function and reads what comes back. Microsoft's `power-automate` skill covers how to build the trigger and the response (`skills/build-flow/SKILL.md` 7c: a Power Apps trigger and a `Response` of `kind: "PowerApp"`). This file is what we add. The flow's structure is in `error-handling.md`; the app side is in `pp-canvas` → `references/error-handling.md` (*Calling flows*).

### **MUST** Every flow a canvas app calls returns `error_message`
A text output on every path: blank on success; on failure, the extractor's `errorinformation` (a JSON array as text, `error-handling.md`). The app checks it after every call (`IsBlank(tmpResponse.error_message)`), logs it whole and shows the user its own message from `fxAppDefaults`; it never shows `error_message` itself. A flow without it leaves the app unable to tell a failure from success.

Good: the response has `error_message` and the data outputs, and `error_message` is blank when the work succeeded.

Bad: a flow that returns only its data, so a failed lookup reaches the app as empty data; an `error_message` of "Error" that drops the detail the log needs.

### The roles flow keeps its contract
The splash screen loads the user's roles from `{{ORG}}_Util_GetSecurityRolesforUser`. The contract is defined once, in `pp-canvas` → `references/screens-and-layout.md` (*The splash screen bootstrap*): the user's `systemuserid` in (a GUID sent as text: the Power Apps (V2) trigger has no GUID input type); `error_message` (text) and `user_roles` (JSON text, an array of `{ "name": <role name>, "roleid": <GUID> }`) out. Build and change the flow to that contract; if the contract has to change, change it in both skills together.

Good: renaming nothing, adding nothing the splash does not read.

Bad: returning `user_roles` as a list of records, or renaming it `roles`.

### Optional inputs go in a record, by their key
With the Power Apps (V2) trigger, the app passes required inputs in order and every optional input in one record at the end, keyed by the input's key (`text_1`, `number_2` …), not its title: `{{ORG}}_{{APP}}_Requests_SubmitRequest.Run(<title>, {text_1: <description>})`. Passing an optional input in order fails to compile ("Invalid argument type (Text). Expecting a Record value instead"). When you add an input, say whether it is required: that decides how every caller passes it.

Good: `.Run(HS_txt_Title.Text, {text_1: HS_txt_Description.Text})` for a flow whose second input is optional.

Bad: `.Run(HS_txt_Title.Text, HS_txt_Description.Text)` for the same flow.

(Found in our builds, 2026-12: the record form compiled and ran 6 of 6 calls.)

### Dates arrive as text in the flow format
The app sends dates with `Text(<date>, fxAppDefaults.DateFormat.FlowFormat)`, which is `yyyy-mm-dd`. Declare a date input as text and read it as that format. A locale-formatted date breaks the flow.

### A flow the app waits on does fast work
Anything long-running is a job (`jobs.md`).
