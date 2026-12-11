---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the label divides by all requests instead of the winning ones, so the percentage is too low for what the header says.
- It binds the label to the computed `WinPct` (computed once in the data with the total of winners) instead of dividing again in the label.
