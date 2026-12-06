# Dataverse checklist

What to extract from the solution's Dataverse parts (`customizations.xml`, `Roles/`, `environmentvariabledefinitions/`). Record each item as: the project's convention, one example, confidence (*consistent*, *mixed*, *thin*), and *same* / *differs* / *we have no rule* against `pp-dataverse`.

## Contents
- Publisher and names
- Columns and choices
- The error and config tables
- Security roles
- Environment variables

## Publisher and names
| Look for | Where | Compare with |
|---|---|---|
| Publisher name and customisation prefix | `solution.xml` | Goes into `AGENTS.md` → *This project* (`{{PUBLISHER}}`, `{{PREFIX}}`) |
| Table display names (singular and plural) and schema names: app code in the name? separators? case? | `<Entity>` elements: `LocalizedName`, `LocalizedCollectionName`, `Name` | We have no rule for our own tables (record it) |
| Organisation and app codes as used in names | Table, flow and role names | `{{ORG}}`, `{{APP}}` |

## Columns and choices
| Look for | Where | Compare with |
|---|---|---|
| Column display and schema names | `<attribute>` elements | We have no rule (record it) |
| Choices: local or global; option labels; status columns as choice or lookup | `<optionsets>`, `<attribute>` type `picklist` | Source Type is local; other choices: no rule |
| Text columns' types and lengths for long text | `Type`, `MaxLength` | Long error columns are multiple lines |

## The error and config tables
| Look for | Where | Compare with |
|---|---|---|
| An error log table: name, columns, types, who writes it (app, flows) | `<Entity>`, the canvas and flow writes | `pp-dataverse` → `error-log-table.md` |
| A config or settings table: name, key, one row per environment?, which columns (maintenance flag, test flag, business settings) | `<Entity>`, the app's `LookUp` | `pp-dataverse` → `config-table.md` |

## Security roles
| Look for | Where | Compare with |
|---|---|---|
| Role names and the naming pattern | `<Roles>`, `Roles/` | `pp-dataverse` → `security-roles.md` |
| How the app reads roles (a flow, a lookup, team membership) | The canvas start-up | The roles flow contract |
| Privileges on the error and config tables, if visible | Role privilege lists | Create/Read/Append on the log, Append To on Users, org-level read on config |

## Environment variables
| Look for | Where | Compare with |
|---|---|---|
| Names, types, and who reads them (the app's config key, flow settings) | `environmentvariabledefinitions/`, app and flow references | We have no rule (record it) |
