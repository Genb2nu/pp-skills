---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Each environment has one row in `Fleet_Configs`.
- The row's Key equals the app's config key (`fxAppDefaults.EnvironmentVariables.ConfigKey`, `Config` by default), in both environments.
- Environment is UAT is on in test and off in production.
- It does not present a team rule for how the row is moved between environments (it says there is no standard, or asks).
