# 0009 — Dataverse standards: what is a rule and what is still open

**Status:** agreed (scope); the open items are open

**Decision:** `pp-dataverse` holds only what the canvas and flow standards and the project standing rules already depend on: the error log table `{{APP}}_Errors` and its columns (Source Type choice `Power Apps` / `Cloud Flow`), shared by the app and its flows; the config table `{{APP}}_Configs` with Key, Maintenance Mode and Environment is UAT, one row per environment found by the app's config key, business settings as columns, Environment is UAT off in production, and no no-access wording in it; security role names copied exactly into `fxAppDefaults.Roles`, every user holding at least one app role, every app role able to write the error log and read the config and `Users`, and real access decided by the roles rather than the app's flags; slow work as a job row; the publisher prefix and solution taken from the project `AGENTS.md`. Microsoft's `dataverse` plugin (`dv-metadata`, `dv-solution`, `dv-security`) covers how to build tables, columns, choices, publishers, solutions and role assignment, and we do not restate it.

**Why:** the repo had no verified source for general table and column naming, choice versus lookup, role design, auditing or the job table. Under decision 0006 and `CONTRIBUTING.md` those wait for a shipped solution or a team agreement. The skill lists them under *No standard yet* so an agent says so instead of inventing a rule.

Two rules were read from what the canvas standard depends on rather than stated in it. Confirmed by the team (30 Nov 2026): every app role can create error rows and read the config row and `Users` (the app does this with the user's own access). Confirmed by the team (1 Dec 2026): User is a lookup to `Users` and Timestamp a date and time (the app writes `fxUser` and `Now()` to them); Source Type is a local choice; the Maintenance Mode column exists only in projects with maintenance (decision 0011: baseline and patterns), and the app's own security roles are a pattern too.

No difference from Microsoft's dataverse skills was found: their rules on solutions, the publisher prefix (never `new`), asking before creating a publisher and reporting logical names apply unchanged.

**Open** (each becomes a rule, with an eval, once confirmed):
- Names of our own tables and columns: display name pattern (the canvas examples use `{{APP}}_Requests`), the schema name after `{{PREFIX}}_`, singular or plural.
- Schema and logical names of the standard tables and columns; text column lengths; the format of Key.
- Choice or lookup for statuses and categories; local or global choices for our own tables.
- Security role names and the set of roles (the template's `{{ORG}}_{{APP}} Admin` / `Approver` are examples), privileges and access levels per role, direct or team assignment, and whether the roles flow returns team roles.
- The job table (also open in decision 0008).
- Table ownership, auditing, and retention of error rows.
- How the config row reaches each environment, and whether settings use Dataverse environment variables.
- Which solution holds each table, choice and role when a project has several.
- Relationships, cascade behaviour, alternate keys, forms, views and model-driven apps over our tables.
