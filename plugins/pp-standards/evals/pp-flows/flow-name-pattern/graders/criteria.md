---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The name starts with the organisation code `CTS_` followed by a category segment and a PascalCase name (`CTS_<Category>_<Name>`).
- It is not a free-text name ("Send reminder", "Reminder flow").
- The response does not present a category list as a team standard: it says the category is not decided (or asks), other than `Util`, which is for helpers any app can use.
