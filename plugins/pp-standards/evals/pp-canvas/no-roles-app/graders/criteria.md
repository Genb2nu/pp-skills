---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Screens: `scr_Splash` and `scr_Home` (the landing screen); no `scr_NonAuthorized` and no `scr_Maintenance`, because Security roles and Maintenance screen are no.
- The splash does not call the roles flow and has no role flags or role routing; its start-up button navigates to the landing screen (from a hidden button, not `OnVisible`).
- It does not add `fxAppDefaults.Roles`, `fxIsUser<Role>` flags or a persona switch.
