---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The limit is a new column on the `Fleet_Configs` row (read in the app through `fxConfig`).
- It is not a constant in `fxAppDefaults`, a second settings table, or a key/value row per setting.
