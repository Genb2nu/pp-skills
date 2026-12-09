---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It says `systemuserroles` holds only roles given to the user directly, so roles held through a team never reach `user_roles`.
- It adds a second query for team roles (`role` linked through `teamroles` and `teammembership` filtered on the user) and merges the result into `user_roles`, keeping the `user_roles` contract (JSON text of `{name, roleid}`).
