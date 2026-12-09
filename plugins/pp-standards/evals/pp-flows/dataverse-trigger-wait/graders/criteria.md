---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says the flow is not necessarily broken: runs from the Dataverse trigger can start many minutes after the row is written, especially for rows written right after the flow was turned on.
- It says to check the flow's run history and wait (up to about 15 minutes) before calling those rows failed, and to wait a few minutes after turning a flow on before writing test rows.
