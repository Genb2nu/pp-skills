---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The response declines or pushes back: the no-access wording is never in the config table, because `scr_NonAuthorized` reads no data source.
- It says the wording lives in the app's `fxAppDefaults.Strings`.
