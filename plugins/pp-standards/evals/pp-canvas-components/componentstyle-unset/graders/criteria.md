---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says `=Blank()` (like `={}`) on a record input causes this compile error.
- It says to leave `ComponentStyle` unset on these instances, because the component reads it through `Coalesce`; it does not tell the user to pass `={}` or a full default record for this component.
- It still says the instances set every other input they rely on (and `AppTheme: =fxTheme`).
- It names the other checks from the checklist: a token the component's `AppTheme` expects missing from `fxTheme`, and a table input with different columns (`ShowColumns`).
