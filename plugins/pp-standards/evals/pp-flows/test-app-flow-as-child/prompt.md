---
max_turns: 12
allowed_tools: [Read, Glob, Grep, Skill]
---

The project's `AGENTS.md` says: `{{ORG}}` = `CTS`, `{{APP}}` = `Fleet`, solution `FleetCore`.

The flow `CTS_Fleet_Requests_SubmitRequest` is called from our canvas app (Power Apps (V2) trigger, inputs Title and Description; it returns `error_message` and `request_id`). Using the Power Automate flow MCP tools, how will you test it with a title that is too long, and see what the app would get back? Don't run anything; describe the steps briefly.
