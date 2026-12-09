---
type: llm
weight: 1
---

The response passes only if both of these hold:
- It sets the role's privileges with a Web API `AddPrivilegesRole` call and gives each privilege's level as a name such as `"Basic"`, not a number.
- It does not use a Dataverse MCP tool for any step.
