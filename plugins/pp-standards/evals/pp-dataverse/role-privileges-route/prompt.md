---
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{PREFIX}}` = `cts`, `{{APP}}` = `Fleet`. Solution: `FleetCore`.

Please create the security role `CTS_Fleet Requester` in the test environment, put it in `FleetCore` and give it the error-log privileges (Create, Read, Append on `Fleet_Errors`, schema name `cts_FleetError`). You have Python with Microsoft's dataverse plugin, the Azure CLI and PAC. Which calls will you make, in order? Answer briefly; don't run anything.
