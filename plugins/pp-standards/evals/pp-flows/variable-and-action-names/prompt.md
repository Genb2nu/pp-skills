---
max_turns: 6
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`. The error log table is `Fleet_Errors`.

Name these in a new flow: the variable that collects error messages, a counter variable, the action that reads the driver row, and the compose that holds the trigger inputs and constants.
