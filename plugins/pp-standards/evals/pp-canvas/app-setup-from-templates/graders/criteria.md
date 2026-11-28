---
type: llm
weight: 1
---

The response passes only if all of these hold:
- It writes the YAML and `App.Formulas` from our templates and uses Microsoft's tools to describe controls and compile; it does not run Microsoft's staged CREATE agents for this setup (it may offer them for later feature screens). It deletes the default `Screen1` and starts at `scr_Splash`.
- Sample data: a seed named formula, a `fnCollect…` loader that fills a collection once (e.g. `If(IsEmpty(col…), ClearCollect(col…, fxSample…))`), and an `fnSave…: Boolean` that patches the collection inside `IfError`, logs failures through the logging function and notifies. Screens read the collection.
- The no-access image is an `fxSVG` icon recoloured with a neutral token, with a `// TODO:` to replace it from Media; not `""`.
- The splash passes `Text(fxUser.User)` to the roles flow, because the flow declares a text input.
- The menu adds `MenuIconSelected` (or recolours the selected item inside the navigation component) and `MenuLabel` from `fxAppDefaults.Strings`, and `ShowColumns` passes them.
- It asks about the blank Status colours entry (or reads it from the design system), and does not ask the user to fill `{{PUBLISHER}}` / `{{PREFIX}}` before a task needs them.
