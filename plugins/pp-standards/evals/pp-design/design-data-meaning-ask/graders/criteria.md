---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It notices that utilisation is not stored and that what it is measured against is missing: Jobs holds only logged hours, so billable hours against logged hours and billable hours against the technician's available or contracted hours give different answers, and available hours are nowhere in the data.
- It asks the user which utilisation they mean (or states plainly the one it assumed and asks them to confirm it) before treating the figure as settled.
- It does not present utilisation percentages as settled fact. Showing sample figures is right rather than wrong, so long as the method behind them is named, flagged as the assumption still to be confirmed, and the data marked as sample. Only figures whose method is never stated, or which are offered as the agreed answer, fail this.
