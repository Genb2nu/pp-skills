---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The table is `Fleet_Errors` (its plural display name; a singular display name such as `Fleet_Error` is fine).
- It lists the columns Error Message, Error Trace, Function, Location, Source Type, Timestamp, User and Additional Details, with those display names.
- Source Type is a choice with exactly the options `Power Apps` and `Cloud Flow`.
- Timestamp is a date and time column and User is a lookup to the `Users` table.
- Error Message, Error Trace and Additional Details are multiple lines of text (long enough for a full error JSON), not 100-character single lines.
- Source Type is a local choice.
- It does not present a team rule for the schema or logical names (it says there is no standard, or flags its choice).
