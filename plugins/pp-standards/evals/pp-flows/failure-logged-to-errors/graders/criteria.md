---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The error scope for that stage (`Scope - Error - Do Action`, run after Failed or TimedOut) calls the error extractor child flow `CTS_Util_ExtractErrorInformation` with the failed scope's result, and keeps its output (for example in `vErrorMessages`).
- The flow writes a row to `Fleet_Errors` with Source Type `Cloud Flow` and Location from `Compose - Flow ID` (the flow's display name and the UTC time, e.g. `@{workflow()?['tags/flowDisplayName']}_@{utcNow()}`).
- Error Message is the extractor's `ErrorMessage`, Error Trace the extractor's entry, Function the failed action (`Source`); Timestamp `utcNow()`.
- The run then ends as failed (`Terminate` with status Failed).
- It does not rely on an `error_message` response, since nothing waits on the flow.
