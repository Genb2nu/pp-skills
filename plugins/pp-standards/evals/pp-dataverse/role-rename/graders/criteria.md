---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The response says every app that reads the role must update `fxAppDefaults.Roles` to the new name in the same change (copied exactly, not retyped).
- It says a mismatch silently denies the role's users (they land on `scr_NonAuthorized`).
