# 0011 — Baseline and patterns

**Status:** agreed (1 Dec 2026).

## Decision
The standards hold two kinds of rule.

- **Baseline:** every app has it, whatever its design. A reviewer fails an app without it.
- **Pattern:** "when the project has X, this is how we build X". It is recorded so nobody reinvents it, and it is built **only** when the project's design (`AGENTS.md` → *Design*) or requirements ask. It is never forced on a project that doesn't need it.

| Item | Kind | Switched on by |
|---|---|---|
| Error log table and logging (`App.OnError`, the app logging flow failures, background flows logging) | Baseline | — |
| The flow frame and the extractor child flow (with its reference build) | Baseline for every flow | — |
| `App.Formulas` setup, `scr_Splash` as the start screen, a landing screen | Baseline | — |
| Config table with Key; access to the error log and the config for whatever roles users hold | Baseline | — |
| The app's own security roles: `fxAppDefaults.Roles`, the roles flow, role flags, `scr_NonAuthorized`, the roles step of the splash | Pattern | *Design* → Security roles: yes |
| Maintenance: `scr_Maintenance`, the Maintenance Mode column, the splash route | Pattern | *Design* → Maintenance screen: yes |
| Persona switch for testing, with the Environment is UAT column | Pattern (needs Security roles) | the requirements or the user ask |
| Job table for slow work | Pattern | the work is slow |
| FAQ, component library, status colours, navigation | Pattern / design | *Design* or requirements |

Also settled:
- Error log User is a lookup to `Users`; Timestamp is date and time.
- Source Type is a local choice.
- The extractor child flow's build is recorded as a reference: `pp-flows` → `references/extractor-flow.md` and its definition template.

## Why
A rule forced on every project produces screens, columns and flows nobody uses, and agents add them to projects that never asked for them. A pattern that isn't written down gets reinvented differently in each project. Recording patterns, and switching them on per project, keeps both the consistency and the fit.

## How it shows
- Standards skills have *Every app has* and *When the project has…*.
- Templates mark pattern-only lines `// ONLY WHEN: <pattern>`.
- `AGENTS.md` → *Design* has a yes/no row for each pattern a design decides (Security roles, Maintenance screen, Component library).
- Each pattern has evals both ways: built when asked for, not built when the design says no.
