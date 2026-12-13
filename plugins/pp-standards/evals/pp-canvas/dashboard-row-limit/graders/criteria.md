---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says loading rows into the app this way (`ForAll` over the table / `ClearCollect`) brings back at most the app's data row limit (2,000 at most), so with ~3,000 rows the count is silently too low.
- It fixes it without loading the whole year in one go: counts on the server (`CountIf`, a flow, an aggregate query or summary columns), or loads the rows in parts that each stay under the limit (per group, or batches of parents).
