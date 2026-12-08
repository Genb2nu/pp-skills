# Canvas error handling

## Contents
- The error log table
- App.OnError
- The logging functions
- Saving data
- Calling flows
- Notifications
- Validation

**Every failure is recorded.** An error the user sees and the database does not is a defect.

---

## The error log table

Every app has an error log table, `{{APP}}_Errors`, shared with the app's cloud flows:

| Column | Holds |
|---|---|
| Error Message | readable message |
| Error Trace | full error JSON |
| Function | what the app was doing ("Submit request") |
| Location | screen name (a flow's own rows: `<flow display name>_<UTC time>`) |
| Source Type | choice: Power Apps / Cloud Flow |
| Timestamp | `Now()` |
| User | `fxUser` |
| Additional Details | error kind or extra context |

---

## App.OnError

### **MUST** `App.OnError` writes every unhandled error to the error log table
Write all errors in one `Collect` call, and wrap it in `IfError` so a failed log is still visible to the user.

```powerfx
=IfError(
    Collect('{{APP}}_Errors',
        ForAll(AllErrors As tmpError, {
            'Error Message': tmpError.Message,
            'Source Type': 'Source Type ({{APP}}_Errors)'.'Power Apps',
            Location: App.ActiveScreen.Name,
            Function: tmpError.Source,
            'Error Trace': JSON(tmpError),
            'Additional Details': Text(tmpError.Kind),
            Timestamp: Now(),
            User: fxUser })),
    Notify(fxAppDefaults.Strings.ErrorLogFailed, NotificationType.Error, fxAppDefaults.NotificationTimeOut)
);
Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut)
```
Bad: `ForAll(AllErrors As tmpError, Patch('{{APP}}_Errors', …))` — one network call per error, and the app checker flags it.

---

## The logging functions

### Log handled errors through `fnPatchError` and `fnPatchErrorFromErrorsObject`
`fnPatchError` returns `true` when the log was written; `fnPatchErrorFromErrorsObject` writes every row in one `Collect` and notifies if the write failed.

- `fnPatchError(scpErrorMessage, scpFunction, scpTrace, scpAdditionalDetails): Boolean` writes one row.
- `fnPatchErrorFromErrorsObject(scpErrorsJSON): Void` writes one row per entry of an `Errors()` table in one `Collect` (the same reason as `App.OnError`), and notifies if the write failed. It never calls `fnPatchError` in a `ForAll`.

Why `fnPatchError`'s return value matters: if success returns `false`, the caller reads every successful log as a failure and tells the user logging failed.

Good:
```powerfx
fnPatchError(scpErrorMessage: Text, scpFunction: Text, scpTrace: Text, scpAdditionalDetails: Text): Boolean =
{
    IfError(
        Patch('{{APP}}_Errors', Defaults('{{APP}}_Errors'), {
            'Error Message': scpErrorMessage, Function: scpFunction, 'Error Trace': scpTrace,
            'Additional Details': scpAdditionalDetails,
            'Source Type': 'Source Type ({{APP}}_Errors)'.'Power Apps',
            Location: App.ActiveScreen.Name, Timestamp: Now(), User: fxUser });
        true,
        false
    )
};
```
Bad: `IfError(Patch(…); false, true)` — returns `false` on success.

### A caller of `fnPatchError` notifies when the log failed
Good: `If(!fnPatchError(…), Notify(fxAppDefaults.Strings.ErrorLogFailed, NotificationType.Error, fxAppDefaults.NotificationTimeOut))`
Bad: `fnPatchError(…);` with the result dropped — a failed log is never shown.

---

## Saving data

### Wrap every `Patch` or `Remove` in `IfError`: log the `Errors()` rows and notify on failure, notify success otherwise
Saves live in an `fnSave<Thing>` function that returns `true` on success.

```powerfx
fnSaveRequest(scpRequest: typeRequest): Boolean = {
    IfError(
        Patch({{APP}}_Requests, Defaults({{APP}}_Requests), {
            Title: scpRequest.Title,
            'Due Date': scpRequest.DueDate }),
        fnPatchErrorFromErrorsObject(
            JSON(
                DropColumns(
                    AddColumns(Errors({{APP}}_Requests),
                        RecordData, JSON(Record, JSONFormat.IgnoreUnsupportedTypes),
                        Function, "Submit request"),
                    Record),
                JSONFormat.IgnoreUnsupportedTypes));
        Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut);
        false,
        Notify(fxAppDefaults.Strings.Notifications.RequestSubmitted, NotificationType.Success, fxAppDefaults.NotificationTimeOut);
        true
    )
};
```
- The save takes the validated record that Submit built (Validation, below). To update instead of create, pass the row's ID too and `Patch` the `LookUp({{APP}}_Requests, '<primary key column>' = scpRequestId)` instead of `Defaults(…)`. Compare the primary key column, never the table: in canvas it shows as the table's singular display name (`'Request'`); check it with `get_data_source_schema`.
- `IfError` handles the error, so it does not also reach `App.OnError`: the failure is logged once and the user sees one message. An unwrapped `Patch` returns an error that bubbles up to `App.OnError` even when you check `Errors()`, so it is logged and notified twice.
- `Errors(<source>)` is used only to build the log rows inside the error branch.
- `Function` names the user action in plain words, so the log is readable.
- `RecordData` keeps what was being saved; `Record` itself is dropped because it does not serialise cleanly.
- Only when the save returns `true` does the screen run `<Abbr>_btn_Initialize`, which resets the inputs, dirty flag and validation and reloads, so a second Save cannot create a duplicate; a failed save keeps the user's input:
  `If(fnSaveRequest(…), Select(XX_btn_Initialize))`.
- The success `Notify` is the save confirmation; we add no in-screen receipt.

Bad: a bare `Patch` followed by `If(!IsEmpty(Errors(…)), …)`; an `fnSave<Thing>` that returns `Void`, so the screen cannot tell whether it worked.

### Sample data: a seed named formula, loaded once into a collection, saved with the same idiom
Until the real table exists (a prototype, a demo), the app works on sample data the same way it will work on the table, so swapping in the table later changes only the loader and the save's target.

```powerfx
// App.Formulas: the seed. TODO: replace with {{APP}}_Requests when the table exists.
// fxEnum.RequestStatuses: the project's own example.
fxSampleRequests = Table(
    { Id: 1, Title: "Sample request 1", Status: fxEnum.RequestStatuses.Open },
    { Id: 2, Title: "Sample request 2", Status: fxEnum.RequestStatuses.Closed }
);
// Loads once, so edits made in this session are kept.
fnCollectRequests(): Void = { If(IsEmpty(colRequests), ClearCollect(colRequests, fxSampleRequests)) };
// The save idiom, with the collection as the target.
fnSaveRequest(scpRequest: typeRequest): Boolean = {
    IfError(
        // Create (no Id yet): Defaults with the next Id; update: the row with this Id.
        Patch(colRequests,
            If(IsBlank(scpRequest.Id), Defaults(colRequests), LookUp(colRequests, Id = scpRequest.Id)),
            { Id: Coalesce(scpRequest.Id, Max(colRequests, Id) + 1), Title: scpRequest.Title, Status: scpRequest.Status }),
        fnPatchErrorFromErrorsObject(
            JSON(ForAll(AllErrors As tmpError, { Message: tmpError.Message, Function: "Save request", Error: Text(tmpError.Kind) }),
                JSONFormat.IgnoreUnsupportedTypes));
        Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut);
        false,
        Notify(fxAppDefaults.Strings.Notifications.RequestSubmitted, NotificationType.Success, fxAppDefaults.NotificationTimeOut);
        true
    )
};
```
- Screens read the collection, never the seed, so they don't change when the table arrives.
- Log failures as for a real save (one row per error, `Function` naming the action); a successful sample save logs nothing.
- List the sample data as a `// TODO:` placeholder in your reply.

---

## Calling flows

### Check the flow's returned `error_message` and log on failure
Our flows return their errors in the response instead of failing the call.

```powerfx
With(
    {tmpResponse: {{ORG}}_Util_GetSecurityRolesforUser.Run(Text(fxUser.User))},
    If(
        IsBlank(tmpResponse.error_message),
        ClearCollect(colUserRoles, …),
        If(!fnPatchError(tmpResponse.error_message, "Get security roles", JSON(tmpResponse), Blank()),
            Notify(fxAppDefaults.Strings.ErrorLogFailed, NotificationType.Error, fxAppDefaults.NotificationTimeOut));
        Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut)
    )
)
```
Bad: ignoring the `.Run` result.

Dates passed to a flow use `Text(<date>, fxAppDefaults.DateFormat.FlowFormat)`.

Required inputs go in order; optional inputs go in one record at the end, keyed by the input's key: `.Run(<title>, {text_1: <description>})` (`pp-flows` → `references/canvas-contract.md`, *Optional inputs go in a record*).

---

## Notifications

### **MUST** `Notify` text and timeout come from `fxAppDefaults`
Good: `Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut)`
Bad: `Notify("Something went wrong", NotificationType.Error, 5000)`

This includes the logging code itself.

---

## Validation

### Validate before saving with a typed `fnValidate<Thing>` function
At Submit, build the record from the inputs once, then validate it, and save that same record (from the confirmation modal's Confirm, when the design asks for a confirmation before submit). Never validate or save the record the screen loaded: it does not hold what the user typed. Take only its Id from the loaded record.

```powerfx
// One row per rule; IsError is true when the rule fails.
fnValidateRequest(scpRequest: typeRequest): typeValidationError = Table(
    { Key: fxEnum.RequestFields.Title,   ErrorMessage: fxAppDefaults.Strings.ErrorMessages.Required, IsError: IsBlank(scpRequest.Title) },
    { Key: fxEnum.RequestFields.DueDate, ErrorMessage: fxAppDefaults.Strings.ErrorMessages.Required, IsError: IsBlank(scpRequest.DueDate) }
);

// Submit: build from the inputs
UpdateContext({ctxRequest: {
    Id: ctxSelectedRequest.Id,   // blank on a new record; the only field not read from an input
    Title: RD_cmp_Title.Text,
    DueDate: DateValue(RD_cmp_DueDate.SelectedDate),
    Priority: RD_cmp_Priority.SelectedText
}});
UpdateContext({ctxValidationErrors: fnValidateRequest(ctxRequest)});
If(
    IsEmpty(Filter(ctxValidationErrors, IsError)),
    UpdateContext({ctxShowConfirmationModal: true, …}),
    Notify(fxAppDefaults.Strings.Notifications.ValidationFailed, NotificationType.Warning, fxAppDefaults.NotificationTimeOut)
)
```
The modal's Confirm then runs `If(fnSaveRequest(ctxRequest), Select(RD_btn_Initialize))` (*Saving data*).

- Save only when `IsEmpty(Filter(ctxValidationErrors, IsError))`.
- Messages come from `fxAppDefaults.Strings.ErrorMessages`, one member per rule.
- Each field shows its own message from `ctxValidationErrors`, matched by `Key`. Input components display the message; the screen decides it.
- Keys are `fxEnum.<Thing>Fields` members holding the Dataverse logical column names (`fxEnum.RequestFields.Title`), because the validation function and every field compare them: `ErrorMessage: =LookUp(ctxValidationErrors, Key = fxEnum.RequestFields.Title && IsError).ErrorMessage`.
- `<Abbr>_btn_Initialize` clears old messages with `UpdateContext({ctxValidationErrors: Blank()})`.

A plain field (no component library; a modern input has `ValidationState`, no `ErrorMessage`) is a label, the input and its error label, in the card:
```yaml
- RD_lbl_TitleLabel:
    Control: ModernText
    Properties:
      Text: =fxAppDefaults.Strings.FieldLabels.Title   # FieldLabels: the app's own group in fxAppDefaults.Strings
      AutoHeight: =true
- RD_txt_Title:
    Control: ModernTextInput
    Properties:
      Default: =ctxSelectedRequest.Title
      ValidationState: =If(IsBlank(LookUp(ctxValidationErrors, Key = fxEnum.RequestFields.Title && IsError)), "None", "Error")   # values: describe_control
      OnChange: |-
        =UpdateContext({ctxIsDirty: true})
- RD_lbl_TitleError:
    Control: ModernText
    Properties:
      Text: =LookUp(ctxValidationErrors, Key = fxEnum.RequestFields.Title && IsError).ErrorMessage
      Visible: =!IsBlank(Self.Text)
      Color: =fxTheme.Colors.Error100
      AutoHeight: =true
```
The card's computed `Height` adds the error label only when it is visible: `+ If(RD_lbl_TitleError.Visible, RD_lbl_TitleError.Height + Self.LayoutGap, 0)` (`screens-and-layout.md`, *Containers, not coordinates*).
