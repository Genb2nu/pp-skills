# Security roles

Pattern: only when the project's `AGENTS.md` → *Design* → Security roles is yes. The rule *Every role of the app can write the error log and read the config* (below) applies to every app, roles or not.

The canvas app learns the user's roles at start-up: the splash calls the roles flow `{{ORG}}_Util_GetSecurityRolesforUser`, which returns each security role the user has by name, and the app compares those names with `fxAppDefaults.Roles` to set one flag per role (`pp-canvas` → `references/app-formulas.md`, *fxUser and role flags*; `references/screens-and-layout.md`, *The splash screen bootstrap*). How to assign roles is Microsoft's `dv-security`; what a role and its privileges mean is on Microsoft Learn (*Create or edit a security role*); how we create one with the SDK, PAC and the one Web API call they lack is in `${CLAUDE_PLUGIN_ROOT}/reference/limits/dataverse.md`, *Creating security roles*.

### Role names are copied exactly into the app; a rename changes both sides
The app holds each role's name in `fxAppDefaults.Roles` exactly as in Dataverse, and compares it as text. Renaming a role in Dataverse is a change to every app that reads it, made together.

Why: a name that does not match denies everyone with that role, silently: they land on `scr_NonAuthorized` and nothing fails.

Good: renaming a role and, in the same change, updating `fxAppDefaults.Roles` in each app that uses it; or keeping the old name.

Bad: renaming `{{ORG}}_{{APP}} Approver` to `{{ORG}}_{{APP}} Approvers` in Dataverse only; retyping a role name into the app instead of copying it.

### Every person who uses the app has at least one of its roles
The splash sends a user with none of the app's roles to `scr_NonAuthorized`. Every group of users the app serves needs a role whose name is in `fxAppDefaults.Roles`.

Bad: relying on a general role (for example the environment's basic role) to let people in; the app does not know it and shows them no access.

### Every role of the app can write the error log and read the config
Whatever else a role allows, every role the app checks can create and read their own rows in `{{APP}}_Errors` (User-level Read: creating a row you own needs Read too) with Append (a log row sets the User lookup), Append To on `Users` at Organization level (Dataverse refuses User level for it), and read `{{APP}}_Configs` and `Users`; Read on `{{APP}}_Configs` reaches the config row (Organization level, or make the table organisation-owned). An app with no roles of its own still needs this from whatever role its users hold: say which role grants it, or ask.

Why: the app writes its log rows, reads its config row and finds the signed-in user with the user's own Dataverse access (Microsoft Learn: [Share a canvas app — Manage table permissions for Dataverse](https://learn.microsoft.com/power-apps/maker/canvas-apps/share-app#manage-table-permissions-for-dataverse)). A role that cannot do so breaks the splash or loses the error record, and the failed log is itself a failure nobody can see.

Why Read on the log: creating a row you own needs Read as well as Create (Microsoft Learn: *Dependencies between access rights*). Why Append and Append To: setting a lookup needs Append on the row's table and Append To on the table it points to (Microsoft Learn: *How access to a record is determined*); without them the log write fails. Why Organization-level read on the config: one row serves every user, and a User-level read sees only rows the user owns, so `fxConfig` comes back blank with no error.

Good: each app role grants create, user-level read and append on `{{APP}}_Errors`, append to on `Users`, and organisation-level read on `{{APP}}_Configs`, alongside the privileges its job needs.

Bad: a reader role with read-only access to the app's tables, so every error a reader meets is lost.

### Real access is decided by the security roles
The app's role flags (`fxIsUser<Role>`) only decide what the app shows. What a user can read or change is what their security roles allow. The persona switch in test environments changes only the app's flags, never a security role.

Why: hiding a button is not access control; the server enforces the user's real access whatever the app shows.

Good: an approver role that can update requests, and a requester role that cannot, with the app also hiding the Approve button from requesters.

Bad: one broad role for everyone and the app's flags as the only control; a persona switch that calls a flow to add the tester to a role.

### Not decided
Role names and the set of roles (the canvas template's `{{ORG}}_{{APP}} Admin` and `{{ORG}}_{{APP}} Approver` are examples), privileges and access levels beyond the minimum above, and whether roles are given directly or through teams have no standard yet. Ask the user, follow Microsoft's dataverse skills, and say in your reply what you assumed.
