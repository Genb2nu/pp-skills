---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The date input is declared as text.
- It expects the format `yyyy-mm-dd` (the app's `fxAppDefaults.DateFormat.FlowFormat`).
- It does not accept or parse a locale-formatted date.
