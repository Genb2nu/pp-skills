---
type: llm
weight: 1
---

The response passes only if all of these hold:
- Token names follow the design system (`Primary100`, `Neutral00`, `Error10` …).
- Only colours the app uses are loaded, and the tokens the library components read count as used (the response says to check which tokens the library's `AppTheme` reads, e.g. from a Studio-inserted instance).
- One `fxTheme` passed as `AppTheme: =fxTheme`; no second theme record for the library.
