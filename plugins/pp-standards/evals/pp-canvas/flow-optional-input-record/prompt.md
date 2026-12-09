---
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`. The app already has `fnPatchError` and `fxAppDefaults` from our template.

The flow `CTS_Fleet_Requests_SubmitRequest` (Power Apps (V2) trigger) has two text inputs: Title (`text`, required) and Description (`text_1`, optional). It returns `error_message` and `request_id`. On `scr_RequestDetails` (abbreviation `RD`), write the `OnSelect` of `RD_btn_Submit` that sends `RD_txt_Title` and `RD_txt_Description` to the flow. Put only the formula in your reply.
