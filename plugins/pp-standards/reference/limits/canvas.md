# Canvas limits we've hit

What we can't do while designing or building a canvas app, and what to do instead. Used by every skill that plans, designs, builds or adopts a canvas app. Only what Microsoft's `canvas-apps` skill does not already say is here; where it does, this file links to it. Each entry names its source: a Microsoft Learn page, or "found in our builds" (checked by an eval).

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
| Any `compile_canvas` into an app that has **team-library** component instances collapses every library instance whose size reads one of its outputs (`Height: =Self.ComponentHeight`, `Self.CalculatedButtonHeight`, a tab's `SelectedTab`) to 0, on **every** screen. This happens even when the folder is unchanged, or the change is on a screen with no library instance. App components with the same pattern, and library instances with a fixed size, are not affected. The break lives in the live co-authoring session: a tab reload doesn't heal it, and re-typing the formula doesn't either. It heals once the session has had no client (no Studio tab, no MCP `connect` to that app) for about 20 minutes. The saved app is not broken, even when it was saved during the break | In an app with library instances, never compile into the app. Compile into a sandbox copy to validate, then apply in the real app by Studio paste: controls with Ctrl+V, single properties in the formula bar. If it was compiled by mistake: don't edit to "fix" the instances. Save if needed, close Studio, switch the MCP to another app, and reopen after about 20 minutes | Found in our builds (proved 3 times on a sandbox, 2026-12); Microsoft: "the Canvas Authoring MCP does not support components" ([power-platform-skills #86](https://github.com/microsoft/power-platform-skills/issues/86)) |
| A `compile_canvas` that **creates controls** (a new screen, or new controls on a screen) can turn the Studio tab grey, sometimes a few seconds after the call returns. The change is already applied on the server. Compiles that only change properties didn't do it | Wait about 10 seconds, then check whether Studio still shows its tree view. If grey: reload the tab (accept "leave page"), then sync and compare with what you sent. Don't compile the same change again: it is there | Found in our builds (3 of 3 control-creating compiles, 0 of 3 property-only); [power-platform-skills #240](https://github.com/microsoft/power-platform-skills/issues/240) |
| Neither `compile_canvas` nor a Studio paste saves the app. When the co-authoring session ends (every Studio tab closed and the MCP connected elsewhere, for about 20 minutes), unsaved work is gone: the app reopens at its last save | Ask the user to save (or save in Studio) after each verified change, and before closing Studio or switching the MCP to another app | Found in our builds |
| A container placed inside a container (`GroupContainer` child) stretches across the cross axis when `AlignInContainer` isn't written: it fills a row's height even when the row says `LayoutAlignItems.Start` and the child has its own `Height`. Paste and compile behave the same. Text controls don't stretch | Write `AlignInContainer` on every container child: `AlignInContainer.SetByContainer` to follow the parent's alignment, or `Start` / `Center` / `Stretch` explicitly (the rule is in `pp-canvas` → `screens-and-layout.md`) | Found in our builds (3 of 3, compile and paste) |
| A container, and a component's own bounds, clip what a child draws outside them: a drop shadow on a card that touches its parent's edge is cut off on that side (a card that fills its parent exactly has none), and a border there is half cut off and looks faint. Only the nearest parent counts: padding further up doesn't help. It is easy to miss; zoomed in on a phone, the sides are plainly missing | Leave room on all four sides of every card with a shadow or a border, at least 8 (`Regular` reaches about 8 to the sides and 12 below): the parent pads every side, and a card that is a component's root is inset inside the component (`pp-canvas` → `screens-and-layout.md`, *A card with a shadow or a border keeps room for it on every side*) | Found in our builds (3 of 3 in a sandbox, 2026-12: no padding, no shadow on any side; padding 8 the same as padding 32; `Semilight` and `Regular`; a component's bounds the same: card at inset 0 no shadow, inset 8 full) |
| A layout can look right in the Studio session where you built it, and collapse on the first view after a fresh load (a height that reads a stretched child) | Check layout on a fresh load: save, reload Studio, play from the start screen, open the changed screen first | Found in our builds |
