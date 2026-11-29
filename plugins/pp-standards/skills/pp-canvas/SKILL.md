---
name: pp-canvas
description: Our team standards for Power Apps canvas apps - naming, App.Formulas (fxAppDefaults, fxConfig, fxTheme), error handling and logging, screens, splash bootstrap and responsive layout. Use whenever creating, editing, designing or reviewing a canvas app, its screens, controls, formulas or .pa.yaml files, alongside Microsoft's canvas-apps skills.
---

# Canvas app standards (our team)

Microsoft's canvas-apps skills decide **what is possible and how to author it**: controls, properties, compiling. This skill decides **how our team builds it**: names, where values come from, how errors are handled, how screens are structured. Apply both. **If Microsoft's skill and ours disagree, ours wins** — the known differences are listed at the end.

If this skill has no rule for a topic (offline, for example), say that our team has no standard for it and follow Microsoft's canvas-apps skill and Microsoft Learn. Never invent a team rule.

For components and theme tokens also use `pp-canvas-components`. For charts, SVG icons and generated graphics also use `pp-canvas-visuals`.

When editing an existing app, keep its existing names and patterns unless asked to change them; apply these standards to everything you add.

## Standing rules

1. **An app is thin; its configuration is thick.** Text, limits and formats come from `fxAppDefaults`; business settings from `fxConfig`; colours, spacing and type from `fxTheme`.
2. **One home per fact.** If a value appears in two places, make it a named formula.
3. **Every failure is recorded** in the error log table, and the user is told.
4. **One screen set for every device.** Responsive by default.
5. **Follow the project's design.** The look (palette, radius scale, header and navigation, cards, the look of Splash and NonAuthorized) comes from the project's design system, named in the project `AGENTS.md` → *Design*. Use the team component library only when the project uses it; then reuse it before building a control from scratch.

## Every project includes

These standards say how we build, never one project's look. Every app has:
- `scr_Splash` (the start-up bootstrap) and `scr_NonAuthorized` (reads no data source); `scr_Maintenance` only when the project has it (*Design* in `AGENTS.md`).
- `App.Formulas` set up: `fxAppDefaults`, `fxConfig`, `fxTheme` built from the project's palette, roles and role flags, the responsive formulas, `fxEnum`; `App.OnError` writing to the error log table.
- Our naming, error handling, auto-layout containers, hidden controls on every data screen, and accessible labels.

Where a rule needs a value the design doesn't give: use the stated **default**, or ask. A labelled placeholder is only for a throwaway prototype. Ask for an unfilled placeholder (`{{PUBLISHER}}`, `{{PREFIX}}`) only when a step needs it; ask about a blank *Design* entry (for example Status colours) before building what uses it. In the templates, `# DESIGN:` / `// DESIGN:` lines are the project's look; unmarked lines are method.

## Must-follow rules

### YAML
- In `.pa.yaml`, write any formula containing `: ` (records, `//` comments) as a `|-` block, or the file does not parse.
- Studio drops YAML `#` comments; a note that must stay with the app goes in the formula as a `//` comment.

### Naming — [references/naming.md](references/naming.md)
- Screens `scr_PascalCase`. Each screen has an abbreviation: one-word screens initial + `S` (`HS`), multi-word screens initials (`RD`); never equal to a type prefix.
- Screen controls `<Abbr>_<type>_<PascalName>` (`RD_btn_Submit`); controls inside components `<type>_<ComponentStem><Part>` (`lbl_DataTileHeader`), because control names are unique across the whole app.
- Canonical type prefixes: `conv` `conh` `con` `lbl` `btn` `ico` `img` `htm` `shp` `galv` `galh` `galf` `txt` `dd` `cbo` `dtp` `chk` `tgl` `rdo` `sld` `tmr` `frm` `cmp`.
- No default names (`Text1`, `Container2`).
- Variables `gbl` / `ctx` / `col` + PascalCase; inside a component `var`; `With`/`As` names `tmp` (chart and SVG geometry: short commented names).
- Named formulas `fx`, functions `fn` with a declared return type, parameters `scp`, types `type`.
- Components `cmp_PascalCase`.

### App.Formulas and app setup — [references/app-formulas.md](references/app-formulas.md)
- **MUST** No `App.OnStart`. Use named formulas, functions and the splash screen.
- The `App.Formulas` template and reference are a menu: load only what this app uses, and add entries as features need them.
- Before setting up an app, check its dependencies exist with Microsoft's canvas tools and ask the user for missing ones (`pp-build-canvas` has the full procedure). A dependency that does not exist yet (config table and columns, roles flow, Errors table, logo) is a `// TODO:` placeholder that keeps the app compiling, listed in your reply.
- **MUST** User-facing text, formats, timeouts and layout constants come from `fxAppDefaults`.
- Business settings come from `fxConfig` (the config table row for this environment).
- `fxUser` by Entra object ID; one `fxIsUser<Role>` flag per role; screens test flags.
- Compared values are `fxEnum` members; patterns live in `fxRegex`; the menu is `fxMenuItems`.
- `App.Formulas` in banner sections, in the standard order.
- Start screen `scr_Splash`.
- **MUST** You cannot set the display settings (YAML and the canvas tools have no way to): before building responsive screens, ask the user to set Settings → Display → App layout to **Responsive** (scale to fit, lock aspect ratio and lock orientation off) and wait for their confirmation.

### Error handling — [references/error-handling.md](references/error-handling.md)
- **MUST** `App.OnError` logs every error to `{{APP}}_Errors` and notifies the user.
- **MUST** `Notify` text and timeout come from `fxAppDefaults`.
- `App.OnError` writes all errors in one `Collect`, wrapped in `IfError` so a failed log notifies.
- Wrap every `Patch`/`Remove` in `IfError`: the error branch logs the `Errors()` rows through `fnPatchErrorFromErrorsObject` and notifies; the success branch notifies success.
- Saves are `fnSave<Thing>(…): Boolean`, `true` on success; the screen clears input and the dirty flag only on `true`.
- Log through `fnPatchError` / `fnPatchErrorFromErrorsObject`: `fnPatchError` returns `true` when the log was written, and its caller notifies when it returns `false`; `fnPatchErrorFromErrorsObject` writes every row in one `Collect` and notifies if the write failed.
- Flow calls: check the returned `error_message`; log on failure.
- Sample data (no table yet): seed it in a named formula, load it once into a collection, and save to that collection with the same `IfError` idiom.
- Submit builds the record from the inputs once, validates it with `fnValidate<Thing>` into `ctxValidationErrors` (Keys are `fxEnum.<Thing>Fields` members), and the save (from the confirmation modal's Confirm, when the design asks for a confirmation) uses that same record; save only when `IsEmpty(Filter(ctxValidationErrors, IsError))`.

### Screens and layout — [references/screens-and-layout.md](references/screens-and-layout.md)
- **MUST** Every app has `scr_Splash` and `scr_NonAuthorized`, and a landing screen (`scr_Home`); `scr_Maintenance` only when the project has it; `scr_FAQ` and other screens only when asked or in the design. Their look comes from the project's design.
- **MUST** `scr_NonAuthorized` reads no data source (the user has no access): its wording is in `fxAppDefaults.Strings`, never a config table, and its image comes from Media.
- The splash runs a hidden `SS_btn_Initialize`: roles load first; then routing checks maintenance (when the project has it) before roles: maintenance → home (has a role) → non-authorized.
- **MUST** A failed roles call never routes to `scr_NonAuthorized`: log it, stay on the splash, show the error with Retry.
- **MUST** A persona switch for testing shows only when a test-environment config flag is on, changes only the app's role flags, and is logged.
- The screen's `OnHidden` resets its modal flags.
- Screens load through hidden `<Abbr>_btn_Initialize` / `<Abbr>_btn_RefreshData` buttons. Initialize resets every input, so the next record never shows old edits.
- An edit form is inputs inside a card container, with `fnValidate<Thing>` / `fnSave<Thing>`, not the `Form` control.
- Auto-layout containers only; `X`/`Y` only on full-screen overlays (a `con_` manual container or the loading spinner) placed as the last screen children.
- A container whose `Height` is computed from its children never stretches them on the cross axis; it uses `Start` or `Center`.
- Modals: `ctxShow<Name>Modal` + `ctx<Name>ModalDetails`; the confirmation modal is `ctxShowConfirmationModal` + `ctxConfirmationModalDetails = {ModalTitle, ModalBody, Buttons}`; loading: `ctxShowLoading` on every path.
- The modal instance is sized from its wrapper by name (`Width: =<Abbr>_con_<Name>Modal.Width`), never `Parent.Width`.
- Confirmations use an in-app themed modal (the library `cmp_Modal` when the project uses the library, otherwise the project's own modal), never `Confirm()`.
- Unsaved work: every input's `OnChange` sets `ctxIsDirty: true`; Back, Cancel and the app navigation set `ctxLeaveTarget`, then run `If(ctxIsDirty, Select(<Abbr>_btn_NavigateDirty), Select(<Abbr>_btn_Leave))`; `<Abbr>_btn_Leave` navigates to `ctxLeaveTarget` (Initialize sets its default); the modal offers Stay / Leave.
- Navigation that moves with the breakpoint (for example a bottom bar on phone, a side rail on tablet) is one navigation component with two instances, toggled by `fxIsMobileLayout`.
- A tappable gallery row is a transparent button, the last child of the template, sized to the template, whose `Text` is the row's accessible name.

### Responsive — [references/responsive.md](references/responsive.md)
- Set `fxDesignScale` to the layout the app was created with: `1` Tablet, `2` Phone (from the project's `AGENTS.md`).
- Breakpoints live once in `fxEnum.ScreenBreakPoints` (values from the design; default SM 540, MD 1124), × `fxDesignScale`; `fxTheme` sizes, spacing and radius and every pixel value in `fxAppDefaults.Layout` are Tablet-layout base values × `fxDesignScale`; `fxAppScreenSize` and `fxIsMobileLayout` are named formulas.
- **MUST** One screen per purpose, never a separate mobile screen.
- **MUST** Release every desktop `LayoutMinWidth` on phone, including the default minimums of containers and modern controls.
- A component instance in an auto-layout container sets `LayoutMinWidth: =0` and `LayoutMinHeight: =0` (its default minimum is 640 × 640).
- Branch at the property that differs (`If(fxIsMobileLayout, …)`), as high in the tree as possible.
- No bare numbers in size and position formulas: write the value they depend on (`Parent.Width - cmp_DataTile.Width`, `fxAppDefaults.Layout.<Name>`), never `Parent.Width - 312`.

## When you are… read…

| When you are… | Read |
|---|---|
| Naming anything | [references/naming.md](references/naming.md) |
| Setting up a new app, or adding config, roles, enums, menu items, functions | [references/app-formulas.md](references/app-formulas.md) |
| Writing a save, delete, flow call, `Notify`, validation or `OnError` | [references/error-handling.md](references/error-handling.md) |
| Adding a screen, the splash, a modal, a loading state or navigation | [references/screens-and-layout.md](references/screens-and-layout.md) |
| Making anything work on phone or tablet | [references/responsive.md](references/responsive.md) |

## Starter templates

Copy these when creating something new, then fill the `// TODO:` lines and replace the placeholders. `Control:` values here are placeholders; copy each from `describe_control` (Microsoft's `canvas-app` skill).

| Creating… | Start from |
|---|---|
| A new app's `App.Formulas` (all sections, an example `fxTheme` to fill from the project's palette, logging and colour functions) | [templates/App.Formulas.fx](templates/App.Formulas.fx) |
| App properties and `OnError` | [templates/App.pa.yaml](templates/App.pa.yaml) |
| The splash screen | [templates/scr_Splash.pa.yaml](templates/scr_Splash.pa.yaml) |
| The no-access screen (no data reads) | [templates/scr_NonAuthorized.pa.yaml](templates/scr_NonAuthorized.pa.yaml) |
| A feature screen (hidden init buttons, content container, loading and modal overlays; header and navigation per the project's design) | [templates/screen-skeleton.pa.yaml](templates/screen-skeleton.pa.yaml) |
| A component | `pp-canvas-components` → `templates/cmp_Component.pa.yaml` |

## Working with Microsoft's canvas tooling

A standards setup (a new app, `App.Formulas`, the required screens) writes the YAML from our templates, and uses Microsoft's tools to describe controls (`describe_control`) and compile (`compile_canvas`). Microsoft's staged CREATE agents are used only for new feature screens, and only when wanted. Delete the default `Screen1`; the app starts at `scr_Splash`.

Put our decisions into the brief you give Microsoft's canvas-app skill or its builder agents: container structure, names with our prefixes (`RD_btn_`, `RD_lbl_` …), `fxTheme` tokens, `fxAppDefaults` strings, the `IfError` save idiom, `fxIsMobileLayout`, the project's components to use, and that every confirmation is an in-app modal, not `Confirm()`. State the project's screen structure from its design explicitly. Always: the modal `con_` containers and the loading spinner are screen-level siblings after the root. If the design has fixed chrome (a header that stays), one content container owns the scroll. Output that comes back with default names, literal colours or an unchecked `Patch` is corrected to these standards.

In a project that uses the team component library, before placing **any** button, input, header, modal or spinner, check `pp-canvas-components` → `references/library-catalog.md`. A project with its own design builds these to that design. Inputs are `cmp_TextInput`, `cmp_Dropdown` and `cmp_Datepicker`, with `Label`, `IsMandatory` and `ErrorMessage: =LookUp(ctxValidationErrors, Key = fxEnum.<Thing>Fields.<Field> && IsError).ErrorMessage`. Then confirm with Microsoft's canvas tools (`list_controls`, `describe_control`) that the components are in the app, and take the library's unique name from there. If they are missing, ask the user to import the component library in Studio. Only if the user says it is unavailable, build with standard controls: put a `// TODO: replace with library cmp_<Name>` comment in a formula of each stand-in, give each a width budget (`Width: =If(fxIsMobileLayout, Parent.Width, <fxAppDefaults.Layout value>)`, Microsoft's `QACHK-ACTION-LABEL-FIT`), and list the stand-ins in your reply.

## Where we differ from Microsoft's canvas-app skill

| Microsoft's canvas-apps skill says | Our rule |
|---|---|
| New controls: type abbreviation + screen prefix with no separators, e.g. `btnDetailBack` (`agents/canvas-screen-builder.md`) | `<Abbr>_<type>_<PascalName>`, e.g. `RD_btn_Back` |
| Reuse `Screen1` as the landing screen (`references/CreateNavigationState.md`) | Screens are `scr_PascalCase`; the app starts at `scr_Splash` |
| Seed shared state and data in `App.OnStart` (`references/PlanIndexEdit.md`, `references/CreateMutations.md`) | No `App.OnStart`; named formulas, functions and the splash initialise button |
| Never `Navigate` from the start screen's `OnVisible` (`references/PowerFxGuide.md`) | We comply: the splash `OnVisible` only calls `Select(SS_btn_Initialize)`, and the `Navigate` runs in that button |
| Examples name variables `var…` / `loc…`, and named formulas, functions and parameters without a prefix (`MaxItems`, `GetStatusColor(status: Text)`) (`references/PowerFxGuide.md`) | `gbl…` / `ctx…` on screens and the app (`var…` only inside a component); named formulas `fx`, functions `fn`, parameters `scp`; rename what the tooling emits |
| Breakpoints written in each layout property as literal widths (`Parent.Width < 640`, grid `App.Width < 640` / `< 1024`), and don't rely on `App.Width` alone to switch to a narrow layout (`references/GridLayoutGuide.md`, `references/LayoutGuide.md` "Keep responsive layout out of state", `references/LayoutPolicies.md` HorizontalReflow) | Scale to fit is always off (`app-formulas.md`), so `App.Width` follows the window; branch on `fxIsMobileLayout` / `fxEnum.ScreenBreakPoints` (the project's values × `fxDesignScale`), never on literal widths |
| Derive validation messages and submit availability declaratively from current inputs, with one submit-attempted flag and no stored validity state (`references/PowerFxGuide.md`) | A typed `fnValidate<Thing>` fills `ctxValidationErrors` on Submit; each field shows its message from it by `Key` |
| Use `Notify` only as supplemental feedback; bind an in-screen receipt to the captured record (`references/PowerFxGuide.md`) | The success `Notify` from the save idiom is the save confirmation; no in-screen receipt |
| One responsive root container is the sole top-level visible child, and the root scrolls unless a fixed-chrome shell is chosen; overlays go inside the root unless the brief requires screen-level ones (`references/LayoutPolicies.md` ResponsiveRoot, NestedVisibleChildren; `references/CreateBuilderCore.md`; `references/QAChecks.md` `QACHK-ROOT-CONTAINMENT`, `QACHK-ROOT-NOT-SCROLLABLE`) | The modal `con_` containers and the loading spinner are screen-level siblings after the root `<Abbr>_conv_Screen` (with the hidden `<Abbr>_conv_HiddenControls` before it). Root scrolling follows the project's design; with fixed chrome, one content container owns the scroll. State this in every brief to Microsoft's builders |
| Confirm with the platform `Confirm()` function; don't build an overlay merely to obtain a dialog (`references/PowerFxGuide.md` "Platform confirmation with Confirm", `references/CreateMutations.md`) | Confirmations, including unsaved changes, use an in-app modal (the library `cmp_Modal` or the project's own; `ctxShowConfirmationModal` + `ctxConfirmationModalDetails`) so dialogs share the theme and button styles; never `Confirm()` (preview in canvas apps) |
| Commit to a palette with `Color.*` constants or `RGBA()` values; headers at 24–32 (`references/DesignGuide.md` Typography, Color & Visual Theme) | Colours and type sizes come only from `fxTheme` tokens; no colour literal or literal font size in a screen |
| `AlignInContainer.Stretch` is the default fix for every auto-layout child (`references/QAChecks.md` Check 7b) | Except in a container whose `Height` is computed from its children: those children use `Start` or `Center`, because stretching them makes the height feed itself (`screens-and-layout.md`, *Containers, not coordinates*) |
