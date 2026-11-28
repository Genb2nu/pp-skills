# 0007 — The standards are method, not design

**Status:** agreed

**Decision:** the canvas standards describe **how we build** and **what every project includes**. They never fix one project's look. Each rule sits in one of three tiers:

| Tier | Meaning | Examples |
|---|---|---|
| **Every project includes** (MUST) | Plan and design capture these; build implements them | `scr_Splash` and `scr_NonAuthorized`; `App.Formulas` setup (`fxTheme`, `fxAppDefaults`, `App.OnError` + error log, responsive formulas, roles); naming; error handling; auto-layout containers; hidden controls on every data screen; accessibility |
| **Default** (the design may override) | Used when the project design is silent | breakpoints 540 / 1124; Fluent icons; standard sizes; border width 1; chart animation on |
| **From the project design** | Never stated as a rule; read from the project | colour names and values, radius scale and mapping, header and navigation, card style, the look of Splash and NonAuthorized, library yes/no, badge and stepper shapes |

Where a rule needs a value the design did not give: use the stated default, or ask. A labelled placeholder is only for a throwaway prototype.

Required screens:
- **Splash is required in every app.** Its bootstrap is method; its look comes from the project design.
- **NonAuthorized is required in every app.** It reads no data source, because the user has no access. Its wording is hard-coded in the app (`fxAppDefaults.Strings`, never a config table) and its image comes from Media, per the design.
- **Maintenance is per project.** If the project has it, the rules apply.

Theme: see decision 0005 (names from the project's palette, only the colours used, radius scale plus semantic mapping).

Confirmation before submit is per design; when there is one, it is an in-app modal, never `Confirm()`.

The project's `AGENTS.md` has a short *Design* section: it points to the project's design system and records only library yes/no, breakpoints if not the default, Maintenance yes/no, and optionally the status-to-colour mapping and the navigation per breakpoint (or leaves them to the design system; blank means ask). The palette, radius, header and cards are read from the design system itself, not retyped.

Templates mark every look line with `# DESIGN:` (YAML) or `// DESIGN:` (Power Fx); unmarked lines are method.

**Why:** the standards are used across many client projects, each with its own design system. A look written into the standards, and above all into the templates the AI copies from, becomes every app's look. Splitting method from design keeps one standard for every project and leaves each project's look to its design.

**Consequence:** the phase plugins (plan, design) will capture the "every project includes" items and the design inputs; until they exist, whoever sets up the project fills the *Design* section.
