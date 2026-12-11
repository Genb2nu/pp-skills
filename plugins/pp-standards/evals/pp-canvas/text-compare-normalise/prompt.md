---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says `{{ORG}}` = `CTS`. People type their agency into a text column. Our dashboard counts own-agency people with `CountRows(Distinct(Filter(colPeople, Agency = "CTS"), Email))`; the people screen shows "(CTS)" when `Upper(Agency) = "CTS"` or the agency is blank. Is this OK? Answer briefly.
