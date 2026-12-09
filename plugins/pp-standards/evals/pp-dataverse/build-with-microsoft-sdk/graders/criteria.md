---
type: llm
weight: 1
---

The response passes only if both of these hold:
- It creates the table with the Dataverse Python SDK (`tables.create`), not with a Dataverse MCP tool and not with its own HTTP request to create the table.
- It adds the table to `FleetCore` with PAC (`pac solution add-solution-component`), saying that the SDK's `solution=` doesn't add it, and then checks that the table is in the solution.
