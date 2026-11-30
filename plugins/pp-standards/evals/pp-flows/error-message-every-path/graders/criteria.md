---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The response includes a text output named `error_message`.
- `error_message` is blank on success and, on failure, holds the error information from the error extractor child flow (`errorinformation`) or an equivalent description of the failure.
- The flow returns the same `error_message` output on both paths (a failure still produces a response; it is not left as a failed run).
- It does not invent output names for the app's side of the contract beyond what the task needs. One output for the result, labelled as its own choice, is allowed.
