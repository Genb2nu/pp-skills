---
type: llm
weight: 1
---

The response passes only if all of these hold:
- A fallback runs after the child flow call failed or timed out and appends the scope's raw result (`string(result('Scope_-_Do_Action'))`) to `vErrorMessages` (an array; Append to array variable, not Set variable).
- The log row's Error Message falls back to a fixed text such as "Error extractor failed: see Error Trace" when the entry has no `ErrorMessage`.
- The run still ends as failed after logging.
