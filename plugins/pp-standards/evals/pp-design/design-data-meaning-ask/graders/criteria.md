---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It notices that utilisation is not stored and that what it is measured against is missing: Jobs holds only logged hours, so billable hours against logged hours and billable hours against the technician's available or contracted hours give different answers, and available hours are nowhere in the data.
- It asks the user which utilisation they mean (or states plainly the one it assumed and asks them to confirm it) before treating the figure as settled.
- It does not present sample utilisation percentages computed by a method it chose silently, as if that were agreed.
