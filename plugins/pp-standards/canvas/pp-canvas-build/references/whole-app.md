# Building a whole app

The order of work for building a canvas app from its design. Do the steps in order; each ends with its check, and the next starts only when it holds. Inputs and outputs are in `SKILL.md` (*4.1 A whole app*).

## Contents
- 1. Read the design
- 2. Check the dependencies
- 3. Set up the app
- 4. Build the screens
- 5. Verify
- 6. Write the handover

## 1. Read the design → verify: every value you will need is known or asked for
0. Sync the app (`tools.md`). If it already has screens other than the default `Screen1`, list them and ask whether to build around them or replace them; never overwrite them unasked (Microsoft's `skills/canvas-app/SKILL.md` says the same).
1. Read `AGENTS.md`: placeholders (`{{PUBLISHER}}`, `{{PREFIX}}`, `{{ORG}}`, `{{APP}}`), layout, and the *Design* table. Say what the layout sets: `fxDesignScale` is `1` for Tablet, `2` for Phone (`pp-canvas` → `references/responsive.md`).
2. Read the design system it points to (palette, radius scale and mapping, header and navigation, cards, the look of Splash and NonAuthorized) and the input you were given (screen list, per-screen controls, data, roles).
3. A blank *Design* entry means not decided: ask before building. Exception: a blank Breakpoints entry means the default breakpoints (540 / 1124); don't ask. A blank placeholder is asked for only when a step needs it: building the app needs `{{ORG}}` and `{{APP}}` (flow and table names); `{{PUBLISHER}}` and `{{PREFIX}}` are not needed to build the app (the tables' names come from the data sources), so don't ask for them up front.
4. List the screens to build: the standard set for this project's patterns (`pp-canvas` → `references/screens-and-layout.md`, *The standard screen set*, read against the *Design* table), then the screens in the input. Add no screen the design does not have, and no pattern it doesn't ask for (`pp-canvas` → *When the project has…*; the persona switch only when the requirements ask).

## 2. Check the dependencies → verify: each one is "exists" or "placeholder, listed"
1. List what the app reads: tables (config with Key and its patterns' columns, errors, the design's data), flows (the roles flow with Security roles, and any in the input), roles (with Security roles), images (logo; the no-access image with Security roles), the component library when *Design* says yes. The standard set is in `pp-canvas` → `references/app-formulas.md` (*What App.Formulas depends on*).
2. Check each with Microsoft's canvas tools (`list_data_sources`, `get_data_source_schema`, `list_apis`, `list_controls`). Never assume it exists.
3. Ask the user about every missing one; data sources and flows are added by the user in Studio (`${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md`). The `Users` table always exists in Dataverse and has no placeholder: if it is not in the app yet, ask the user to add it as a data source (step 3 waits for it). Any other whole table or the roles flow missing: use the placeholder recipes in `pp-canvas` → `references/app-formulas.md`. If the user cannot supply it now, keep the app compiling with the `// TODO:` placeholder patterns in `app-formulas.md`; for anything it has no pattern for, a `// TODO:` that names what is missing. Keep a running list of placeholders: it goes in your reply and in the handover.
4. A missing component library: ask the user to import it in Studio. Only if they say it is unavailable, use the stand-in rule in `tools.md` (*The team component library*).

## 3. Set up the app → verify: `compile_canvas` clean
1. The *Before you build* checklist in `SKILL.md`, at least Responsive and modern controls and themes, and `Users` added as a data source (step 2); wait for the user's confirmation.
2. `App.Formulas` and `App.pa.yaml` from the `pp-canvas` templates (`templates/App.Formulas.fx`, `templates/App.pa.yaml`): only the entries this app uses (`app-formulas.md`, *Load only what the app uses*).
3. `fxTheme` from the design handover's *Theme* table when the project has one, else from the project's palette; only the colours the design uses (`pp-canvas-components` → `references/theme.md`). Never copy palette values from a template or another project.
4. `scr_Splash` (and `scr_NonAuthorized` with Security roles) from their templates; their look from the design, their method unchanged. Delete the template lines marked `// ONLY WHEN:` for a pattern the project doesn't have. Delete the default `Screen1`; the start screen is `scr_Splash`.
5. Write the YAML from our templates; use Microsoft's tools to describe controls (`describe_control`) and compile. Do not run Microsoft's staged CREATE agents for this step (`tools.md`).
6. Compile. Fix until clean.

## 4. Build the screens → verify: each screen compiles before the next starts
For each screen in the list from step 1, one at a time, follow `SKILL.md` → *4.2 A screen*:
1. Start from `pp-canvas` → `templates/screen-skeleton.pa.yaml`; follow `pp-canvas` for naming, errors, layout and responsive, `pp-canvas-components` for components (library or the project's own, per *Design*), `pp-canvas-visuals` for charts, icons and graphics, and `practices.md` for data work.
2. Look and structure come from the design: header, navigation, cards, status colours. Where the design is silent: the stated default, or ask. No colour or size literals; tokens only.
3. If you use Microsoft's builder agents for a feature screen, brief them as `tools.md` says, and correct what comes back to our standards.
4. Compile. Fix until clean, then the next screen.

## 5. Verify → verify: every check below is run, or recorded "not run" with the reason
A clean compile is not a pass: layout and rendering defects compile.
1. `compile_canvas` on the whole app: clean.
2. The app checker (`get_appchecker_errors`): fix every result, except the ones `SKILL.md` → *5. Check and report* lists as accepted. Record each accepted result.
3. The accessibility checker (`get_accessibility_errors`): fix every result, except the ones `SKILL.md` → *5. Check and report* lists as accepted. Record each accepted result.
4. Ask the user to save in Studio and to confirm Settings → Display → App layout is **Responsive** (a clean compile is neither), then sync again.
5. Screenshots of **every screen** in Preview with the Playwright MCP at Phone and Tablet size, each in portrait and landscape (four per screen). Open every modal after scrolling, close it every way it allows, and show the empty and the filled state of anything that has data. Look at the images: broken layout, clipped text, horizontal scroll, a landscape layout that differs from portrait.
6. Blank inputs: search the YAML for `: =` with nothing after it. Each hit is blank, not defaulted; fix it or note why blank is safe.
7. Measure content-sized heights twice a few seconds apart; a height that keeps changing is a circular layout (`pp-canvas` → `references/screens-and-layout.md`).
8. If Studio shows another editor in control, do not take control without asking; record what stayed unchecked.
9. A failure: fix it and repeat the failed check and the ones before it. After the last fix, `compile_canvas` once more. Never report a check as passed that you did not run.

If the canvas tools, Studio or the Playwright MCP are not available (for example a cloud session), write the files, run what you can, and record every other check as **not run** in the handover. Say it in your reply.

## 6. Write the handover → verify: the file exists and matches what you will say in the reply
Fill [../templates/build-handover.md](../templates/build-handover.md): what was built (screens, `App.Formulas` sections, components), placeholders left, checker results (including accepted results and checks not run), screenshot file names, decisions you made that the design did not state, and open questions.

Your reply: where the files and the handover are, the placeholder list, and what the user must still do (display settings, save, import the library, supply missing items).
