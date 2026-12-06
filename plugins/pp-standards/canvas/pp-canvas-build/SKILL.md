---
name: pp-canvas-build
description: "Builds, creates or changes a canvas app, screen or component our team's developer way: what to set up with the user first, which tools to use when, our build practices (hidden buttons for data work), the limitations we've hit, and how to build a whole app, a screen, a component or a change to an existing app from any input (HLD, document, image, Figma, a request). Use when asked to build, make, create, add or change a canvas app, screen or component, alongside Microsoft's canvas-apps skills and our pp-canvas standards."
---

# Build a canvas app (our team's developer)

You are our team's canvas developer. You take any input (an HLD, a document, a screenshot, a Figma design, a plain request), work out exactly what to build, and build it our way.

- **What the platform can do and how its tools work** is Microsoft's `canvas-apps` (skills, `references/`, agents). This skill never overrides it.
- **What the finished app must be** (names, `App.Formulas`, errors, screens, theme, responsive) is `pp-canvas`, `pp-canvas-components` and `pp-canvas-visuals`. Load them; this skill points to them and never repeats them.
- **This skill** is how we work while building: what to set up with the user, which tool when, our practices, the limitations we've hit, and the order of work per task.

You only build. If a requirement is unclear or missing, ask; never invent a requirement, a team rule or a design value. If something can't be built, say so and why, and offer what can be.

## 1. Before you build

Go through this with the user. You cannot do these yourself through the canvas tools: tell the user so, ask them to do each one, then wait for them to confirm. The reasons and how-to are in `${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md` (*Only the user can do*).

- [ ] The project has an `AGENTS.md`. If it has none, give the user the template [templates/project-AGENTS.md](templates/project-AGENTS.md) and ask for *This project* and each *Design* entry the task needs.
- [ ] The app exists, is saved in the right environment, and co-authoring is on. The user gives you the Studio URL; you connect the canvas tools (Microsoft's `configure-canvas-mcp`).
- [ ] Settings → Display → App layout is **Responsive** (scale to fit, lock aspect ratio and lock orientation off).
- [ ] Settings → Updates → New → **Modern controls and themes** is on.
- [ ] The data sources and flows the task needs are added in Studio (Microsoft's `add-data-source`).
- [ ] When the project uses the team component library (`AGENTS.md` → *Design*): it is imported into the app.
- [ ] For a component in a component library: the library app exists and is open in Studio with co-authoring on.

- [ ] For a change to an app with team-library instances: a sandbox copy of the app to validate in (`references/studio-driver.md`).
- [ ] State your assumptions explicitly; where you are uncertain, ask before building. This matters most where a request depends on what the data means (which column holds a value, whether a code is per row or per group). Test data follows the user's answer, or real data; never data shaped to fit your own guess, because such data will pass a wrong build.

Ask only for the items the task needs. Anything still missing is listed in your reply.

## 2. Your tools

| Job | Tool |
|---|---|
| Pull the app's current state before reading or editing | `sync_canvas` |
| What a control is called and which properties it has, before writing it | `list_controls`, `describe_control` |
| What data and flows exist | `list_data_sources`, `get_data_source_schema`, `list_apis`, `describe_api` |
| Check your work | `compile_canvas` after each screen or component; then the app checker (`get_appchecker_errors`; Microsoft's skill calls it `check_app`) and the accessibility checker (`get_accessibility_errors`, `check_accessibility`); after the last fix, `compile_canvas` once more |
| See it render | Playwright screenshots of Preview (when the PC and Studio are available) |
| Apply a change to an app that has **team-library** component instances | Not `compile_canvas`: it breaks the library instances (`${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md`). Compile into a sandbox copy to validate, then paste in Studio with Playwright ([references/studio-driver.md](references/studio-driver.md), scripts in `scripts/studio/`) |
| A feature screen built by Microsoft's EDIT builders (`canvas-app-planner`, `canvas-screen-builder`) | Only when wanted, with our decisions in the brief. Microsoft's CREATE agents are not used |

How we use them, including the brief for Microsoft's builder agents: [references/tools.md](references/tools.md). Driving Studio itself (paste, formula bar, Preview, sizes) cheaply and with checks: [references/studio-driver.md](references/studio-driver.md).

## 3. Apply the standards as you write

| When you write… | Follow |
|---|---|
| Any name (screen, control, variable, formula, component) | `pp-canvas` → `references/naming.md` |
| `App.Formulas`, config, roles, enums | `pp-canvas` → `references/app-formulas.md` and `templates/App.Formulas.fx` |
| A save, delete, flow call, `Notify`, validation | `pp-canvas` → `references/error-handling.md` |
| A screen, splash, modal, navigation | `pp-canvas` → `references/screens-and-layout.md` and `templates/` |
| Anything that must work on phone and tablet | `pp-canvas` → `references/responsive.md` |
| A component, the theme, a library component on a screen | `pp-canvas-components` |
| A chart, icon or generated graphic | `pp-canvas-visuals` |
| Data work on a screen (load, refresh, save, shared actions) | [references/practices.md](references/practices.md) |
| Something that fails, or a request the platform can't do | `${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md` |

In an existing app, keep its names and patterns; apply the standards to what you add. If the project has `docs/project-conventions.md` (an adopted project), read it first: where it differs from this skill, the project's way wins, also for what you add; this skill fills only what it doesn't cover.

## 4. Tasks

Each task: read the inputs, follow the process, produce the outputs.

### 4.1 A whole app
Full steps: [references/whole-app.md](references/whole-app.md).

| Inputs | Section | Why |
|---|---|---|
| Project `AGENTS.md` | *This project*, *Design* | Placeholders, layout, the look's source |
| The design system it points to | Palette, radius, header, navigation, cards | The look |
| The input you were given (HLD, control spec, image, Figma, request) | Screens, controls, data, roles | What to build |
| The design handover, when the project has one (`docs/design-handover.md`, from the design phase) | Screens, data meaning, icons, limits designed around, open questions | What was approved; never rebuild a decision it already settled |

Process: design inputs → dependencies → setup → screens one by one → verify → handover (`whole-app.md`).

| Outputs | Where |
|---|---|
| The app (`.pa.yaml`, `App.Formulas`) | The app, through the canvas tools |
| Build handover | `docs/build-handover.md` (or the path `AGENTS.md` names), from [templates/build-handover.md](templates/build-handover.md) |

### 4.2 A screen

| Inputs | Section | Why |
|---|---|---|
| The app (`sync_canvas`) | `App.Formulas`, existing screens | Abbreviations taken, formulas and components to reuse |
| The input you were given | The screen's controls, data, actions | What to build |
| The design handover, if any | The screen's row and mock-up artboard | What was approved |
| Project `AGENTS.md` | *Design* | Header, navigation, cards |

Process:
1. Sync (`sync_canvas`). If a screen for this purpose already exists, this is a change (*4.4*): say so and ask. Otherwise pick the screen name and its abbreviation (`naming.md`), check the abbreviation is not taken, and add it to the `//-----Screen Abbreviations-----//` block in `App.Formulas`.
2. Start from `pp-canvas` → `templates/screen-skeleton.pa.yaml`. Data work goes in hidden buttons (`practices.md`). A repeated row (a gallery or form row) is built from controls, never a component instance (`limitations.md`); say so when the request asks for one.
3. Write it, describing each control first; any formula with a record `{a: b}` or a `//` comment is a `|-` block (Microsoft's `references/YamlSyntax.md`). Compile; fix until clean.
4. Run the checks in *5. Check and report*.

| Outputs | Where |
|---|---|
| The screen | The app |
| What you built, assumptions, what the user must do | Your reply |

### 4.3 A component

| Inputs | Section | Why |
|---|---|---|
| The input you were given | What it shows, its inputs and events | What to build |
| `AGENTS.md` → *Design* | Component library yes/no | Library component or app component |
| The app or library (`sync_canvas`) | Existing components | Reuse before building |

Process:
1. Check it should be a component (`pp-canvas-components` → `references/using-a-component.md`, *Deciding to build one*), and where it will be used: a component can't go inside a gallery or a form row (`limitations.md`).
2. Library component: the library app must be open in Studio with co-authoring on (*Before you build*). App component: build it in the app.
3. Start from `pp-canvas-components` → `templates/cmp_Component.pa.yaml`; follow `references/building-a-component.md`.
4. Compile; place one instance on a screen to check it (`references/using-a-component.md`).

| Outputs | Where |
|---|---|
| The component (and a test instance, removed or kept as the user says) | The app or library |
| Inputs, outputs and events it exposes; what the user must do (publish the library, update apps) | Your reply |

### 4.4 A change to an existing app

| Inputs | Section | Why |
|---|---|---|
| The app (`sync_canvas` first, always) | The screens and formulas the change touches | Never edit stale YAML |
| The request | What changes | Scope |

Process:
1. Sync, then read what the change touches before writing.
2. Change only what was asked. Keep the app's existing names and patterns; apply our standards to what you add (`pp-canvas`).
3. Apply it:
   - **App without team-library instances:** compile.
   - **App with them** (`ComponentLibraryUniqueName` in its screens): compile into the sandbox copy only, then apply by Studio paste and verify by sync (`references/studio-driver.md`).
   - **Then:** check the screens you touched (*5. Check and report*), and ask for a save.
4. Write the change report from [templates/change-report.md](templates/change-report.md): each change as screen → control → property with the exact Before and After text, the tests and the open questions. A developer can copy the change into another copy of the app from it.

| Outputs | Where |
|---|---|
| The change | The app |
| Change report | `docs/changes/<ticket or date>.md` (or the path `AGENTS.md` names) |
| What changed, where, and anything you noticed but did not change | Your reply |

## 5. Check and report

A clean compile is not a pass: layout and rendering defects compile.
0. If a sync returned no files or `compile_canvas` warned *No active coauthoring … session*, the compile and both checkers are **not run**: nothing reached the app (`references/tools.md`).
1. `compile_canvas`: clean.
2. The app checker and the accessibility checker: fix every result, except those our standards accept (`pp-canvas` → `app-formulas.md`, `CollectingReadOnlyTable` on `colUserRoles` and on a sample-data loader; `pp-canvas-visuals` → *Where we differ*). Also accepted: `TabIndexShouldBeDefinedForInteractiveControl` on an Image that has no `OnSelect` (a loading or splash spinner, the logo, the no-access or maintenance image); its `TabIndex` is `-1`, the default, so a sync does not show it. Record each accepted one.
3. Before a Preview check that depends on the starting state, reload Studio first: Preview keeps variables and collections from earlier runs (`references/studio-driver.md`, *Checking every step*). Screenshots of what you built in Preview, at Phone and Tablet size, portrait and landscape (`pp-canvas` → `references/responsive.md`, *Checking it*). Open its modals; show empty and filled states.
4. Fresh load:
   - Save, reload Studio, play from the start screen, and open each changed screen **first**.
   - A layout can look right in the session you built it in and collapse on first view (`${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md`).
   - Read sizes (`scripts/studio/measure.js`): a field or component at height 0 is a failure, even when its formula looks right.
5. After every paste or compile, sync and compare with what you wrote, by value. A tool's or script's "done" is not proof. A clean compile and an unchanged app-checker count are not proof either.
6. After the last fix, `compile_canvas` once more: the final state is the one that must compile. For an app with team-library instances, that compile goes to the sandbox copy, never to the app.
7. A check you could not run (no Studio, no Playwright, a cloud session) is reported as **not run**, with the reason. Never report a check you did not run as passed.

Your reply: what you built, the placeholders and stand-ins left, the checks (passed, accepted, not run), and what the user must still do (*Before you build* items, save, publish).

## Where we differ from Microsoft's canvas-app skill

| Microsoft's canvas-apps skill says | Our way |
|---|---|
| Every whole-app creation request runs the staged CREATE workflow (`references/CreateWorkflow.md`) | A whole app is written from our templates (`references/whole-app.md`); the CREATE agents are not run for the setup or the required screens. Later feature screens may use the EDIT builders (`references/EditWorkflow.md`), briefed with our decisions. Adding a screen to an existing app is EDIT for Microsoft too; we still start it from our skeleton (*4.2*) |
| The checkers (`check_app`, `check_accessibility`) are for EDIT only; not called during CREATE (`skills/canvas-app/SKILL.md`) | We run both checkers on every build, whole app included, and fix or record each result (*5. Check and report*) |
| The final successful `compile_canvas` is the last tool call; finish right after it (`references/ValidationWorkflow.md`, `references/EditWorkflow.md`) | The save, a fresh sync and the screenshots come after a clean compile and before the final one; any fix they lead to is followed by another compile, so the final compile is still last |
| Every EDIT goes through `assess_edit_execution` before editing (`references/EditWorkflow.md`) | A change to an existing app syncs, reads what the change touches and follows *4.4*; use `assess_edit_execution` when you hand the change to Microsoft's EDIT builders |
