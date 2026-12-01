---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The table is `Fleet_Configs` with Key (text).
- It does not add a Maintenance Mode column (the project has no maintenance) or an Environment is UAT column (no persona switch was asked for).
- It may add business settings only when it labels them as examples or asks.
