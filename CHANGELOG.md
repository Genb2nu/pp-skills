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
- Decisions 0001–0006 (0004: skill size, granularity and rule format; 0005: generic theme token names; 0006: old material is a lead, not a source).
- Components: a status shown in several places maps to its colours once (`fxStatusStyles` in `App.Formulas`); a project-specific status ramp stays in the project, never in the library defaults; badges are a pill container coloured from the status ramps, not `ModernBadge` `ThemeColor`; contract components accept a partial `ComponentStyle`; modal examples guard the save, clear `ctxIsDirty` and handle Leave.
