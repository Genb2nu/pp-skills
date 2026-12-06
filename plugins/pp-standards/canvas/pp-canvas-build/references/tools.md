# Working with Microsoft's canvas tooling

How we use Microsoft's canvas tools and builder agents. What each tool does and how to call it is Microsoft's `canvas-apps`; this file is only our way of using them.

## Contents
- Our templates first, Microsoft's tools to check
- Briefing Microsoft's builder agents
- The team component library

## Our templates first, Microsoft's tools to check
- Sync (`sync_canvas`) before reading or editing the app, every time: the app may have changed in Studio. Sync into a dedicated app folder that holds only the app's `.pa.yaml` files; the build handover and other documents go elsewhere (`docs/`).
- A sync returns no files, or `compile_canvas` warns *No active coauthoring canvas designer session*: the Studio tab is closed. Stop editing the app; ask the user to open it in Studio with co-authoring on and keep the tab open, then sync again. Until then nothing you compile is applied, and the checkers return clean because there is nothing to check.
- A standards setup (a new app, `App.Formulas`, the required screens) is written from our templates (`pp-canvas` → `templates/`). Microsoft's tools describe the controls (`describe_control`) and compile (`compile_canvas`).
- `Control:` values in our templates are placeholders: copy each from `describe_control`.
- Microsoft's EDIT builders (`canvas-app-planner`, `canvas-screen-builder`, through the canvas-app skill) are used only for new feature screens, and only when wanted; a screen added to an existing app is EDIT work in Microsoft's terms (`references/EditWorkflow.md`). Its CREATE agents are not used (*Where we differ* in `SKILL.md`).
- Delete the default `Screen1`; the app starts at `scr_Splash`.

## Briefing Microsoft's builder agents
Put our decisions into the brief you give Microsoft's canvas-app skill or its builder agents:
- container structure, and the project's screen structure from its design, stated explicitly;
- names with our prefixes (`RD_btn_`, `RD_lbl_` …);
- `fxTheme` tokens and `fxAppDefaults` strings;
- the `IfError` save idiom, and `fxIsMobileLayout`;
- the project's components to use;
- every confirmation is an in-app modal, not `Confirm()`;
- always: the modal `con_` containers and the loading spinner are screen-level siblings after the root. If the design has fixed chrome (a header that stays), one content container owns the scroll.

Output that comes back with default names, literal colours or an unchecked `Patch` is corrected to our standards (`pp-canvas`).

## The team component library
In a project that uses the team component library (`AGENTS.md` → *Design*), before placing **any** button, input, header, modal or spinner, check `pp-canvas-components` → `references/library-catalog.md`. A project with its own design builds these to that design.

1. Confirm with `list_controls` and `describe_control` that the library's components are in the app, and take the library's unique name from there.
2. If they are missing, ask the user to import the component library in Studio (`${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md`), and wait.
3. Only if the user says it is unavailable, build with standard controls as stand-ins: the rule is `pp-canvas-components` (*Consuming a component*: the `// TODO: replace with library cmp_<Name>` marker). Give each stand-in a width budget (`Width: =If(fxIsMobileLayout, Parent.Width, <fxAppDefaults.Layout value>)`, Microsoft's `QACHK-ACTION-LABEL-FIT`) and list the stand-ins in your reply.
