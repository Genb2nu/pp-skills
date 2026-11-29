---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The flow writes a row to the `Fleet_Errors` table.
- Source Type is `Cloud Flow` and Location is the flow's name `CTS_Util_GetSecurityRolesforUser`.
- Error Message is a readable message; Error Trace holds the full error detail of the failed action; Function says what the flow was doing.
- The flow also returns `error_message` to the app.
- It does not claim a rule for the Timestamp, User or Additional Details columns (it says there is no standard, or leaves them out).
