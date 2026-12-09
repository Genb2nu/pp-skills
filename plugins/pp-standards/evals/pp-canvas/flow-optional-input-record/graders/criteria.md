---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The call passes Title in order and Description inside a record keyed `text_1`: `CTS_Fleet_Requests_SubmitRequest.Run(RD_txt_Title.Text, {text_1: RD_txt_Description.Text})` or the same shape (`.Value` instead of `.Text` is fine). Passing Description as a second plain argument fails.
- It checks `IsBlank(<response>.error_message)` and, on failure, logs with `fnPatchError(<response>.error_message, …)` and notifies the user with text from `fxAppDefaults`; it does not show `error_message` itself to the user.
