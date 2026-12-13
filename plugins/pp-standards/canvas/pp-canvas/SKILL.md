---
name: pp-canvas
description: Our team standards for Power Apps canvas apps - naming, App.Formulas (fxAppDefaults, fxConfig, fxTheme), error handling and logging, screens, splash bootstrap and responsive layout. Use whenever creating, editing, designing or reviewing a canvas app, its screens, controls, formulas or .pa.yaml files, alongside Microsoft's canvas-apps skills.
---

# Canvas app standards (our team)

Microsoft's canvas-apps skills decide **what is possible and how to author it**: controls, properties, compiling. This skill decides **how our team builds it**: names, where values come from, how errors are handled, how screens are structured. Apply both. **If Microsoft's skill and ours disagree, ours wins** — the known differences are listed at the end.

If this skill has no rule for a topic (offline, for example), say that our team has no standard for it and follow Microsoft's canvas-apps skill and Microsoft Learn. Never invent a team rule.

For components and theme tokens also use `pp-canvas-components`. For charts, SVG icons and generated graphics also use `pp-canvas-visuals`.

When editing an existing app, keep its existing names and patterns unless asked to change them; apply these standards to everything you add. If the project has `docs/project-conventions.md` (an adopted project), read it first: where it differs from this skill, the project's way wins, also for what you add; this skill fills only what it doesn't cover.

## Standing rules

1. **An app is thin; its configuration is thick.** Text, limits and formats come from `fxAppDefaults`; business settings from `fxConfig`; colours, spacing and type from `fxTheme`.
2. **One home per fact.** If a value appears in two places, make it a named formula.
3. **Every failure is recorded** in the error log table, and the user is told.
4. **One screen set for every device.** Responsive by default.
5. **Follow the project's design.** The look (palette, radius scale, header and navigation, cards, the look of Splash and NonAuthorized) comes from the project's design system, named in the project `AGENTS.md` → *Design*. Use the team component library only when the project uses it; then reuse it before building a control from scratch.

## Every app has

These standards say how we build, never one project's look. Every app has (the baseline):
- `scr_Splash` as the start screen (start-up work runs there, never in `App.OnStart`) and a landing screen (`scr_Home`).
- `App.Formulas` set up: `fxAppDefaults`, `fxConfig`, `fxTheme` built from the project's palette, the responsive formulas, `fxEnum`; `App.OnError` writing to the error log table.
- Our naming, error handling, auto-layout containers and accessible labels.

## When the project has…

Patterns: recorded so nobody reinvents them, built **only** when the project's design or requirements ask. Never add one the project doesn't have.

| Pattern | Only when | What it adds |
|---|---|---|
| Security roles | `AGENTS.md` → *Design* → Security roles: yes (blank: ask) | `fxAppDefaults.Roles`, the roles flow call in the splash, `fxIsUser<Role>` flags, `scr_NonAuthorized` (*Screens and layout*) |
| Maintenance | *Design* → Maintenance screen: yes | `scr_Maintenance`, `fxConfig.'Maintenance Mode'`, the maintenance route in the splash |
| Persona switch for testing | the requirements or the user ask for it (needs Security roles) | the switch on the landing screen, `fxConfig.'Environment is UAT'` |
| FAQ | asked for, or in the design | `scr_FAQ` and its menu row |

Where a rule needs a value the design doesn't give: use the stated **default**, or ask. A labelled placeholder is only for a throwaway prototype. Ask for an unfilled placeholder (`{{PUBLISHER}}`, `{{PREFIX}}`) only when a step needs it; ask about a blank *Design* entry (for example Status colours) before building what uses it. In the templates, `# DESIGN:` / `// DESIGN:` lines are the project's look; unmarked lines are method.

## Must-follow rules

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
- What `App.Formulas` reads (config table, roles flow, Errors table, logo) must exist; check it with Microsoft's canvas tools. A dependency that does not exist yet (config table and columns, roles flow, Errors table, logo) is a `// TODO:` placeholder that keeps the app compiling, listed in your reply.
- **MUST** User-facing text, formats, timeouts and layout constants come from `fxAppDefaults`.
- Business settings come from `fxConfig` (the config table row for this environment).
- `fxUser` by Entra object ID; with Security roles, one `fxIsUser<Role>` flag per role, and screens test flags.
- Compared values are `fxEnum` members; patterns live in `fxRegex`; the menu is `fxMenuItems`.
- `App.Formulas` in banner sections, in the standard order.
- Start screen `scr_Splash`.
- **MUST** Settings → Display → App layout is **Responsive**, with scale to fit, lock aspect ratio and lock orientation off.

### Error handling — [references/error-handling.md](references/error-handling.md)
- **MUST** `App.OnError` logs every error to `{{APP}}_Errors` and notifies the user.
- **MUST** `Notify` text and timeout come from `fxAppDefaults`.
- `App.OnError` writes all errors in one `Collect`, wrapped in `IfError` so a failed log notifies.
- Wrap every `Patch`/`Remove` in `IfError`: the error branch logs the `Errors()` rows through `fnPatchErrorFromErrorsObject` and notifies; the success branch notifies success.
- Saves are `fnSave<Thing>(…): Boolean`, `true` on success; the screen clears input and the dirty flag only on `true`.
- Log through `fnPatchError` / `fnPatchErrorFromErrorsObject`: `fnPatchError` returns `true` when the log was written, and its caller notifies when it returns `false`; `fnPatchErrorFromErrorsObject` writes every row in one `Collect` and notifies if the write failed.
- Flow calls: check the returned `error_message`; log on failure. Optional flow inputs go in one record keyed by the input's key (`{text_1: …}`), after the required ones.
- Sample data (no table yet): seed it in a named formula, load it once into a collection, and save to that collection with the same `IfError` idiom.
- Submit builds the record from the inputs once, validates it with `fnValidate<Thing>` into `ctxValidationErrors` (Keys are `fxEnum.<Thing>Fields` members), and the save (from the confirmation modal's Confirm, when the design asks for a confirmation) uses that same record; save only when `IsEmpty(Filter(ctxValidationErrors, IsError))`.

### Screens and layout — [references/screens-and-layout.md](references/screens-and-layout.md)
- **MUST** Every app has `scr_Splash` and a landing screen (`scr_Home`). `scr_NonAuthorized` comes with Security roles, `scr_Maintenance` with Maintenance, `scr_FAQ` and other screens only when asked or in the design. Their look comes from the project's design.
- **MUST** (Security roles) `scr_NonAuthorized` reads no data source (the user has no access): its wording is in `fxAppDefaults.Strings`, never a config table, and its image comes from Media.
- The splash runs a hidden `SS_btn_Initialize`. With Security roles, roles load first; then routing: maintenance (with Maintenance) → home (has a role) → non-authorized. With neither pattern it goes to home.
- **MUST** (Security roles) A failed roles call never routes to `scr_NonAuthorized`: log it, stay on the splash, show the error with Retry.
- **MUST** (Persona switch, only when the requirements ask for it) The switch shows only when `fxConfig.'Environment is UAT'` is on, changes only `colUserRoles` (so the `fxIsUser<Role>` flags follow; never the roles flow or Dataverse), and is logged; Retry on the splash or reopening the app restores the real roles.
- The screen's `OnHidden` resets its modal flags.
- An edit form is inputs inside a card container, with `fnValidate<Thing>` / `fnSave<Thing>`, not the `Form` control.
- Auto-layout containers only; `X`/`Y` only on full-screen overlays (a `con_` manual container or the loading spinner) and the controls inside them, placed as the last screen children, and on the direct children of a gallery template: one auto-layout row shell and the transparent row button, both at `X: 0`, `Y: 0` and sized to the template; everything else in the row goes inside the shell.
- A container whose `Height` is computed from its children never stretches them on the cross axis; it uses `Start` or `Center`.
- A card with a drop shadow or a border keeps room for it on every side: its direct parent pads all four sides by at least 8 (a zero-padding wrapper clips it too; padding further up doesn't help), and a card that is a component's root is inset inside the component. Check by zooming in at Phone size.
- Modals: `ctxShow<Name>Modal` + `ctx<Name>ModalDetails`; the confirmation modal is `ctxShowConfirmationModal` + `ctxConfirmationModalDetails = {ModalTitle, ModalBody, Buttons}`; loading: `ctxShowLoading` on every path; a spinner by default, or a skeleton (`templates/loading-skeleton.pa.yaml`) for screen content that takes longer than about a second: one image overlay on a solid screen background, so content the user scrolled never shows through.
- The modal instance is sized from its wrapper by name (`Width: =<Abbr>_con_<Name>Modal.Width`), never `Parent.Width`.
- Confirmations use an in-app themed modal (the library `cmp_Modal` when the project uses the library, otherwise the project's own modal), never `Confirm()`.
- Unsaved work: every input that edits the record sets `ctxIsDirty: true` in its `OnChange` (not search or filter inputs); Back, Cancel and the app navigation set `ctxLeaveTarget`, then run `If(ctxIsDirty, Select(<Abbr>_btn_NavigateDirty), Select(<Abbr>_btn_Leave))`; `<Abbr>_btn_Leave` navigates to `ctxLeaveTarget` (Initialize sets its default); the modal offers Stay / Leave.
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

### Dashboards and long lists — [references/dashboards-and-lists.md](references/dashboards-and-lists.md)
- **MUST** Never count or de-duplicate rows loaded into the app (`ForAll` over a table, `ClearCollect` from a table, a non-delegable query) when the table can pass the data row limit (2,000 at most): the extra rows are dropped silently, even when the `Filter` is delegated. Plain counts use `CountIf` on the server; rows that must be de-duplicated load one group at a time (batches of 20 parents with `in` when a group can pass the limit) into one `ClearCollect`; a flow only when that can't hold.
- **MUST** Tiles, charts and tables on one dashboard count the same records under the same filters; a chart that counts only part of them says so, or adds a bar for the rest.
- **MUST** Compute each percentage once in the data with the total its label names, and bind the label to that field.
- Free text is compared after `Upper(Trim())` (Power Fx `=` and `Distinct` on text are case-sensitive), with one shared function deciding what blank means.
- A dashboard refresh reloads every table its numbers read.
- A list that can outgrow the screen shows its scrollbar and its row count, and doesn't scroll inside another scroll.
- A dashboard that loads for more than a second shows the skeleton loading state (`templates/loading-skeleton.pa.yaml`) until every number is ready, then shows them together; the filters are disabled while it loads.

## When you are… read…

| When you are… | Read |
|---|---|
| Naming anything | [references/naming.md](references/naming.md) |
| Setting up a new app, or adding config, roles, enums, menu items, functions | [references/app-formulas.md](references/app-formulas.md) |
| Writing a save, delete, flow call, `Notify`, validation or `OnError` | [references/error-handling.md](references/error-handling.md) |
| Adding a screen, the splash, a modal, a loading state or navigation | [references/screens-and-layout.md](references/screens-and-layout.md) |
| Making anything work on phone or tablet | [references/responsive.md](references/responsive.md) |
| Building a dashboard (tiles, charts, percentages, filters, its loading skeleton) or a list that can grow long | [references/dashboards-and-lists.md](references/dashboards-and-lists.md) |

## Starter templates

Copy these when creating something new, then fill the `// TODO:` lines and replace the placeholders. `Control:` values here are placeholders; copy each from `describe_control` (Microsoft's `canvas-app` skill).

| Creating… | Start from |
|---|---|
| A new app's `App.Formulas` (all sections, an example `fxTheme` to fill from the project's palette, logging and colour functions) | [templates/App.Formulas.fx](templates/App.Formulas.fx) |
| App properties and `OnError` | [templates/App.pa.yaml](templates/App.pa.yaml) |
| The splash screen | [templates/scr_Splash.pa.yaml](templates/scr_Splash.pa.yaml) |
| The no-access screen (Security roles; no data reads) | [templates/scr_NonAuthorized.pa.yaml](templates/scr_NonAuthorized.pa.yaml) |
| The maintenance screen (Maintenance; no data reads) | [templates/scr_Maintenance.pa.yaml](templates/scr_Maintenance.pa.yaml) |
| A feature screen (hidden init buttons, content container, loading and modal overlays; header and navigation per the project's design) | [templates/screen-skeleton.pa.yaml](templates/screen-skeleton.pa.yaml) |
| A skeleton loading state (gray cards in the shape of the content while it loads) | [templates/loading-skeleton.pa.yaml](templates/loading-skeleton.pa.yaml) |
| A component | `pp-canvas-components` → `templates/cmp_Component.pa.yaml` |

## Where we differ from Microsoft's canvas-app skill

| Microsoft's canvas-apps skill says | Our rule |
|---|---|
| New controls: type abbreviation + screen prefix with no separators, e.g. `btnDetailBack` (`agents/canvas-screen-builder.md`) | `<Abbr>_<type>_<PascalName>`, e.g. `RD_btn_Back` |
| Reuse `Screen1` as the landing screen (`references/CreateNavigationState.md`) | Screens are `scr_PascalCase`; the app starts at `scr_Splash` |
| Seed shared state and data in `App.OnStart` (`references/PowerFxGuide.md` "Mock data collections", `references/PlanIndexEdit.md`) | No `App.OnStart`; named formulas, functions and the splash initialise button |
| Initialize shared data once, not on every screen visit; returning to a screen must not clear or reseed user data (`skills/canvas-app/SKILL.md` rule 7 Initialization, `references/CreateNavigationState.md`) | Each feature screen's `<Abbr>_btn_Initialize` runs on every visit: it resets the screen's inputs, dirty flag and validation and reloads its data through `<Abbr>_btn_RefreshData`, because the next record must never show the previous record's edits. Sample data in a collection still loads once (`fnCollect<Thing>` guards with `IsEmpty`) |
| Never `Navigate` from the start screen's `OnVisible` (`references/PowerFxGuide.md`) | We differ in form: the splash `OnVisible` only calls `Select(SS_btn_Initialize)`, and the routing `Navigate` runs in that hidden button, so it can be retried. Microsoft's concern (navigation coupled to the first paint) is accepted for the splash only |
| Examples name variables `var…` / `loc…`, and named formulas, functions and parameters without a prefix (`MaxItems`, `GetStatusColor(status: Text)`) (`references/PowerFxGuide.md`) | `gbl…` / `ctx…` on screens and the app (`var…` only inside a component); named formulas `fx`, functions `fn`, parameters `scp`; rename what the tooling emits |
| Breakpoints written in each layout property as literal widths (`Parent.Width < 640`, grid `App.Width < 640` / `< 1024`), and don't rely on `App.Width` alone to switch to a narrow layout (`references/GridLayoutGuide.md`, `references/LayoutGuide.md` "Keep responsive layout out of state", `references/LayoutPolicies.md` HorizontalReflow) | Scale to fit is always off (`app-formulas.md`), so `App.Width` follows the window; branch on `fxIsMobileLayout` / `fxEnum.ScreenBreakPoints` (the project's values × `fxDesignScale`), never on literal widths |
| Derive validation messages and submit availability declaratively from current inputs, with one submit-attempted flag and no stored validity state (`references/PowerFxGuide.md`) | A typed `fnValidate<Thing>` fills `ctxValidationErrors` on Submit; each field shows its message from it by `Key` |
| Use `Notify` only as supplemental feedback; bind an in-screen receipt to the captured record (`references/PowerFxGuide.md`) | The success `Notify` from the save idiom is the save confirmation; no in-screen receipt |
| One responsive root container is the sole top-level visible child, and the root scrolls unless a fixed-chrome shell is chosen; overlays go inside the root unless the brief requires screen-level ones (`references/LayoutPolicies.md` ResponsiveRoot, NestedVisibleChildren; `references/CreateBuilderCore.md`; `references/QAChecks.md` `QACHK-ROOT-CONTAINMENT`, `QACHK-ROOT-NOT-SCROLLABLE`) | The modal `con_` containers and the loading spinner are screen-level siblings after the root `<Abbr>_conv_Screen` (with the hidden `<Abbr>_conv_HiddenControls` before it, when the screen has one). Root scrolling follows the project's design; with fixed chrome, one content container owns the scroll. State this in every brief to Microsoft's builders |
| Confirm with the platform `Confirm()` function; don't build an overlay merely to obtain a dialog (`references/PowerFxGuide.md` "Platform confirmation with Confirm", `references/CreateMutations.md`) | Confirmations, including unsaved changes, use an in-app modal (the library `cmp_Modal` or the project's own; `ctxShowConfirmationModal` + `ctxConfirmationModalDetails`) so dialogs share the theme and button styles; never `Confirm()` (preview in canvas apps) |
| Commit to a palette with `Color.*` constants or `RGBA()` values; headers at 24–32 (`references/DesignGuide.md` Typography, Color & Visual Theme) | Colours and type sizes come only from `fxTheme` tokens; no colour literal or literal font size in a screen (`Color.Transparent` is allowed: it means no colour) |
| `AlignInContainer.Stretch` is the default fix for every auto-layout child (`references/QAChecks.md` Check 7b) | Except in a container whose `Height` is computed from its children: those children use `Start` or `Center`, because stretching them makes the height feed itself (`screens-and-layout.md`, *Containers, not coordinates*) |
