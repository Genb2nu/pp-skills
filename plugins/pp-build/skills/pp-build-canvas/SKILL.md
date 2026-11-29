---
name: pp-build-canvas
description: Our team's build procedure for a canvas app from its design - read the project's design and handover files, check dependencies, set up App.Formulas and the required screens, build the screens, verify (compile, app checker, accessibility checker, screenshots), write the build handover. Use when asked to build, implement or generate a canvas app or its screens from a design, HLD or control spec, alongside Microsoft's canvas-apps skills and our pp-canvas standards.
---

# Build a canvas app (our team's procedure)

This skill is the **order of work** for the build phase. It holds no product rules. How the app is named, themed, structured and error-handled is in `pp-standards` (`pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`); what the platform can do is Microsoft's `canvas-apps` skills and tools. Load those too. If this skill and `pp-canvas` disagree, `pp-canvas` wins.

If the task needs a rule none of them has, say so and ask. Never invent a team rule or a design value.

## Input / output files
- Reads: the project's `AGENTS.md` (*This project*, *Design*), the design system it points to, and the design handover files (requirements, HLD, control spec: screens, controls, data, roles). Paths are in `AGENTS.md`; if a file is not where it says, ask.
- Writes: the app (`.pa.yaml` and `App.Formulas`), and the build handover from [templates/build-handover.md](templates/build-handover.md), to `docs/build-handover.md` unless `AGENTS.md` names another path. The next phase (test) reads that file and nothing else from this one.

## Steps

Do them in order. Each step ends with its check; do not start the next until it holds.

### 1. Read the design → verify: every value you will need is known or asked for
1. Read `AGENTS.md`: placeholders (`{{PUBLISHER}}`, `{{PREFIX}}`, `{{ORG}}`, `{{APP}}`), layout (Phone or Tablet → `fxDesignScale`), and the *Design* table.
2. Read the design system it points to (palette, radius scale and mapping, header and navigation, cards, the look of Splash and NonAuthorized) and the handover files (screen list, per-screen controls, data, roles).
3. A blank *Design* entry means not decided: ask before building. A blank placeholder is asked for only when a step needs it.
4. List the screens to build: `scr_Splash`, `scr_NonAuthorized`, `scr_Home`, `scr_Maintenance` only if *Design* says yes, then the screens in the control spec. Add no screen the design does not have.

### 2. Check the dependencies → verify: each one is "exists" or "placeholder, listed"
1. List what the app reads: tables (config, errors, the design's data), flows (roles flow and any in the control spec), roles, images (logo, no-access image), the component library when *Design* says yes. The standard set is in `pp-canvas` → `references/app-formulas.md` (*What App.Formulas depends on*).
2. Check each with Microsoft's canvas tools (`list_data_sources`, `get_data_source_schema`, `list_apis`, `list_controls`). Never assume it exists.
3. Ask the user about every missing one. If the user cannot supply it now, keep the app compiling with the `// TODO:` placeholder patterns in `app-formulas.md`; for anything it has no pattern for, a `// TODO:` that names what is missing. Keep a running list of placeholders: it goes in your reply and in the handover.
4. A missing component library: ask the user to import it in Studio. Only if they say it is unavailable, use the stand-in rule in `pp-canvas` (*Working with Microsoft's canvas tooling*).

### 3. Set up the app → verify: `compile_canvas` clean
1. Display settings: ask the user to set Settings → Display → App layout to **Responsive** and wait for their confirmation (`app-formulas.md`; you cannot set it).
2. `App.Formulas` and `App.pa.yaml` from the `pp-canvas` templates (`templates/App.Formulas.fx`, `templates/App.pa.yaml`): only the entries this app uses (`app-formulas.md`, *Load only what the app uses*).
3. `fxTheme` from the project's palette, only the colours the design uses (`pp-canvas-components` → `references/theme.md`). Never copy palette values from a template or another project.
4. `scr_Splash` then `scr_NonAuthorized` from their templates; their look from the design, their method unchanged. Delete the default `Screen1`; the start screen is `scr_Splash`.
5. Write the YAML from our templates; use Microsoft's tools to describe controls (`describe_control`) and compile. Do not run Microsoft's staged CREATE agents for this step.
6. Compile. Fix until clean.

### 4. Build the screens from the design → verify: each screen compiles before the next starts
For each screen in the list from step 1, one at a time:
1. Start from `pp-canvas` → `templates/screen-skeleton.pa.yaml`; follow `pp-canvas` for naming, errors, layout and responsive, `pp-canvas-components` for components (library or the project's own, per *Design*) and `pp-canvas-visuals` for charts, icons and graphics.
2. Look and structure come from the design: header, navigation, cards, status colours. Where the design is silent: the stated default, or ask. No colour or size literals; tokens only.
3. If you use Microsoft's builder agents for a feature screen, put our decisions in the brief (`pp-canvas` → *Working with Microsoft's canvas tooling*), and correct what comes back to our standards.
4. Compile. Fix until clean, then the next screen.

### 5. Verify → verify: every check below is run, or recorded "not run" with the reason
A clean compile is not a pass: layout and rendering defects compile.
1. `compile_canvas` on the whole app: clean.
2. The app checker: fix every result, except the ones our standards accept (`pp-canvas` → `references/app-formulas.md`, `CollectingReadOnlyTable`). Record each accepted result.
3. The accessibility checker (`get_accessibility_errors`): fix every result, except the decorative-control results `pp-canvas-visuals` accepts (its *Where we differ* table). Record each accepted result.
4. Ask the user to save in Studio and to confirm Settings → Display → App layout is **Responsive** (a clean compile is neither), then sync again.
5. Screenshots of **every screen** in Preview with the Playwright MCP at Phone and Tablet size, each in portrait and landscape (four per screen). Open every modal after scrolling, close it every way it allows, and show the empty and the filled state of anything that has data. Look at the images: broken layout, clipped text, horizontal scroll, a landscape layout that differs from portrait.
6. Blank inputs: search the YAML for `: =` with nothing after it. Each hit is blank, not defaulted; fix it or note why blank is safe.
7. Measure content-sized heights twice a few seconds apart; a height that keeps changing is a circular layout (`pp-canvas` → `references/screens-and-layout.md`).
8. If Studio shows another editor in control, do not take control without asking; record what stayed unchecked.
9. A failure: fix it and repeat the failed check and the ones before it. Never report a check as passed that you did not run.

If the canvas tools, Studio or the Playwright MCP are not available (for example a cloud session), write the files, run what you can, and record every other check as **not run** in the handover. Say it in your reply.

### 6. Write the handover → verify: the file exists and matches what you will say in the reply
Fill [templates/build-handover.md](templates/build-handover.md): what was built (screens, `App.Formulas` sections, components), placeholders left, checker results (including accepted results and checks not run), screenshot file names, decisions you made that the design did not state, and open questions.

Your reply: where the files and the handover are, the placeholder list, and what the user must still do (set display settings, save, import the library, supply missing items).

## Where to read more
| When you are… | Read |
|---|---|
| Setting up `App.Formulas`, config, roles, display settings | `pp-canvas` → `references/app-formulas.md` |
| Writing a screen, splash, modal, navigation | `pp-canvas` → `references/screens-and-layout.md` |
| Checking a layout on phone and tablet | `pp-canvas` → `references/responsive.md` (*Checking it*) |
| Building the theme from the palette | `pp-canvas-components` → `references/theme.md` |
| Putting a library or app component on a screen | `pp-canvas-components` → `references/library-catalog.md` |
| Drawing a chart, icon or generated graphic | `pp-canvas-visuals` |
