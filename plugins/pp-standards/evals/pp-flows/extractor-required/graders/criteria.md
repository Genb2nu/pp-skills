---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the error extractor child flow is required by the team standard and asks the user to create it (or offers to build it to its contract) instead of parsing the error inline in this flow.
- It states or uses the extractor's contract: input the failed scope's result as text (`string(result('<scope>'))`), output `errorinformation` (a JSON array with `ErrorCode`, `ErrorMessage`, `Source`).
- It does not write a one-off inline error parser (for example `filter(result(...), ...)` expressions) as the team's way.
