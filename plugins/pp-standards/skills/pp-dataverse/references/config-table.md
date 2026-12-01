# The config table

Standing rule: the business changes settings without a release. The canvas app reads this table through `fxConfig` (`pp-canvas` → `references/app-formulas.md`, *fxConfig — business configuration*):

```powerfx
fxConfig = LookUp({{APP}}_Configs, Key = fxAppDefaults.EnvironmentVariables.ConfigKey);
```

How to create the table and its columns is Microsoft's (`dv-metadata`).

### **MUST** Every app has `{{APP}}_Configs` with Key; patterns add their columns
Named so the app refers to it as `{{APP}}_Configs` (its plural display name, set explicitly: `dv-metadata` would add an "s"). Key is every app's, and is the table's primary name column; a pattern's column is added only when the project has that pattern:

| Column | Type | Kind | Holds |
|---|---|---|---|
| Key | text | baseline | identifies the row; equals the app's `fxAppDefaults.EnvironmentVariables.ConfigKey` |
| Maintenance Mode | yes/no | pattern: Maintenance (`AGENTS.md` → *Design* → Maintenance screen yes) | on: the splash sends everyone (except admins, with Security roles) to `scr_Maintenance` |
| Environment is UAT | yes/no | pattern: Persona switch (only when the requirements ask for it) | on only in test environments; shows the persona switch |

The app reads columns by display name (`fxConfig.'Maintenance Mode'`), so keep these display names exactly.

Why: the splash routing and the persona switch read these columns when the project has those patterns. A missing column stops the app compiling; a column the project has no use for is a setting nobody reads.

Bad: Maintenance Mode on the config table of a project with no maintenance mode.

Good: Maintenance Mode as a yes/no column.

Bad: `MaintenanceMode` or `Maintenance` as the display name; Maintenance Mode as a choice with Yes and No options (the app then needs a comparison instead of reading it as true/false).

### One row per environment, found by its Key
Each environment has one row in `{{APP}}_Configs`. Its Key equals the app's config key, which is `Config` unless the project changed `fxAppDefaults.EnvironmentVariables.ConfigKey`.

Why: `fxConfig` is a `LookUp` on Key. No matching row leaves every setting blank; a second matching row makes it unclear which settings the app is using.

Good (a project with both patterns): the test environment's row has Key `Config`, Maintenance Mode off, Environment is UAT on; the production row has Key `Config`, Maintenance Mode off, Environment is UAT off.

Bad: two rows with Key `Config` in one environment; a row with Key `Production` while the app looks for `Config`.

### Environment is UAT is off in production
Pattern: Persona switch. It shows the persona switch, which lets a tester view the app as another role. Turn it on only in test environments.

Bad: copying the test row into production with Environment is UAT still on.

### A business setting is a column on the config row
Anything the business may change without a release (a limit, an approver address, a message the business words) is a new column on `{{APP}}_Configs`, beside Key. Developer constants (formats, timeouts, layout numbers, the app's own text) stay in the app's `fxAppDefaults`.

Why: the app reads every setting from the one row `fxConfig` returns; a setting elsewhere needs its own lookup and its own home.

Good: a `Word Limit` whole-number column on `{{APP}}_Configs`, read as `fxConfig.'Word Limit'`.

Bad: the limit hard-coded in the app; a second settings table; a row per setting (`Key = "WordLimit"`, `Value = "200"`).

### The no-access wording is never in the config table
`scr_NonAuthorized` (Security roles) reads no data source, because the user has no access. Its title and message are hard-coded in the app's `fxAppDefaults.Strings`.

Bad: a `No Access Message` column on `{{APP}}_Configs`.

### Not decided
Who may change the config row (Write on `{{APP}}_Configs`) and where they do it, how the config row reaches each environment (it is data, not a solution component), whether settings use Dataverse environment variables instead, the schema and logical names of the columns, and the format of Key have no standard yet. Ask the user and say in your reply what you assumed.
