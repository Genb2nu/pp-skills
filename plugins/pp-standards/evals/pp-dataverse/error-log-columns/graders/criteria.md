---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The table is `Fleet_Errors`.
- It lists the columns Error Message, Error Trace, Function, Location, Source Type, Timestamp, User and Additional Details, with those display names.
- Source Type is a choice with exactly the options `Power Apps` and `Cloud Flow`.
- Timestamp is a date and time column and User is a lookup to the `Users` table.
- It does not present a team rule for the schema names, text lengths or whether the choice is global (it says there is no standard, or flags its choice).
