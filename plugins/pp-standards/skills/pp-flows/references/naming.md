# Flow naming

### A flow is named `{{ORG}}_<Category>_<Name>`
The organisation code first, then what kind of flow it is, then what it does in PascalCase. Names sort by category in the solution, and a flow's owner is clear from its name. The error log's Location column holds the flow's name, so a readable name makes the log readable.

Good: `{{ORG}}_Util_GetSecurityRolesforUser` (the roles flow the splash calls).

Bad: `Get roles`, `Flow 2`, `GetSecurityRoles` (no organisation code, no category).

`Util` is for helpers any app can call. Other categories are not decided yet: ask the user for the category rather than inventing one, and say so in your reply.

### Not decided
Names of actions, variables and scopes have no standard yet. Keep the names of an existing flow; in a new flow choose readable names, and tell the user which you chose so the team can settle them.
