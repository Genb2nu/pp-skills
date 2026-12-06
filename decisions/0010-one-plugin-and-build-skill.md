# 0010 — One plugin; the build skill holds practice and the limitations we've hit

**Status:** agreed (30 Nov 2026). Amends 0003.

## Decision
- **One plugin, `pp-standards`,** holds everything about how we build: the standards for each product and the build practice. It is the team's memory for building Power Platform apps, kept once and used by every phase. The separate `pp-build` plugin is removed; its skill is now `pp-canvas-build` inside `pp-standards`. Later phase skills (`pp-plan`, `pp-design`, `pp-test`) are added to the same plugin as short procedures that point to the standards.
- **Standards vs. build.** A standards skill (`pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`, `pp-flows`, `pp-dataverse`) says what the finished solution must be. A build skill (`pp-canvas-build`) is our developer: what to set up with the user, which tool when, our practices, the limitations we've hit, and the order of work per task (whole app, screen, component, change), from any input. Test: if a reviewer would check it in the finished app, it is a standard; if only the person writing needs it, it is build practice.
- **Hidden containers are practice, not a standard.** A screen's data work runs in hidden buttons so `OnVisible` / `OnHidden` only `Select` them; a screen with no data work has none. The splash screen's `SS_btn_Initialize` stays a standard (part of the required splash).
- **Limitations.** We never restate what Microsoft's skills say the platform can or can't do. A limitation or manual step they don't state goes in the build skill's `references/limitations.md`, with its source (a Microsoft Learn link, or "found in our builds") and an eval. A build skill never overrides Microsoft on what is possible.
- **Structure (adopted in part from the Interpretable Context Methodology):**
  - layers: project `AGENTS.md` → skill routing → task contract → references → project files (`CONTRIBUTING.md`, *Where content goes*);
  - each task section in a build or phase skill is an **Inputs / Process / Outputs** contract;
  - **references go one way:** build and phase skills point to the standards, never the reverse;
  - Anthropic's size rule stays (`SKILL.md` under 500 lines; references any length with a table of contents), and a reference that serves separate jobs is split.

## Why
- One home per rule; any phase can use any standard without copying it.
- A second plugin needed a `dependencies` entry on `pp-standards`, and with it `claude plugin eval` loaded neither plugin. One plugin has no dependency to declare, and one install per project.
- The developer needs to know limits and manual steps to build well; Microsoft's skills cover only some of them.

## Not adopted
- ICM's numbered stage folders and `CONTEXT.md` files: Claude Code requires `skills/<name>/SKILL.md`, and our skills are knowledge any phase looks up, not stages run in order. ICM's evidence is case reports and practitioner self-report, with no controlled comparison.
- ICM's 200-line cap on reference files.

## Later
- Numbered phase folders in the client project (`docs/01-requirements/` … `04-test/`, each phase reading the previous one's output) when `pp-plan`, `pp-design` and `pp-test` exist.

> **Amended by 0014 (5 Dec 2026):** skills now sit in area folders inside the plugin, and a reference file lives in the lowest folder that contains every skill using it (shared files in the plugin's top `reference/`).
