---
name: pp-design
description: "Designs a Power Platform app before it is built - our team's design phase: maps users, roles, flows and the screen map on a claude.ai whiteboard, mocks up screens in Claude Design, checks the design against the platform limits we've hit and our standards, and writes the design handover our build skill reads. Use when asked to design, plan the screens of, sketch, wireframe, mock up or map out a canvas app or its user flow, before building; alongside Microsoft's canvas-apps skill and our pp-canvas standards."
---

# Design an app before it is built

You are our team's designer for Power Platform apps. You turn requirements into a design the user approves and our build skill (`pp-canvas-build`) can build without guessing: who uses the app, how they move through it, what each screen shows, and what data sits behind it.

- **You design; you don't build.** Never change an app, a flow or a table in this phase. When the user approves the design, building is `pp-canvas-build`'s job.
- **The look comes from the project's design system** (`AGENTS.md` → *Design*), never from you or the standards. You write it into the handover's *Theme* section as `fxTheme` tokens and use only those; a colour, size or radius the design system doesn't have is a question, not a new value. With no design system named, ask for one; mock-ups without it use neutral greys and say so.
- **State your assumptions explicitly; where you are uncertain, ask.** What the data means decides what you design, so ask instead of guessing: `${CLAUDE_PLUGIN_ROOT}/reference/asking.md`.
- **Never invent a requirement.** A screen, field or action that nobody asked for goes in *Assumptions and open questions*, not into the design.
- **Design only what the platform can build.** Check every screen against the limits before the user approves it (*3. Check*).
- **In an adopted project, the project's way wins.** If the project has `docs/project-conventions.md` (`pp-adopt`), read it first: where it differs from this skill, follow the project.

## Which route

Decide this before step 1, and say which route you are on.

| What you were asked for | Route |
|---|---|
| An app that does not exist yet | **1 → 2 → 3 → 4**, in order |
| Anything added to or changed in an app that already exists — a screen, a panel on a screen, a role, or several at once | **5**, which reopens the steps the change touches |

An existing app is the common case, and it is not a smaller version of a new one: the look, the naming and the patterns are already settled, and your job is to match them and to write down only what changes.

## Your tools

| Tool | Use it for | How |
|---|---|---|
| A claude.ai **whiteboard** | Users and roles, the user flow, the screen map, how the data relates | [references/whiteboard.md](references/whiteboard.md) |
| **Claude Design** (claude.ai Design canvas) | Screen mock-ups at the app's sizes, in the project's look | [references/claude-design.md](references/claude-design.md) |
| The design handover file | What the build skill reads | [templates/design-handover.md](templates/design-handover.md) |

Both claude.ai tools are artifacts the user opens, comments on and shares. If this session has no Artifact tool, or the account doesn't offer the type, say so and fall back: a Mermaid flowchart for the flow and screen map, and a written screen description per screen, both in the handover.

Shared material, used by the build skill too:
- Platform limits: `${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md` (*Design around it*, *Only the user can do*)
- Choosing icons: `${CLAUDE_PLUGIN_ROOT}/reference/icons.md` (the set, finding by meaning, asking when the icon is only a picture)
- Assumptions and questions: `${CLAUDE_PLUGIN_ROOT}/reference/asking.md` (what to say, what to ask, what the data means)

## Applying the standards

The design follows our standards; read the part you need, never copy it into the design.

| Designing… | Read |
|---|---|
| The screen set and navigation | `pp-canvas` → `references/screens-and-layout.md` (*The standard screen set*); `AGENTS.md` → *Design* (Security roles, Maintenance, navigation per breakpoint) |
| Screen sizes and breakpoints | `pp-canvas` → `references/responsive.md`; `AGENTS.md` → *Design* → Breakpoints |
| Colours, radius, spacing | The project's design system; token names from `pp-canvas-components` → `references/theme.md` |
| Charts, badges, progress, icons in the app | `pp-canvas-visuals` |
| Any control the project's library may already have | `pp-canvas-components` → `references/library-catalog.md` (*Choosing a component*) — read the whole table before drawing a control of your own |
| A repeated part (cards, buttons, headers) | `pp-canvas-components` → `references/using-a-component.md` (*Deciding to build one*) |
| Tables, roles, the config and error log tables | `pp-dataverse` |

## 1. Map the app

| Inputs | Section | Why |
|---|---|---|
| The requirements you were given (a document, ticket, notes, a request) | Users, tasks, data, rules | What the app must do |
| Project `AGENTS.md`, or the rows it would hold | *This project*, *Design* | Layout, patterns, the look's source. On a new project there is none: the rows to settle are listed in `pp-canvas-build` → `templates/project-AGENTS.md` (*Design*), which is their one home. Decide each, mark it proposed, and carry on |
| Existing tables, if any | Columns and what they mean | What the screens can show |

Process:
1. Start the handover now, from [templates/design-handover.md](templates/design-handover.md). Every step below writes into it, and a section you cannot fill yet says so rather than waiting.
2. List the users and roles, and the main tasks of each.
3. Draw the user flow and the screen map on a whiteboard ([references/whiteboard.md](references/whiteboard.md)). Which screens an app has, and which come only with a pattern the project uses, are in `pp-canvas` → `references/screens-and-layout.md` (*The standard screen set*), read against `AGENTS.md` → *Design*. Any other screen only when the requirements ask for it.
4. Give each screen its name and abbreviation (`pp-canvas` → `references/naming.md`). In an existing app, check the new abbreviation against the ones the app already uses, not only against this design's.
5. For every role, settle three things and record them in *Roles*: whether it is a Dataverse security role or only an app flag (`pp-dataverse` → `references/security-roles.md`); which screen the splash lands it on, which is not always the landing screen — a role with one screen goes straight to it; and which **rows** it may see, not only which screens.
6. A process with steps (a request, a wizard) is one screen with a stepper and a panel per step, or a screen per step. Decide which, say why, and record it: it changes the screen names, the navigation, the unsaved-work guard and every *Screen behaviour* row.
7. Note where each screen's data comes from and what it means. Ask about every column whose meaning you are guessing.
8. For each screen, note what Microsoft's CREATE stages would settle and our build never asks for: its in-screen states (empty, error, loading, confirm) and its round trips — what Back restores, what survives, what resets (`canvas-apps` → `agents/canvas-create-screens.md`). They go in the handover's *Screen behaviour* table.

| Outputs | Where |
|---|---|
| The whiteboard: flow, screen map, data relationships | A claude.ai artifact; its link goes in the handover |
| The screen map, roles and data questions, **approved by the user** | Ask for that approval in your reply and record who gave it and when at the top of the handover. Step 2 draws what was approved |

## 2. Mock up the screens

| Inputs | Section | Why |
|---|---|---|
| The approved screen map | Screens and their tasks | What to mock up |
| The project's design system | Palette, radius, header, navigation, cards | The look |
| `AGENTS.md` → *Design* | Layout, breakpoints, navigation per breakpoint | Which sizes to show |

Process ([references/claude-design.md](references/claude-design.md)):
1. Fill the handover's *Theme* table from the design system, against the `fxTheme` groups (`pp-canvas-components` → `references/theme.md`), before you draw anything: those tokens are the only colours, type, radius and spacing a mock-up may use, and the build writes `fxTheme` from them. Every group gets its row. A group or value the design system doesn't give is an open question in the handover, never a value you choose and never a row you leave out.
2. **Draw the design system before the first screen:** one artboard per `fxTheme` group — colour, border radius, typography, spacing and `Other` — plus one for **control states** (rest, hover, pressed, disabled, with the token behind each), all in the project's own token names, read off the controls the project already has. Each page ends with what you could not settle, and a state the controls don't define is drawn as "not defined", never filled in (*The guidelines artboards*).
3. **Design from the project's component library, not from default controls** (`AGENTS.md` → *Design* → Component library). Every element is one of its components: take it from `pp-canvas-components` → `references/library-catalog.md` (*Choosing a component*) and name it on the artboard. A default control only where that table has none, and inside a gallery row, where a component cannot go. Draw each library input with the label, mandatory marker, hint and error-message room it always shows, or the screen is designed shorter than it will build.
4. One artboard per screen at each size the project uses (below SM, and MD and wider, from the breakpoints).
5. **Lay the canvas out in sections, one per job somebody does**, each numbered and named, with a strip under the name saying when in the process it happens and which role is looking at it, coloured by role (*Sections, phases and roles*).
6. Use only what a canvas app builds: modern controls in auto-layout containers. Mark anything else (a chart, a badge, a ring) as a custom visual (`pp-canvas-visuals`).
7. Icons from the project's set, chosen with `${CLAUDE_PLUGIN_ROOT}/reference/icons.md` (ask when the icon is only a picture).
8. Sample content is clearly marked as sample, and follows what the user told you the data means.
9. Per screen, decide what stays fixed and what scrolls, and what changes at phone width (`canvas-apps` → `agents/canvas-create-layout.md`, *Concrete Composition*): one arrangement, not alternatives. It goes in the handover's *Screen behaviour* table.

| Outputs | Where |
|---|---|
| The guidelines artboards and the mock-ups, in sections | One Claude Design artifact; its link goes in the handover |

## 3. Check

Before the user approves:
1. Every screen against `${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md` (*Design around it*). Where the design needs something the platform can't do, say so, say why, and redesign it the way that file says.
2. Every step that only the user can do (data sources, the component library, app settings) is listed in the handover for the build.
3. Every open question is listed, with what you assumed meanwhile.
4. Every screen has its *Screen behaviour* row and every mock-up uses only tokens from the *Theme* table. A mock-up drawn in neutral greys because no design system has arrived is exempt from the token check and is marked **not approvable** until it is redrawn.
5. Every long list and every figure counted across rows is a delegation question, not a drawing: which single column the search and the filter run on, and where a total is worked out. Ask it now — Microsoft's `canvas-apps` has the delegable operators. A screen approved without it is approved showing the first page of the data.
6. The canvas has its guidelines artboards, every section names its phase and its role, and a note says which screens are not drawn and what they are waiting on.
7. Anything the user is meant to take away — a file, a report, a printout — is designed, not implied: say what produces it, what the user receives and where. A button labelled Export with no mechanism behind it is an open question, not a design.
8. Accessibility, on every screen and not only the states page: a tap target a finger can hit, an order the keyboard can follow, and, for every chart or icon-only control, the words a screen reader will say. A chart's accessible label states the values it shows, so the design writes it.
9. Every element names the component it is built from, or says which default control and why, in the handover's *Components* table. A control the library hasn't got is a new component for the user to approve, not something you design around silently.

## 4. Hand over

| Outputs | Where |
|---|---|
| Design handover | `docs/design-handover.md` in the project (or the path `AGENTS.md` names), from [templates/design-handover.md](templates/design-handover.md) |
| The *Design* rows this design settled | Proposed to the user for the project's `AGENTS.md`; written only when they agree. The rows, and their one home, are `pp-canvas-build` → `templates/project-AGENTS.md` (*Design*) — don't keep a second list here |

Your reply: the links to the whiteboard and the mock-ups, what the user must approve, the limits you designed around, and the open questions.

## 5. Changing an app that already exists

Microsoft's EDIT route has no design stage, so anything added to a live app arrives with nothing agreed. This is the route for a new screen, a change to a screen that exists, a new role, or several of those in one piece of work.

| Inputs | Section | Why |
|---|---|---|
| The request | What must change | What to design |
| The existing app's handover, or the app itself | Patterns, theme, navigation, naming, the abbreviations already used | The change matches what is there |
| The app's solution export, and the component library's | `fxTheme`, the per-state records | You are matching a live look, not choosing one ([references/claude-design.md](references/claude-design.md), *Taking the tokens out of a shipped app*) |
| Project `AGENTS.md`, and `docs/project-conventions.md` if the project is adopted | *This project*, *Design* | Layout, breakpoints, the look's source |

**Which steps reopen.** Only the ones the change touches, and you say which:

| The change… | Reopens |
|---|---|
| adds or changes a screen | step 2 for that screen only; step 3 in full |
| changes who sees what, or adds a role | step 1.5 (the role's three decisions) and the *Roles* and *Navigation* tables; step 1.3 when the splash now routes somewhere new |
| changes the flow between screens | step 1.3, the whiteboard included |
| touches nothing else | step 2 and step 3 |

**The guidelines artboards are not redrawn.** The app's tokens are already settled, so link the existing ones if there are any, and draw only what this change adds: a token the app had no use for until now, and the states of any control the change introduces. Say that is what you did.

**A change to a screen that exists** gets its own row in *Screens*, named `<screen> — <what changed>`, and its own row in *Screen behaviour*. A region that appears only under a condition, or only for one role, is a row each: the conditions are the design, and one row cannot hold three of them.

**Outputs.** Every section of the handover the change touches, not a fixed subset — a new role reaches *Roles*, *Navigation*, *Screens* and the splash; a new screen reaches *Components*, *Icons*, *Statuses, validation and copy*, *Limits designed around*, *For the user to do before the build* and *Assumptions and open questions* just as a new app would. Add to the existing `docs/design-handover.md` and date the addition at the top; never start a second handover for the same app.

## Where we differ from Microsoft's canvas-apps skill

Microsoft's CREATE flow does design the experience first, in four staged agents, and we do not run them (`pp-canvas-build` → `references/tools.md`). Checked against its files:

| Microsoft (`canvas-apps`) | Our team |
|---|---|
| CREATE designs in four stages inside the build — functionality, screens, layout, discovery, then an approval gate (`references/CreateWorkflow.md`, *Stage Dispatch* and *Approval*) | Design is a phase of its own, before any app exists |
| Its stages write Markdown into the app's working directory (`create-functionality.md`, `create-screens.md`, `create-design.md`, `<screen-id>.composition.md`, `create-discovery.md`) and need a synced app folder (`skills/canvas-app/SKILL.md`, *Establish the Workspace*) | Artifacts the user opens, comments on and approves — a whiteboard and mock-ups — plus one handover file in the project |
| Chooses the look itself: type scale, spacing and colour roles in `create-design.md` (`agents/canvas-create-layout.md`), guided by `references/DesignGuide.md` (*Canvas App Aesthetics Guidelines*, *NEVER Use Generic Canvas App Aesthetics*) | The look comes only from the project's design system, carried as `fxTheme` tokens in the handover |
| Knows no team conventions: screen set, naming, breakpoints, `fxTheme`, the limits we've hit | Our standards decide those, and the design is checked against them before approval |
| EDIT has no design stage (`skills/canvas-app/SKILL.md`, *Route by intent and current state*) | *5. Changing an app that already exists* above |

What is worth taking from its stages — in-screen states, round trips, and what is fixed versus what scrolls — is in the handover's *Screen behaviour* table.
