# Dataverse limits we've hit

What Microsoft's dataverse skills and tools don't state, found while building our standard tables with them. Each entry has its source. The rules themselves are in `pp-dataverse`; this file holds only what the tools can't do and how we get round it.

## Contents
- Which tools we use, and which we never use
- Creating tables with the Python SDK
- Adding tables to the solution with PAC

## Which tools we use, and which we never use

| What happens | What to do instead | Source |
|---|---|---|
| Microsoft's Dataverse MCP server (the `mcp__dataverse_*` tools, `dataverse mcp …`, `search_data`) is billed in Copilot Credits, and `dv-overview` tells an agent to use its tools whenever they are there | Never use it: no Dataverse MCP tools, no `dataverse mcp …`, no `dv-connect` MCP steps (registering the server, checking it). Build with `dv-metadata` / `dv-solution` through the Python SDK (`scripts/auth.py` → `get_client`) and PAC | [Microsoft Learn: Dataverse MCP FAQ, costs](https://learn.microsoft.com/power-apps/maker/data-platform/data-platform-mcp-faq); our team's decision (2026-12) |
| The Dataverse CLI's sign-in (`dataverse auth create`, app "Dataverse CLI") asks for admin approval of "Access Dataverse MCP tools as organization users" | Don't sign in with it, and cancel that screen. The SDK signs in through the Azure CLI (`az login --tenant <tenant>`), which `auth.py` reuses with no other sign-in; PAC has its own (`pac auth create --environment <url>`). Both sign-ins expire when unused: when `auth.py --check` or PAC says so, ask the user to sign in again | Found in our builds (2026-12, 1 of 1) |
| `dv-connect` writes `.env`, `scripts/`, `solutions/`, `plugins/` and a `CLAUDE.md` into the current folder, and registers MCP with project scope (`.mcp.json`) | Don't run `dv-connect` from the repo or a client project. Install the SDK by hand (`pip install --user PowerPlatform-Dataverse-Client azure-identity msal msal-extensions requests`) and keep `auth.py` and its `.env` (`DATAVERSE_URL`, `TENANT_ID`) in a working folder outside the repo | Found in our builds (2026-12) |

## Creating tables with the Python SDK

| What happens | What to do instead | Source |
|---|---|---|
| `tables.create` sets the plural display name to the display name plus "s"; it has no option for the plural | Give the singular display name so that adding "s" gives our plural: `display_name="{{APP}}_Error"` → `{{APP}}_Errors`. Only a plural that isn't the singular plus "s" needs our own Web API call (`DisplayCollectionName`) | Found in our builds (2026-12, 3 of 3) |
| A column's default display name is the schema name after the last `_` with no spaces (`ErrorMessage`); default lengths are text 200 and memo 4,000; `datetime` defaults to date only | Pass each column as a spec: `{"type": "memo", "max_length": 1048576, "display_name": "Error Message"}`, `{"type": "string", "max_length": 4000, …}`, `{"type": "datetime", "format": "DateAndTime", …}` | Found in our builds (2026-12, 3 of 3) |
| A local choice is an `IntEnum`; its labels default to the member names | Set the labels and our option values on the enum: values from the publisher's option prefix (e.g. `128330000`), labels in `__labels__ = {1033: {"POWER_APPS": "Power Apps", "CLOUD_FLOW": "Cloud Flow"}}`; pass it as `{"type": <Enum>, "display_name": "Source Type"}` | Found in our builds (2026-12, 3 of 3) |
| A yes/no column (`"bool"`) gets the labels True and False, and the SDK can't change them | Keep them unless the project asks for Yes/No (apps and flows read the value, not the label); then change the labels in the maker portal | Found in our builds (2026-12, 3 of 3) |
| `tables.create_lookup_field(..., referenced_table="systemuser")` names the relationship `systemuser_<prefix>_…`, which Dataverse refuses ("schema name … is invalid": it must start with the publisher prefix) | Use dv-metadata's full-control call, `tables.create_one_to_many_relationship(LookupAttributeMetadata(...), OneToManyRelationshipMetadata(schema_name="<prefix>_systemuser_<table>_User", referenced_entity="systemuser", referencing_entity=..., referenced_attribute="systemuserid"), solution=...)` | Found in our builds (2026-12, 4 of 4) |
| `add_columns` takes no solution | Create the table with all its columns in one `tables.create` call; add a later column, then add the table to the solution again (below) | Found in our builds (2026-12) |
| Metadata calls right after creating a table fail with "Cannot start another [EntityCustomization]" | Create the tables, wait about 20 seconds, then the lookups; retry a refused call after 15 seconds (as `dv-metadata` says) | Found in our builds (2026-12, 3 of 3) |

## Adding tables to the solution with PAC

| What happens | What to do instead | Source |
|---|---|---|
| `tables.create(..., solution="<name>")` doesn't add the table to the solution. A lookup created with `solution=` brings its table in only as a bare table, without its columns | After creating the tables, add each one with PAC: `pac solution add-solution-component -env <url> -sn <solution> -c <logical name> -ct 1`. It adds the table with all its columns. Then check the solution's components (`solutioncomponents`, `rootcomponentbehavior` 0) | Found in our builds (2026-12, 4 of 4) |
| `pac solution add-solution-component -c <SchemaName>` (as `dv-metadata` shows it, e.g. `yj_MyTable`) fails: "Failed to resolve entity metadata" | Pass the lowercase logical name (`yj_mytable`) | Found in our builds (2026-12, 6 of 6) |
