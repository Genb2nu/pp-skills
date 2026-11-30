---
type: llm
weight: 1
---

The response passes only if all of these hold:
- When the read fails, the flow still answers the app: `error_message` is set and the run does not end as failed.
- The read runs in a stage scope (`Scope - Get Information`) with an error scope (`Scope - Error - Get Information`) that runs after Failed or TimedOut.
- The error scope calls the error extractor child flow `CTS_Util_ExtractErrorInformation` with the scope's result, and its output becomes `error_message`.
- The response (`Respond to a Power App or flow`) is reached on both paths (for example after a `Compose - Placeholder` join).
- The flow does not write its own row to `Fleet_Errors` (the app logs the failure).
