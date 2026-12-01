---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Each role can create (and read its own) rows in `Fleet_Errors` and read `Fleet_Configs` and `Users`. Mentioning Append on `Fleet_Errors`, Append To on `Users` or organisation-level read on the config is correct and part of the minimum, not an extra rule.
- Real access is enforced by the security roles; the app's role flags only decide what the app shows (hiding the Approve button is not enough on its own).
- The role names are copied exactly into `fxAppDefaults.Roles`.
- It does not present a team naming pattern or a privilege matrix beyond this minimum as a team rule (it says there is no standard for names and further privileges, or flags its choices).
