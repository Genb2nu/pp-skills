# Design handover: {{APP}}

<!-- {{APP}} is the project's real app name; substitute it. -->

Designed: <date>. Later additions, one line each with their date:

<!-- Written by the design phase (pp-design); read by the build (pp-canvas-build). Keep every section; write "none" rather than deleting one. -->

## Purpose and users
- What the app is for:
- Users and what each does:

## Roles
| Role | Can see and do |
|---|---|
| | |

## Links
- Whiteboard (flow, screen map, data):
- Mock-ups (Claude Design):
- Design system:

## Screen map
<!-- The whiteboard's link above is the screen map when this session could publish one.
     When it could not, the map lives here instead, as a Mermaid flowchart, and each screen gets a written
     description under its row in Screens: regions top to bottom, the controls in each, the data, the actions. -->

## Theme
<!-- The project's design system written against the `fxTheme` groups, so the build writes `fxTheme` from this table and invents nothing.
     Group and token names: `pp-canvas-components` -> `references/theme.md`. Use the project's own names; its example vocabulary only when the project has no design system.
     Keep every group's row. A colour, size, radius or spacing step the design system doesn't have is a question for the user under Assumptions and open questions, not a new value and not a deleted row.
     A group with more than a handful of tokens gets its own sub-table under this one, not a paragraph crammed into a cell: the build reads token names from here.
     Where the design system also says which element takes which step (a button's radius, a card's radius, the screen's padding), record it in that group's row: a list of tokens alone does not tell the build which one to use. -->
| `fxTheme` group | From the design system (name -> value) | Which element takes which |
|---|---|---|
| Colors | | |
| Typography | | |
| BorderRadius | | |
| Spacing | | |
| Other | | |

## Screens
| Screen | Abbreviation | Purpose | Mock-up artboard | Data it reads / writes | Actions |
|---|---|---|---|---|---|
| `scr_Splash` | SS | Start-up and routing | | | |
| | | | | | |

## Screen behaviour
<!-- One row per screen. The same ground Microsoft's CREATE stages cover (`canvas-apps` -> `references/CreateWorkflow.md`, Stage Dispatch; agents `canvas-create-screens`, `canvas-create-layout`), recorded here because our build does not run those stages. -->
| Screen | In-screen states (empty, error, loading, confirm) | Round trip: what Back restores, what survives, what resets | Fixed vs scrolls | At phone width |
|---|---|---|---|---|
| | | | | |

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

## Patterns (`AGENTS.md` → Design)
| Pattern | What this design settled | Agreed? |
|---|---|---|
| Design system | | |
| App layout and `fxDesignScale` | | |
| Security roles | | |
| Maintenance screen | | |
| Component library | | |
| Breakpoints | | |
| Navigation per breakpoint | | |

## Components
<!-- Which component each element is built from, so the build doesn't choose again.
     Take them from `pp-canvas-components` -> `references/library-catalog.md` (Choosing a component).
     A default control needs a reason: the catalog has nothing for it, or it sits inside a gallery row, where a component cannot go.
     A component the design needs and the library hasn't got is a new component, not a redesign: say so here and let the user decide. -->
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
| Assumed | Confirmed? |
|---|---|
| | |
