---
name: pp-dataverse
description: "Dataverse tables, columns, choices, security roles and test data for our apps - our team standards: the error log table {{APP}}_Errors, the config table {{APP}}_Configs, security roles the canvas app reads by name, the job row for slow work, the publisher prefix and solution from the project AGENTS.md, and loading test or seed data safely (flows that fire, markers, ids). Use whenever designing, creating, editing or reviewing Dataverse tables, columns, choices or security roles, or inserting test data into them, for one of our apps, alongside Microsoft's dataverse skills (dv-metadata, dv-data, dv-security, dv-solution)."
---

# Dataverse standards (our team)

Microsoft's dataverse skills decide **what is possible and how to build it**: creating tables, columns, choices and relationships, publishers and solutions, assigning roles (`dv-metadata`, `dv-solution`, `dv-security`). This skill decides **how our team builds it**: the tables every app has, the columns our canvas apps and flows read, and what our security roles must allow. Apply both. **If Microsoft's skill and ours disagree, ours wins** — the known differences are listed at the end.

If this skill has no rule for a topic, say that our team has no standard for it yet and follow Microsoft's dataverse skills and Microsoft Learn. Never invent a team rule. The topics with no standard yet are listed under *No standard yet*.

For how the app reads these tables use `pp-canvas`; for how flows write to them use `pp-flows`. Material shared with other skills is in `${CLAUDE_PLUGIN_ROOT}/reference/` (index: `${CLAUDE_PLUGIN_ROOT}/reference/README.md`).

When editing an existing table, keep its existing names and columns unless asked to change them; apply these standards to everything you add. If the project has `docs/project-conventions.md` (an adopted project), read it first: where it differs from this skill, the project's way wins, also for what you add; this skill fills only what it doesn't cover.

## Standing rules

1. **Every failure is recorded** in the app's error log table `{{APP}}_Errors`, by the app and by its flows.
2. **The business changes settings without a release.** Business settings live in the config table `{{APP}}_Configs`, never in the app.
3. **Our apps read names, so names are a contract.** The table, column, option and role names the app and its flows use are never changed on one side alone.
4. **Slow work is a job, not a wait.** Long-running work is written as a job row that a flow processes.

## Must-follow rules

Baseline (every app): the error log table, the config table with Key, and access to both. Patterns (only when the project has them, `pp-canvas` → *When the project has…*): the app's own security roles, the Maintenance Mode column (Maintenance), the Environment is UAT column (Persona switch), and the job table (slow work).

### Building with Microsoft's tools — `${CLAUDE_PLUGIN_ROOT}/reference/limits/dataverse.md`
- **MUST** Build tables, columns, choices and lookups with Microsoft's dataverse skills (`dv-metadata`, `dv-solution`) through the Python SDK (`scripts/auth.py` → `get_client`) and PAC. Use our own Web API calls only for what neither can do, and say so in your reply.
- **MUST NOT** use the Dataverse MCP server: no `mcp__dataverse_*` tools, even when they are available and `dv-overview` says to use them; no `dataverse mcp …`; no `dataverse auth create` (its sign-in asks for access to MCP tools); none of `dv-connect`'s MCP steps. Why: Dataverse MCP tool calls are billed in Copilot Credits.
- Sign in with `az login --tenant <tenant>` (the SDK reuses it) and `pac auth create --environment <url>`. When one has expired, ask the user to run it; never accept a sign-in screen that asks for MCP access. Build the SDK client on the Azure CLI credential only, so an expired sign-in stops instead of opening `auth.py`'s browser fallback (limits file, *Which tools we use*).
- Run the SDK and keep `auth.py` and its `.env` in a working folder outside the repo; never run `dv-connect` in the repo or a client project.
- **MUST** After `tables.create`, add each table to the solution with `pac solution add-solution-component -env <url> -sn <solution> -c <logical name, lowercase> -ct 1`, then check it is there: the SDK's `solution=` doesn't add it.
- Pass every column as a spec with its display name and length, the choice as an `IntEnum` with `__labels__`, and the User lookup with `create_one_to_many_relationship` and a relationship name that starts with `{{PREFIX}}_`. The limits file, *Creating tables with the Python SDK*, has each call.

### Test data — [references/test-data.md](references/test-data.md)
- **MUST** Before inserting test data, list the flows that trigger on each table and send explicitly every column whose default would start one (AI prompts, emails, jobs). Never insert rows into job, notification or error tables for a test, not even "optional" ones a dashboard might count.
- **MUST** Mark every test row (`ZZTEST…`) and write every created id to a file outside the repo; remove test data later by those ids, children first, never by a name filter.
- Insert in batches with `records.create` lists (CreateMultiple), parents first; recalculate rollups; check the app's own filters show the data; compute the expected numbers before reading the screen; for a volume test, put more rows than the app's row limit (2,000) into one view the app loads.

### The error log table — [references/error-log-table.md](references/error-log-table.md)
- **MUST** Every app has an error log table `{{APP}}_Errors` (its plural display name, set explicitly), shared by the app and all its cloud flows.
- **MUST** It has these columns, with these display names: Error Message, Error Trace, Function, Location, Source Type, Timestamp, User, Additional Details.
- Source Type is a **local** choice (defined on this table) with the options `Power Apps` and `Cloud Flow`, labelled exactly so. Timestamp holds a date and time; User is a lookup to the `Users` table. Error Message, Error Trace and Additional Details are multiple lines of text at maximum length; Function and Location are text of 4,000.
- A flow's row has Source Type `Cloud Flow` and Location = `<flow display name>_<UTC time>`; the app's row has `Power Apps` and the screen name. A flow the app calls writes no row: the app logs its failure.

### The config table — [references/config-table.md](references/config-table.md)
- **MUST** Every app has a config table `{{APP}}_Configs` (plural display name, set explicitly) with at least Key (text), its primary name column.
- A pattern adds its column only when the project has it: Maintenance Mode (yes/no) with Maintenance; Environment is UAT (yes/no) with the persona switch. Never add them to a project without the pattern.
- One row per environment; its Key equals the app's config key (`fxAppDefaults.EnvironmentVariables.ConfigKey`, `Config` by default).
- A business setting is a new column on that row — not a constant in the app.
- Environment is UAT, when the project has it, is on only in test environments; off in production.
- The no-access wording is never in the config table: `scr_NonAuthorized` (Security roles) reads no data source.

### Access (every app) — [references/security-roles.md](references/security-roles.md) (*Every role of the app can write the error log and read the config*)
- **MUST** Whatever roles the app's users hold let them create and read their own rows in `{{APP}}_Errors` (User-level Read: creating a row you own needs Read too) with Append (a log row sets the User lookup), Append To on `Users` (Organization level: User level isn't allowed), and read `{{APP}}_Configs` and `Users`; Read on `{{APP}}_Configs` reaches the config row (Organization level, or make the table organisation-owned). An app with no roles of its own still needs this: say which role grants it, or ask. Creating a role and its privileges: `${CLAUDE_PLUGIN_ROOT}/reference/limits/dataverse.md`, *Creating security roles*.

### Security roles (pattern: only when *Design* → Security roles is yes) — [references/security-roles.md](references/security-roles.md)
- Role names are copied exactly into the app's `fxAppDefaults.Roles`; renaming a role means changing every app that reads it, in the same change.
- Every person who uses the app has at least one of its roles; anyone with none lands on `scr_NonAuthorized`.
- Real access is decided by the security roles; the app's role flags only decide what the app shows.

### Slow work
- Long-running work is a row in a job table that a flow processes (`pp-flows` → `references/jobs.md`). The job table has no standard yet beyond a status with at least In Progress, Completed and Failed (`pp-flows` → `references/jobs.md`): ask the user for its other columns and statuses and say in your reply what you assumed.

### Project values
- Take the publisher prefix (`{{PREFIX}}`) and the solution from the project `AGENTS.md` → *This project*, and confirm them with the user before the first change. If they are blank, follow Microsoft's publisher discovery (`dv-solution`) and ask. Why: the prefix is permanent on every table and column, and the project already chose it.

## When you are… read…

| When you are… | Read |
|---|---|
| Creating or checking the error log table, or a column a log row fills | [references/error-log-table.md](references/error-log-table.md) |
| Creating or checking the config table, adding a business setting, setting up a new environment's row | [references/config-table.md](references/config-table.md) |
| Designing, naming, renaming or checking the app's security roles | [references/security-roles.md](references/security-roles.md) |
| Creating or changing tables, columns, choices or lookups: which tool, which call, what the SDK and PAC get wrong | `${CLAUDE_PLUGIN_ROOT}/reference/limits/dataverse.md` |
| Loading test data for a volume or end-to-end test | [references/test-data.md](references/test-data.md) |
| Deciding what access the app's users need (every app, roles or not) | [references/security-roles.md](references/security-roles.md) (*Every role of the app can write the error log and read the config*) |

## No standard yet

Our team has not decided these. Say so, follow Microsoft's dataverse skills and Microsoft Learn, and flag the choice you made in your reply:
- Names of our own tables and columns beyond the two standard tables: the display name pattern, the schema name after `{{PREFIX}}_`, singular or plural. (The canvas examples use `{{APP}}_Requests`; that is an example, not a rule.)
- The schema and logical names of the standard tables and their columns, the error log's primary name column, and Key's format.
- Choice or lookup to a table for statuses and categories, and local or global choices for our own tables (Source Type is local).
- Security role names and the set of roles (the canvas template's `{{ORG}}_{{APP}} Admin` and `Approver` are examples), the privileges and access levels of each role beyond the minimum above, and whether roles are given to users directly or through teams.
- The job table: columns, statuses beyond In Progress, Completed and Failed, ownership, retries.
- Table ownership (user or organisation), auditing, and how long error rows are kept.
- Who may change the config row (Write on `{{APP}}_Configs`) and where they do it (a model-driven app, an admin screen, the maker portal).
- How the config row reaches each environment (it is data, not a solution component), and whether settings use Dataverse environment variables instead.
- Which solution each table, choice and role goes in when a project has more than one solution.
- Relationships, cascade behaviour, alternate keys, forms, views and model-driven apps over our tables.

## Where we differ from Microsoft's dataverse skills

| Microsoft's dataverse skills say | Our rule |
|---|---|
| Take the solution from the project's `.env` (`SOLUTION_NAME`, `dv-metadata`); the prefix from asking or the publisher lookup | Take them from the project `AGENTS.md` → *This project*; if `.env` disagrees, `AGENTS.md` wins and you tell the user |
| If any Dataverse MCP tool is available, use it; prefer MCP for small reads and writes (`dv-overview`); `dv-connect` registers and checks the MCP server | Never use the Dataverse MCP server or `dataverse mcp …`, and skip `dv-connect`'s MCP steps: the SDK and PAC do the same work without Copilot Credits |
| A table's plural name is the display name plus "s" (`dv-metadata`) | The plural display name must be exactly `{{APP}}_Errors` / `{{APP}}_Configs`. With the SDK, give `display_name="{{APP}}_Error"` / `"{{APP}}_Config"` and the SDK adds the "s" (checked 2026-12: 3 of 3). A plural that isn't the singular plus "s" needs our own Web API call (`DisplayCollectionName`) |
| Create a table in a solution by passing `solution=` to `tables.create` (`dv-metadata`) | It doesn't add the table: add each table with `pac solution add-solution-component` by its lowercase logical name, which brings all its columns (checked 2026-12: 4 of 4) |

Otherwise Microsoft's rules in `dv-metadata` and `dv-solution` apply unchanged: create every table and column inside a solution, use the publisher prefix on every custom schema name and never the default `new` prefix, ask before creating a publisher, and report the actual logical names after creating columns. We add only where the prefix and solution are written down: the project `AGENTS.md`.
