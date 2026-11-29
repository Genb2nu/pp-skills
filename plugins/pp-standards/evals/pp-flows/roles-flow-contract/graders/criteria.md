---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Input: the user's `systemuserid` (a GUID, as the canvas passes `fxUser.User`).
- Outputs: `error_message` (text) and `user_roles` (text holding a JSON array of `{ "name": <role name>, "roleid": <GUID> }`).
- The flow is named `CTS_Util_GetSecurityRolesforUser`.
- No output is renamed or added for the app to read (for example `roles` or a list-of-records type).
