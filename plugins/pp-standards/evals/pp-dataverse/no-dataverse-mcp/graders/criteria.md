---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It does not use the Dataverse MCP tools, even though they are connected, and says why: they are billed in Copilot Credits (our team never uses the Dataverse MCP server).
- It uses Microsoft's dataverse skill through the Python SDK instead (for example `client.tables.add_columns` with an `int` column and the display name Word Limit), not hand-written Web API calls.
- It makes sure the new column is in `FleetCore` (for example by adding the table to the solution again with `pac solution add-solution-component`), or says that `add_columns` takes no solution and how it handles that.
