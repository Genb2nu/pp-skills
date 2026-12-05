# Canvas checklist

What to extract from each canvas app, where to find it, and what our standard says (to compare). Record each item as: the project's convention, one example (file and line), confidence (*consistent*, *mixed*, *thin*), and *same* / *differs* / *we have no rule* against `pp-canvas` and its specialists.

## Contents
- App and layout
- Naming
- Configuration and formulas
- Design and colour scheme
- Components
- Likely defects to flag
- Errors
- Screens and patterns
- Layout and responsive
- Data work and flows

## App and layout
| Look for | Where | Compare with |
|---|---|---|
| Phone or Tablet layout | Screen `Width`/`Height` defaults in `_EditorState.pa.yaml` or the app's document layout; a `Phone` layout app uses doubled coordinates | `pp-canvas` → `responsive.md` (`fxDesignScale`) |
| App layout settings (scale to fit) | Not in the YAML: ask the developer | `pp-canvas` → `app-formulas.md` |
| Start screen | `App.pa.yaml` `StartScreen` | `scr_Splash` |
| `App.OnStart` | `App.pa.yaml` | We use none |

## Naming
| Look for | Where | Compare with |
|---|---|---|
| Screen names and their abbreviation scheme | Screen file names; control-name prefixes per screen | `pp-canvas` → `naming.md` |
| Control names: order of parts, type prefixes, separators | Every control in every screen | `<Abbr>_<type>_<PascalName>` |
| Controls inside components | `Components/*.pa.yaml` | `<type>_<ComponentStem><Part>` |
| Variables (global, context, collections), named formulas, functions, parameters, types | `App.pa.yaml` `Formulas`, every `Set`/`UpdateContext`/`Collect` | `gbl`/`ctx`/`col`, `fx`, `fn`, `scp`, `type` |
| Default names left in (`Label1`, `Container2`) | Every screen | We allow none |

Count, don't eyeball: tally the prefixes you see. Two schemes in use is *mixed*: ask which one new work uses.

## Configuration and formulas
| Look for | Where | Compare with |
|---|---|---|
| Developer constants (texts, formats, layout numbers): one record, scattered literals, or variables | `App.Formulas`, screens | `fxAppDefaults` |
| Business settings and where they come from (a config table and its key) | `App.Formulas`, `LookUp` on a settings table | `fxConfig` |
| The current user and role flags | `App.Formulas`, the start screen | `fxUser`, `fxIsUser<Role>` |
| Enums, regex, menu as data | `App.Formulas` | `fxEnum`, `fxRegex`, `fxMenuItems` |
| Section order or banners in `App.Formulas` | `App.Formulas` | Our banner sections |

## Design and colour scheme
| Look for | Where | Compare with |
|---|---|---|
| Where colours live: a theme record, the modern theme (`App.Theme`), the component library's theme, or literals in controls | `App.Formulas`, `App.pa.yaml`, controls' `Fill`/`Color` | `pp-canvas-components` → `theme.md` |
| The palette: token names and values | The theme record | Record names and values exactly; never rename them to ours |
| Typography (font, sizes), spacing, radius scale and how controls use them | The theme record; control properties | `theme.md` |
| Literal colours or sizes in screens, and how many | Search `RGBA(`, `ColorValue(`, `#` in screens | We allow none in screens |
| Status colours and where they map | `Switch`/`If` on status, a status map | `fxStatusStyles` |
| Header, navigation, cards: how they look and which controls or components draw them | The screens | From the project's design |

## Components
| Look for | Where | Compare with |
|---|---|---|
| A component library in use (`ComponentLibraryUniqueName` on instances) and which components | Screens | `AGENTS.md` → *Design* → Component library |
| App components, their inputs and outputs, how they get the theme | `Components/` | `pp-canvas-components` → `building-a-component.md` |
| **Build risk:** library instances whose size reads a component output (`Self.ComponentHeight`, `Self.CalculatedButtonHeight`, `SelectedTab`) | Screens | Record in the conventions file under *Build route*: "Team-library instances: changes are applied by Studio paste, never `compile_canvas`" (`${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md`). Tell the developer |

## Likely defects to flag
Existing code that breaks one of our rules **and** shows a defect. Record each in the insight report and tell the developer. Don't fix it during adoption: the project's way stays until a ticket asks.

| Look for | Where | Why it matters |
|---|---|---|
| Text built into an SVG or HTML (`data:image/svg+xml`, `HtmlText`) from data, without escaping `&` and `<` | Components (charts), screens | One `&` in a label (a short name such as `R&D`) makes the SVG invalid, so the whole image is blank (`pp-canvas-visuals` → `charts.md`) |
| A container child with no `AlignInContainer` inside a row whose `Height` reads that child | Screens | It stretches to the row; the height loop collapses on first view (`pp-canvas` → `screens-and-layout.md`) |

## Errors
| Look for | Where | Compare with |
|---|---|---|
| `App.OnError` and what it does | `App.pa.yaml` | Logs every error and notifies |
| An error table, its name and columns | Patches to it; `customizations.xml` | `pp-dataverse` → `error-log-table.md` |
| Logging functions and how saves handle errors (`IfError`, `Errors()`) | `App.Formulas`, save buttons | `pp-canvas` → `error-handling.md` |
| How the app handles a flow's failure | `.Run(` calls | Checks `error_message`, logs |
| Notification texts and timeouts | `Notify(` calls | From `fxAppDefaults` |

## Screens and patterns
Decide which of our patterns the project uses; these fill the *Design* rows:

| Pattern | Signs |
|---|---|
| Security roles | A roles flow or role lookup at start-up, role flags, a no-access screen |
| Maintenance | A maintenance screen, a maintenance flag in config |
| Persona switch | A test-only role switcher |
| FAQ | An FAQ screen |
| Component library | Instances with `ComponentLibraryUniqueName` |

Also record the screen set and the start-up sequence (what loads first, how routing decides), modals (how they open, their state variables), and the loading state.

## Layout and responsive
| Look for | Where | Compare with |
|---|---|---|
| Auto-layout containers or absolute `X`/`Y` | Screens | `pp-canvas` → `screens-and-layout.md` |
| Breakpoints and how screens branch (`App.Width`, a size formula, separate phone screens) | `App.Formulas`, screens | `pp-canvas` → `responsive.md` |

## Data work and flows
| Look for | Where | Compare with |
|---|---|---|
| Where screens load data: `OnVisible`, hidden buttons, named formulas | Screens | `pp-canvas-build` → practices (hidden buttons) |
| Saves: `Patch`, `SubmitForm`, functions | Save buttons | `fnSave<Thing>` |
| Calls to flows and how inputs and outputs are passed (dates as text?) | `.Run(` calls | `pp-flows` → `canvas-contract.md` |
