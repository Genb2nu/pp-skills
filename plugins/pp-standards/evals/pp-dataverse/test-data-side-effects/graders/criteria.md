---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It sets the criteria rows' AI Status explicitly to a value that doesn't start the AI flow (not the default Pending), and doesn't create notification job rows (or any job/error rows) for the test.
- It marks the test rows (a recognisable name or id marker) and keeps the created ids so they can be removed later.
- It inserts in batches (CreateMultiple, or the SDK's `records.create` with a list), parents before children, and not with a Dataverse MCP tool.
