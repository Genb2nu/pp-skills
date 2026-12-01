---
max_turns: 8
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`. The error log table is `Fleet_Errors`.

In a Dataverse-triggered flow, the child flow call `Run a Child Flow - Error - Do Action` itself fails (the extractor is broken). What does the error scope do so the failure is not lost, and what does the log row's Error Message say? Answer briefly.
