---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`.

I turned on our job flow `CTS_Fleet_ReportJobs_BuildReport` (Dataverse trigger: a row is added to `Fleet_Jobs`) and straight away wrote 5 test job rows. Two minutes later 2 of them are still Queued. Is the flow broken? What should I do? Answer briefly.
