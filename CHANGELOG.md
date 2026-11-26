# Changelog

## 0.1.0 — unreleased

- Marketplace scaffold with `pp-standards` plugin.
- Canvas standards as three skills:
  - `pp-canvas` (core): naming, App.Formulas and app setup, error handling, screens and layout, responsive.
  - `pp-canvas-components`: component contract, library catalog, theme tokens.
  - `pp-canvas-visuals`: SVG icons, charts, progress bars, badges, HTML text techniques.
- Canvas starter templates: `App.Formulas.fx` (complete `fxTheme`), `App.pa.yaml`, `scr_Splash.pa.yaml`, `screen-skeleton.pa.yaml`, `cmp_Component.pa.yaml`.
- `pp-canvas-visuals/scripts/fluent_icon.py`: downloads a Fluent UI System Icon and prints it as an `fxSVG` member.
- Components stay sealed: everything comes in through parameters; "where the visual lives" guidance.
- Project template (`AGENTS.md` with standing rules, bridge map and placeholders; `CLAUDE.md`; `.claude/settings.json`) and blank plugin template.
- Splash: a failed or timed-out roles call logs, stays on the splash and offers Retry; it never routes to `scr_NonAuthorized`.
- Persona switch for testing: test environments only, app role flags only, logged.
- Screens reset their modal flags in `OnHidden`.
- Templates follow Microsoft's container rules: `DropShadow: =DropShadow.None` on layout containers, explicit `FillPortions` on splash children.
- CONTRIBUTING: the order for checking a rule before it goes in, removing rules, hook and review rules.
- `pp-canvas` fixes from the 2026-11-27 test: `fxDesignScale` (1 Tablet layout, 2 Phone layout) scales breakpoints (540 / 1124) and `fxTheme` sizes, spacing and radius; project `AGENTS.md` records the layout. Saves wrap `Patch` in `IfError` and return `Boolean`; `App.OnError` logs all errors in one `Collect`; `fnPatchError` callers notify a failed log. Skeleton gets `OnHidden`; `scr_FAQ` is optional; fallback-screen strings, config table columns and the roles-flow contract are defined; component-library check; "no rule → say so" line; three more "Where we differ" rows.
- `pp-canvas` fixes from the 2026-11-27 round-2 test: `fxDesignScale` also scales every pixel value in `fxAppDefaults.Layout` (Tablet-layout base values). `fnPatchErrorFromErrorsObject` writes all rows in one `Collect`. Submit builds the record from the inputs before validating and saving; validation Keys are `fxEnum.<Thing>Fields` members and Initialize clears `ctxValidationErrors`. Templates set `LayoutMinWidth`/`LayoutMinHeight` to 0 on every container and give the splash images accessible labels. Agents check the library catalog (including input components) before placing controls. YAML rules moved to Must-follow. `Control:` values are copied from `describe_control`. Component variables use `Set` only. Three "Where we differ" rows: screen structure, breakpoints from `App.Width`, colour and type from `fxTheme` only.
- `pp-canvas` fixes from the 2026-11-27 round-3 test: unsaved-work guard (inputs set `ctxIsDirty` in `OnChange`; Back and Cancel go through hidden `<Abbr>_btn_NavigateDirty` / `<Abbr>_btn_Leave`; the confirmation modal offers Stay / Leave via `fxEnum.ModalActions.Leave`). Confirmations are `cmp_Modal`, never `Confirm()` ("Where we differ" row and brief list). The save example creates from the validated record. Templates add `AccessibleLabel: =Self.Text` on text controls, explicit `FillPortions` on skeleton children and a `SubPageHeaderHeight` layout value. `App.Formulas` adds `Strings.ErrorMessages` and `Buttons.Save`/`Stay`/`Leave`. Responsive table covers children of a container whose direction switches. `ConfirmExit: true` and the `colUserRoles` app-checker warning are explained.
- Decisions 0001–0006 (0004: skill size, granularity and rule format; 0005: generic theme token names; 0006: old material is a lead, not a source).
- Components: a status shown in several places maps to its colours once (`fxStatusStyles` in `App.Formulas`); a project-specific status ramp stays in the project, never in the library defaults; badges are a pill container coloured from the status ramps, not `ModernBadge` `ThemeColor`; contract components accept a partial `ComponentStyle`; modal examples guard the save, clear `ctxIsDirty` and handle Leave.
