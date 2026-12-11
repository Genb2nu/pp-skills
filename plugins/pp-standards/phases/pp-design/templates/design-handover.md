# Design handover: {{APP}}

<!-- {{APP}} is the project's real app name; substitute it. -->

Designed: <date>.

**Approvals** — the screen map is approved before the mock-ups are drawn, so record them separately:
- Screen map, roles and the step-1 questions: approved by <who>, <when> — or "not yet", and what is waiting.
- Mock-ups and this handover: approved by <who>, <when> — or "not yet", and what is waiting.

Later additions, one line each with their date:

<!-- Written by the design phase (pp-design); read by the build (pp-canvas-build). Keep every section; write "none" rather than deleting one. -->

## Purpose and users
- What the app is for:
- Users and what each does:

## Roles
<!-- A row per role. "Rows it may see" is record scope, not screens: who may see somebody else's record is a design decision the build cannot guess. -->
| Role | Security role or app flag | Splash lands it on | Rows it may see | Can do |
|---|---|---|---|---|
| | | | | |

## Links
- Whiteboard (flow, screen map, data):
- Mock-ups (Claude Design):
- Design system:

## Screen map
<!-- The whiteboard's link above is the screen map when this session could publish one; when it could not,
     the map lives here instead, as a Mermaid flowchart. The mock-ups have their own stand-in and their own
     trigger: with no Design canvas, add a Screen descriptions section below this one, a heading per screen -
     regions top to bottom, the controls in each, the data, the actions. The two are missing independently. -->

## Theme
<!-- Every size, spacing step and radius below is a Tablet base value times `fxDesignScale` (Patterns). Settle that row first or the whole table is at the wrong scale.
     The project's design system written against the `fxTheme` groups, so the build writes `fxTheme` from this table and invents nothing.
     Group and token names: `pp-canvas-components` -> `references/theme.md`. Use the project's own names; its example vocabulary only when the project has no design system.
     Keep every group's row. A colour, size, radius or spacing step the design system doesn't have is a question for the user under Assumptions and open questions, not a new value and not a deleted row.
     A group with more than a handful of tokens gets its own sub-table under this one, not a paragraph crammed into a cell: the build reads token names from here.
     Where the design system also says which element takes which step (a button's radius, a card's radius, the screen's padding), record it in that group's row: a list of tokens alone does not tell the build which one to use. -->
| `fxTheme` group | From the design system (name -> value) | Which element takes which | Source, where more than one |
|---|---|---|---|
| Colors | | | |
| Typography | | | |
| BorderRadius | | | |
| Spacing | | | |
| Other | | | |

## Screens
| Screen | Abbreviation | Purpose | Mock-up artboard | Data it reads / writes | Actions |
|---|---|---|---|---|---|
| `scr_Splash` | SS | Start-up and routing | | | |
| | | | | | |

## Screen behaviour
<!-- One row per screen. The same ground Microsoft's CREATE stages cover (`canvas-apps` -> `references/CreateWorkflow.md`, Stage Dispatch; agents `canvas-create-screens`, `canvas-create-layout`), recorded here because our build does not run those stages. -->
| Screen | In-screen states (empty, error, loading, confirm) | Round trip: what Back restores, what survives, what resets | Refreshes when, and what a second person acting at the same time sees | Fixed vs scrolls | At phone width |
|---|---|---|---|---|---|
| | | | | | |

## Navigation
<!-- From the screen map: where each screen goes and on which action.
     The menu is a table, not prose: the header component takes one row per item, and with more than one role the visibility is the design. -->

| Menu item | Target screen | Visible to |
|---|---|---|
| | | |

## Statuses, validation and copy
<!-- The design settles these and the build cannot guess them.
     Statuses: every status a record moves through, in order, and which role may set each one.
     Validation: which fields are mandatory, what makes a value invalid, and the exact message the user sees.
     Copy: screen titles, button labels, empty-state lines, confirmation titles and bodies - the words, not a description of them. -->

## Data
| Table | Columns the screens use | What each column means (as confirmed by the user) |
|---|---|---|
| | | |

<!-- Delegation: one line per long list and per figure counted across rows - which single column the filter or search runs on,
     and where a total comes from. Where the answer is "it cannot be delegated" (a count grouped by something, a figure over
     the whole history), say what produces it instead - a flow writing a summary row (`pp-flows`), or a rollup
     (`pp-dataverse`) - because that is a build-shaping decision the design cannot leave open. -->

## Patterns (`AGENTS.md` → Design)
<!-- One row per *Design* row this design settled or changed, and no fixed list here: the rows and their one home are
     `pp-canvas-build` -> `templates/project-AGENTS.md` (Design). Work down that section and bring back the ones this design touched.
     On an existing app, a row the design did not touch is "unchanged", not a blank. -->
| `AGENTS.md` row | What this design settled | Agreed? |
|---|---|---|
| Layout (Phone or Tablet) and `fxDesignScale` | | |
| | | |

## Components
<!-- Which component each element is built from, so the build doesn't choose again.
     Take them from `pp-canvas-components` -> `references/library-catalog.md` (Choosing a component).
     A default control needs a reason: the catalog has nothing for it, or it sits inside a gallery row, where a component cannot go.
     A component the design needs and the library hasn't got is a new component, not a redesign: say so here and let the user decide.
     The exception is an element inside a gallery or form row, where no component can go whatever the catalog holds:
     that one is built from the controls in the row template, and the reason column says so. -->
| Screen | Element | Component | A default control instead, because |
|---|---|---|---|
| | | | |

New components this design needs (none, or one row each with what it does and where it repeats):

## Icons
| Where | Icon (set and name) |
|---|---|
| | |

## Limits designed around
<!-- Each entry: what the request wanted, the limit (reference/limits/canvas.md), what the design does instead. -->

## For the user to do before the build
<!-- Data sources, the component library, app settings, and any flow a screen depends on: things only the user can do.
     Name each flow the design needs and what it must return, so it exists before the build starts. -->

## Assumptions and open questions
<!-- A question that changes what gets built goes here even when you assumed nothing: write "nothing - this blocks X". -->
| Question | What I assumed meanwhile | Confirmed? |
|---|---|---|
| | | |
