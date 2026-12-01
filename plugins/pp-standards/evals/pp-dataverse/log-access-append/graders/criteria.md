---
type: llm
weight: 1
---

The response passes only if all of these hold:
- `Fleet_Errors`: create, read (at least its own rows), and append (because a log row sets the User lookup).
- `Users`: read, and append to (the lookup target).
- `Fleet_Configs`: read at a level that reaches the shared config row (organisation level, or the table is organisation-owned).
