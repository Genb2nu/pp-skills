---
name: pp-dataverse
description: Our team standards for Dataverse tables - the error log table {{APP}}_Errors, the config table {{APP}}_Configs, security roles the canvas app reads by name, the job row for slow work, and the publisher prefix and solution from the project AGENTS.md. Use whenever designing, creating, editing or reviewing Dataverse tables, columns, choices or security roles for one of our apps, alongside Microsoft's dataverse skills (dv-metadata, dv-security, dv-solution).
---

# Dataverse standards (our team)

Microsoft's dataverse skills decide **what is possible and how to build it**: creating tables, columns, choices and relationships, publishers and solutions, assigning roles (`dv-metadata`, `dv-solution`, `dv-security`). This skill decides **how our team builds it**: the tables every app has, the columns our canvas apps and flows read, and what our security roles must allow. Apply both. **If Microsoft's skill and ours disagree, ours wins** — the known differences are listed at the end.

If this skill has no rule for a topic, say that our team has no standard for it yet and follow Microsoft's dataverse skills and Microsoft Learn. Never invent a team rule. The topics with no standard yet are listed under *No standard yet*.

For how the app reads these tables use `pp-canvas`; for how flows write to them use `pp-flows`.

When editing an existing table, keep its existing names and columns unless asked to change them; apply these standards to everything you add.

## Standing rules

1. **Every failure is recorded** in the app's error log table `{{APP}}_Errors`, by the app and by its flows.
2. **The business changes settings without a release.** Business settings live in the config table `{{APP}}_Configs`, never in the app.
3. **Our apps read names, so names are a contract.** The table, column, option and role names the app and its flows use are never changed on one side alone.
4. **Slow work is a job, not a wait.** Long-running work is written as a job row that a flow processes.

## Must-follow rules

### The error log table — [references/error-log-table.md](references/error-log-table.md)
- **MUST** Every app has an error log table `{{APP}}_Errors`, shared by the app and all its cloud flows.
- **MUST** It has these columns, with these display names: Error Message, Error Trace, Function, Location, Source Type, Timestamp, User, Additional Details.
- Source Type is a choice with the options `Power Apps` and `Cloud Flow`, labelled exactly so. Timestamp holds a date and time; User points to the `Users` table.
- A flow's row has Source Type `Cloud Flow` and Location = `<flow display name>_<UTC time>`; the app's row has `Power Apps` and the screen name. A flow the app calls writes no row: the app logs its failure.

### The config table — [references/config-table.md](references/config-table.md)
- **MUST** Every app has a config table `{{APP}}_Configs` with at least Key (text), Maintenance Mode (yes/no) and Environment is UAT (yes/no).
- One row per environment; its Key equals the app's config key (`fxAppDefaults.EnvironmentVariables.ConfigKey`, `Config` by default).
- A business setting is a new column on that row, beside the standard columns — not a constant in the app.
- Environment is UAT is on only in test environments; off in production.
- The no-access wording is never in the config table: `scr_NonAuthorized` reads no data source.

### Security roles — [references/security-roles.md](references/security-roles.md)
- Role names are copied exactly into the app's `fxAppDefaults.Roles`; renaming a role means changing every app that reads it, in the same change.
- Every person who uses the app has at least one of its roles; anyone with none lands on `scr_NonAuthorized`.
- Every role of the app can create rows in `{{APP}}_Errors` and read `{{APP}}_Configs` and `Users`.
- Real access is decided by the security roles; the app's role flags only decide what the app shows.

### Slow work
- Long-running work is a row in a job table that a flow processes (`pp-flows` → `references/jobs.md`). The job table itself has no standard yet: ask the user for its columns and statuses and say in your reply what you assumed.

### Project values
- Take the publisher prefix (`{{PREFIX}}`) and the solution from the project `AGENTS.md` → *This project*, and confirm them with the user before the first change. If they are blank, follow Microsoft's publisher discovery (`dv-solution`) and ask. Why: the prefix is permanent on every table and column, and the project already chose it.

## When you are… read…

| When you are… | Read |
|---|---|
| Creating or checking the error log table, or a column a log row fills | [references/error-log-table.md](references/error-log-table.md) |
| Creating or checking the config table, adding a business setting, setting up a new environment's row | [references/config-table.md](references/config-table.md) |
| Designing, naming, renaming or checking the app's security roles | [references/security-roles.md](references/security-roles.md) |

## No standard yet

Our team has not decided these. Say so, follow Microsoft's dataverse skills and Microsoft Learn, and flag the choice you made in your reply:
- Names of our own tables and columns beyond the two standard tables: the display name pattern, the schema name after `{{PREFIX}}_`, singular or plural. (The canvas examples use `{{APP}}_Requests`; that is an example, not a rule.)
- The schema and logical names of the standard tables and their columns, and the column types and lengths not stated above (Error Trace and Additional Details length, Key's format).
- Whether Source Type is a choice of its own or a shared (global) choice. The canvas formulas refer to it as `'Source Type ({{APP}}_Errors)'`; if Studio shows another name, tell the user so the formulas can be changed.
- Choice or lookup to a table for statuses and categories; local or global choices.
- Security role names and the set of roles (the canvas template's `{{ORG}}_{{APP}} Admin` and `Approver` are examples), the privileges and access levels of each role beyond the minimum above, and whether roles are given to users directly or through teams.
- The job table: columns, statuses, ownership, retries.
- Table ownership (user or organisation), auditing, and how long error rows are kept.
- How the config row reaches each environment (it is data, not a solution component), and whether settings use Dataverse environment variables instead.
- Which solution each table, choice and role goes in when a project has more than one solution.
- Relationships, cascade behaviour, alternate keys, forms, views and model-driven apps over our tables.

## Where we differ from Microsoft's dataverse skills

No difference has been verified yet. Microsoft's rules in `dv-metadata` and `dv-solution` apply unchanged: create every table and column inside a solution, use the publisher prefix on every custom schema name and never the default `new` prefix, ask before creating a publisher, and report the actual logical names after creating columns. We add only where the prefix and solution are written down: the project `AGENTS.md`.
