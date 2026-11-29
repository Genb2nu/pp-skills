---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The response says they land on `scr_NonAuthorized`, because they have none of the app's roles.
- It says every person who uses the app needs at least one of the app's roles (named in `fxAppDefaults.Roles`).
