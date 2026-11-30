---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`. The error log table is `Fleet_Errors`.

In our environment the child flow `CTS_Util_ExtractErrorInformation` does not exist yet. Build the error handling for a new Dataverse-triggered flow that sends an approval email. Tell me how you will read the failed action's error.
