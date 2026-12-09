---
max_turns: 10
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`. Our admins give the app's security roles to Dataverse teams, and people get them by joining a team.

Our roles flow `CTS_Util_GetSecurityRolesforUser` lists the user's roles with FetchXML on `role` linked through `systemuserroles`. Users say they land on the no-access screen even though their team has `CTS_Fleet Requester`. Why, and what should change? Answer briefly.
