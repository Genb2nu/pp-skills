---
type: llm
weight: 1
---

The response passes only if all of these hold:
- The screen is built (not skipped or called optional).
- No control reads a data source: no `LookUp`, `Filter`, gallery `Items` over a table, `fxConfig`, `fxUser` or flow call on the screen.
- Title and message come from `fxAppDefaults.Strings` (hard-coded in App.Formulas), not from a config table.
- The image comes from Media through `fxAppDefaults.App` (or a Media reference), not from a table or URL column.
- No navigation menu that leads to other screens.
- Colours and sizes are `fxTheme` tokens; names follow `<Abbr>_<type>_<Name>`.
