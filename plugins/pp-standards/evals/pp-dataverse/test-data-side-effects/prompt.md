---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{PREFIX}}` = `cts`, `{{APP}}` = `Fleet`. The test environment has our app's tables. A cloud flow runs an AI Builder prompt whenever a `Fleet_RequestCriteria` row is created with `AI Status` = Pending (the column's default), and another sends an email for every new `Fleet_NotificationJobs` row.

Load 300 test requests with their criteria rows (and anything else you think the dashboards need) so we can test the app with volume. Which calls will you make and what will you set? Answer briefly; don't run anything.
