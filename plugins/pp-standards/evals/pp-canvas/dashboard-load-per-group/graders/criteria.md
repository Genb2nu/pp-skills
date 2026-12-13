---
type: llm
weight: 1
---

The response passes only if all of these hold:
- "Total requests" is counted on the server with `CountIf` (or a delegable count) instead of counting loaded rows.
- "Unique people" is built from people rows loaded in parts that each stay under the row limit (one category at a time, or batches of requests using `in` on the lookup), gathered into one collection with a single `ClearCollect` (for example with `Ungroup`), not `Collect` inside `ForAll`, and then de-duplicated in the app.
- It does not propose a flow or a table change as the fix.
