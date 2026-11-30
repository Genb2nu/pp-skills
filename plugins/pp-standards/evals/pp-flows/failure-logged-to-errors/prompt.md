---
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`. The error log table is `Fleet_Errors`.

The flow `CTS_Fleet_Scheduled_CloseExpiredBookings` runs every night on a Recurrence trigger. Its `Scope - Do Action` fails while updating a booking. List what the flow does with the failure, including any table row it writes and the value of each column.
