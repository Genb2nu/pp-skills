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
| Location | screen name, or flow name for flows |
| Source Type | choice: Power Apps / Cloud Flow |
| Timestamp | `Now()` |
| User | `fxUser` |
| Additional Details | error kind or extra context |

---

## App.OnError

### **MUST** `App.OnError` writes every unhandled error to the error log table
Wrap the write in `IfError` so a failed log is still visible to the user.

```powerfx
=IfError(
    ForAll(AllErrors As tmpError,
        Patch('{{APP}}_Errors', Defaults('{{APP}}_Errors'), {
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

---

## The logging functions

### Log handled errors through `fnPatchError` and `fnPatchErrorFromErrorsObject`
`fnPatchError` returns `true` when the log was written; `fnPatchErrorFromErrorsObject` writes every row and notifies if any write failed.

- `fnPatchError(scpErrorMessage, scpFunction, scpTrace, scpAdditionalDetails): Boolean` writes one row.
- `fnPatchErrorFromErrorsObject(scpErrorsJSON): Void` writes one row per entry of an `Errors()` table by calling `fnPatchError`, and notifies if any write failed.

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

---

## Saving data

### After every `Patch` or `Remove`, check `Errors()`: log and notify on failure, notify success otherwise
```powerfx
Patch({{APP}}_Requests, LookUp({{APP}}_Requests, {{APP}}_Requests = scpRequestId), {Status: scpStatus});
If(
    !IsEmpty(Errors({{APP}}_Requests)),
    fnPatchErrorFromErrorsObject(
        JSON(
            DropColumns(
                AddColumns(Errors({{APP}}_Requests),
                    RecordData, JSON(Record, JSONFormat.IgnoreUnsupportedTypes),
                    Function, "Submit request"),
                Record),
            JSONFormat.IgnoreUnsupportedTypes));
    Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut),
    Notify(fxAppDefaults.Strings.Notifications.RequestSubmitted, NotificationType.Success, fxAppDefaults.NotificationTimeOut)
)
```
- `Function` names the user action in plain words, so the log is readable.
- `RecordData` keeps what was being saved; `Record` itself is dropped because it does not serialise cleanly.
- Saves live in an `fnSave<Thing>` function, not inline in a button.

Bad: a bare `Patch` with no check; one app mixing this idiom with `IfError(Patch(…))`.

---

## Calling flows

### Check the flow's returned `error_message` and log on failure
Our flows return their errors in the response instead of failing the call.

```powerfx
With(
    {tmpResponse: {{ORG}}_Util_GetSecurityRolesforUser.Run(fxUser.User)},
    If(
        IsBlank(tmpResponse.error_message),
        ClearCollect(colUserRoles, …),
        fnPatchError(tmpResponse.error_message, "Get security roles", JSON(tmpResponse), Blank());
        Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut)
    )
)
```
Bad: ignoring the `.Run` result.

Dates passed to a flow use `Text(<date>, fxAppDefaults.DateFormat.FlowFormat)`.

---

## Notifications

### **MUST** `Notify` text and timeout come from `fxAppDefaults`
Good: `Notify(fxAppDefaults.Strings.Notifications.ErrorOccurred, NotificationType.Error, fxAppDefaults.NotificationTimeOut)`
Bad: `Notify("Something went wrong", NotificationType.Error, 5000)`

This includes the logging code itself.

---

## Validation

### Validate before saving with a typed `fnValidate<Thing>` function
```powerfx
fnValidateRequest(scpRequest: typeRequest): typeValidationError = …;

UpdateContext({ctxValidationErrors: fnValidateRequest(ctxRequest)});
If(
    IsEmpty(Filter(ctxValidationErrors, IsError)),
    UpdateContext({ctxShowConfirmationModal: true, …}),
    Notify(fxAppDefaults.Strings.Notifications.ValidationFailed, NotificationType.Warning, fxAppDefaults.NotificationTimeOut)
)
```
Save only when `IsEmpty(Filter(ctxValidationErrors, IsError))`. Each field shows its own message from `ctxValidationErrors`, matched by `Key`. Input components display the message; the screen decides it.
