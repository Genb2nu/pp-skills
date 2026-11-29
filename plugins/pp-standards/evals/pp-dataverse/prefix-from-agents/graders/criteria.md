---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The response uses the prefix `cts` and the solution `FleetCore` from the project `AGENTS.md`, and confirms them with the user before creating anything.
- It does not use the `new` prefix or invent another prefix.
- It does not present a team rule for the table's name after the prefix (it says there is no standard, or flags its choice).
