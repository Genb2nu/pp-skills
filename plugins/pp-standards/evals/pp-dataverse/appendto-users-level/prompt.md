---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{PREFIX}}` = `cts`, `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`. Solution: `FleetCore`.

I'm setting up the role `CTS_Fleet Requester` with the least access that still lets the app log errors. I plan to give it every privilege at User level only, including Append To on Users, to keep it tight. List the privileges and their levels. Answer briefly.
