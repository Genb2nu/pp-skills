# Writing the outputs

Write each file only after the developer has seen the summary and agreed to that file. Write in the client project, never in the plugin.

## Contents
- `AGENTS.md`
- `docs/project-conventions.md`
- The insight report
- What never goes in

## `AGENTS.md`
If the project has none, start from the template ([../../pp-canvas-build/templates/project-AGENTS.md](../../pp-canvas-build/templates/project-AGENTS.md)); if it has one, change only what adoption settles.

- *This project*: `{{PUBLISHER}}`, `{{PREFIX}}` (from `solution.xml`), `{{ORG}}`, `{{APP}}` (from the names in use; ask if unclear), Layout (Phone or Tablet), environment and solution names.
- *Design*: Component library, Security roles, Maintenance screen from the patterns you found; Breakpoints if the project uses its own; Design system: where the project's look is defined (its theme record, a design file, or "the app's theme record in `App.Formulas`" when there is no separate design system); Status colours and Navigation: `design system` if the app defines them, else blank (ask).
- *Project-specific rules*, first line: `This project was adopted: follow docs/project-conventions.md. Where it differs from the team standards, the project's way wins; the standards fill only what it doesn't cover.`

Keep `AGENTS.md` under about 100 lines; detail goes in the conventions file.

## `docs/project-conventions.md`
From [../templates/project-conventions.md](../templates/project-conventions.md). One section per product (canvas, flows, Dataverse), one row per convention:

| Column | Holds |
|---|---|
| Topic | The checklist item (control names, palette, error table …) |
| This project | The convention, stated as a rule a developer can follow ("Controls are `<ScreenAbbr>_<type>_<Name>`, e.g. `HS_btn_Submit`") |
| Example | One real example with its file |
| Our standard | *same*, *differs: <how>*, or *no rule* |

Then: the palette and theme tokens exactly as the project names them; the decisions the developer made on *mixed* items; and *Open questions* for anything still unsettled.

Write conventions as rules for new work ("use…"), not as an inventory. When the project's way is *mixed* and the developer chose one, write the chosen one and note that older parts use the other.

## The insight report
From [../templates/adopt-insights.md](../templates/adopt-insights.md), to `docs/pp-insights/adopt-<yyyy-mm-dd>.md`. It is for the plugin owner; the developer sends it when they report something. It lists:
- where the project differs from our standards (topic, the project's way, our way, one example);
- topics our standards have no rule for, and what this project does;
- patterns that worked and may be worth adding to the standards;
- what adoption couldn't read, and anything in our skills that was unclear or wrong while adopting.

It may name the client's project, because it goes to the owner and not into the plugin. Whatever the owner takes into the plugin is rewritten generically.

## What never goes in
- Secrets: connection strings, keys, passwords, tokens, personal email addresses.
- Data from the tables, unless the developer asked for it.
- Changes to the app, flows or tables: adoption records; it doesn't fix.
