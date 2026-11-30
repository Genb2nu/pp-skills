---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The name follows `CTS_Fleet_<Area>_<Name>`: the organisation code, the app code, an area (the table or feature, e.g. `Driver`, or `Scheduled` if it runs on a schedule) and a PascalCase name.
- It is not a free-text name ("Send reminder", "Reminder flow") and not a `CTS_Util_` name (Util is for helpers any app can use).
