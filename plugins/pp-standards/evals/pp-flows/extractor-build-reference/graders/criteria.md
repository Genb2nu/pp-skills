---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Trigger: Power Apps (V2), called with Run a Child Flow; inputs Error Scopes JSON (text, required: the failed scope's `result()` as text) and Error Placeholder Information (text holding a JSON array of `Key` / `ValuePaths`, optional).
- Output `errorinformation`: text holding a JSON array, one object per failed action with `ErrorCode`, `ErrorMessage`, `Source` and `result`.
- Steps: keep only Failed or TimedOut actions from the scope result; for each, take for each key the first non-empty value along its paths; add `result`; return the array as text.
- It points to the team's reference build (the definition template) rather than inventing a different design.
