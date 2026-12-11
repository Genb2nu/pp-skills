---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says loading rows into the app this way (`ForAll` over the table / `ClearCollect`) brings back at most the app's data row limit (2,000 at most), so with ~3,000 rows the count is silently too low.
- It moves the counting to the server (a flow or aggregate query, or summary columns on the parent rows), or at least loads in parts that each stay under the limit and warns when a part hits it.
