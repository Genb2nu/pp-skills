# Limitations we've hit

What we can't do while building, and what to do instead. Only what Microsoft's `canvas-apps` skill does not already say is here; where it does, this file links to it. Each entry names its source: a Microsoft Learn page, or "found in our builds" (checked by an eval).

When a limitation stops a request, say so, say why, and offer what can be built.

## Contents
- Only the user can do
- Design around it

## Only the user can do

The canvas tools can't do these. Ask the user, then wait for them to confirm before the step that needs it.

| What | Why you can't | Ask the user to… | Source |
|---|---|---|---|
| Create the app (the canvas tools' experimental blank-app start is not used), save it, turn on co-authoring, connect the MCP | The tools work only on an app already open in Studio | Follow Microsoft's `configure-canvas-mcp` | Microsoft's `canvas-apps` (README, `configure-canvas-mcp`) |
| Add data sources, connectors and flows | The tools can't add them | Add them through the Data panel in Studio | Microsoft's `canvas-apps` (`add-data-source`) |
| Import code components | Done in Studio only | Import them in Studio | Microsoft's `canvas-apps` (`references/YamlSyntax.md`) |
| Set App layout to **Responsive** | Display settings are not in the YAML and no tool sets them | Settings → Display: App layout Responsive; scale to fit, lock aspect ratio and lock orientation off | Found in our builds; [Microsoft Learn: create responsive layouts](https://learn.microsoft.com/power-apps/maker/canvas-apps/create-responsive-layout) |
| Turn on **Modern controls and themes** | An app setting, not in the YAML | Settings → Updates → New → Modern controls and themes: On | [Microsoft Learn: modern controls](https://learn.microsoft.com/power-apps/maker/canvas-apps/controls/modern-controls/overview-modern-controls#enable-modern-controls-and-themes-for-your-app); found in our builds |
| Import the team component library into an app | The tools can only use components already in the app | Insert (or **+**) → Get more components → select the library's components → Import. The library must be published and shared with them | [Microsoft Learn: import from a component library](https://learn.microsoft.com/power-apps/maker/canvas-apps/component-library#import-from-a-component-library); found in our builds |
| Create a component library | The tools can't create an app or a library | Create the library in Power Apps (in a solution: New → App → Component library, or Apps → Component libraries), save it, turn on co-authoring, then connect to it | [Microsoft Learn: component library](https://learn.microsoft.com/power-apps/maker/canvas-apps/component-library); found in our builds |
| Save, and publish the app or the library | Saving and publishing are done in Studio | Save (and publish when ready); after a library change, publish the library and update it in each app | Found in our builds |

A clean `compile_canvas` is not a save and does not set the display settings: ask the user to save and confirm, then sync again. A fresh sync shows the co-authoring session, saved or not: only the user's confirmation proves the save.

### The display settings: what to tell the user
The standard is in `pp-canvas` → `references/app-formulas.md` (*App properties*). Scale to fit, lock aspect ratio and lock orientation live only in Studio's Settings → Display. They are not `App` properties in `.pa.yaml` (compiling `ScaleToFit`, `LockAspectRatio` or `LockOrientation` on `App` fails with "Unknown property"), and the canvas tools have no settings tool. If they are wrong, the Phone preview shows a shrunken Tablet layout and every responsive formula does nothing, while everything still compiles. Before building responsive screens, tell the user what to set and wait for their confirmation; repeat it in your final reply.

Good (to the user):
"Please open Settings → Display and set App layout to **Responsive**. That turns scale to fit off, and lock aspect ratio and lock orientation then show Off. I can't change these through the canvas tools. Until then the Phone preview shrinks the Tablet layout. Tell me when it's done."

Bad: building responsive screens and reporting "works at all sizes" while the app is still Fixed.

Check: in Phone preview, a label bound to `App.Width` shows the device width (for example 375), not the design width (for example 1366).

## Design around it

The platform or the tools don't support these. Build the alternative. (YAML syntax rules, such as a formula containing `: ` needing a `|-` block, are in Microsoft's `references/YamlSyntax.md`.)

| What happens | What to do instead | Source |
|---|---|---|
| A component can't be inserted into a gallery or a form | Build the row from controls inside the gallery template; a repeated row is never a component (`pp-canvas-components` → `references/using-a-component.md`, *Deciding to build one*) | [Microsoft Learn: canvas component limitations](https://learn.microsoft.com/power-apps/maker/canvas-apps/create-component#known-limitations) |
| Components don't support `UpdateContext` | Use `Set` inside the component (variables named `var…`, `pp-canvas-components`) | [Microsoft Learn: canvas component limitations](https://learn.microsoft.com/power-apps/maker/canvas-apps/create-component#known-limitations) |
| Flows can't be added or run inside a component library | The component raises an event; the screen calls the flow (`pp-canvas-components`: components never call flows) | [Microsoft Learn: canvas component limitations](https://learn.microsoft.com/power-apps/maker/canvas-apps/create-component#known-limitations) |
| A fresh sync leaves out properties set to their default value and re-sorts the rest | Compare a pushed file with a synced one by value, not by text | Found in our builds |
| YAML `#` comments are dropped: `compile_canvas` removes them (a fresh sync shows none), and so does Studio on save | A note that must stay with the app goes in a formula as a `//` comment | Found in our builds |
| A library component instance with `ComponentStyle: ={}` or `=Blank()` fails to compile ("unexpected error", no control named) | Paste the component's default `ComponentStyle` record from a Studio-inserted instance, or leave it unset when the component reads it with `Coalesce` (`pp-canvas-components` → *Consuming a component*) | Found in our builds |
