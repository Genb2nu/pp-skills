# Claude Design: screen mock-ups

Claude Design is a claude.ai design canvas of live artboards. Use it to show the user what each screen will look like before anything is built.

## Contents
- Before you start
- Taking the tokens out of a shipped app
- Making the mock-ups
- The guidelines artboards
- Sections, phases and roles
- What a mock-up may show
- When there is no Claude Design

## Before you start

- The screen map is approved (the whiteboard).
- You have the project's design system: `AGENTS.md` → *Design* → Design system. It arrives in one of three shapes, and you take the tokens from whichever one the project names:
  - a **claude.ai Design System artifact** — list the ones the account has and build the mock-ups with the one the project names, rather than asking blind. One published in the client's own account is listed only once it has been shared with you, and an empty listing means only that nothing is listed: ask for the link and for access, and put it under *For the user to do* until it arrives;
  - a **written guidelines document** — a colour page, a radius page, a type scale;
  - **an app the team has already shipped** — then the design system is that app's `fxTheme`, and the app is the authority (*Taking the tokens out of a shipped app*, below).

  Where two of them disagree there is a rule, because you cannot both use one and leave the choice open: **when you are designing beside screens that already exist, the live app wins** — the new work has to sit next to the old, and a guidelines document the app never followed would make it look wrong. Designing an app that does not exist yet, nothing is beside it, so the choice is the user's: say so and ask. Either way list every disagreement, in both directions — a step the guidelines name that the app has no token for, **and** a token the app has that the guidelines never mention, which is the one that tells the team what to retire. If there is no design system at all, ask; until then use neutral greys and say the look is not decided.
- **If the project uses the team component library, ask for the library's solution export**, whatever shape the design system has. The states artboard is drawn from the components' own per-state records, and `fxTheme` does not contain them — so this is a separate request from the design system, and the one people forget.
- You have the project's `AGENTS.md` → *Design*. On a new project there is none, and the rows it would hold are things this design has to settle: the full list is the *Design* section of `pp-canvas-build` → `templates/project-AGENTS.md`, which is their one home. Decide each one, mark it proposed, and put it in the handover's *Patterns* table for the user to agree — don't treat a missing `AGENTS.md` as a reason to stop.
- You know the sizes: the project's breakpoints (`AGENTS.md` → *Design*; the defaults and how they are used are in `pp-canvas` → `references/responsive.md`) and its layout, Phone or Tablet (`AGENTS.md` → *This project*).

## Taking the tokens out of a shipped app

This is the third shape. Ask for **two** exports, not one, and say what each is for (the second is needed for any project that uses the library, not only this shape):

- **the app's solution export**, which carries `fxTheme` — the colours, type, radius and spacing;
- **the component library's solution export**, which carries the per-state style records. `fxTheme` has no states in it, so without this one the states artboard cannot be drawn.

Where to look in an export (a solution `.zip`): `CanvasApps/<name>_DocumentUri.msapp` is itself a zip, and `Src/App.pa.yaml` inside it holds `Formulas:` as one quoted scalar with the newlines escaped. Expand those and `fxTheme` is there verbatim, beside `fxEnum.ScreenBreakPoints`. A component library export has one file per component under `Src/Components/`, each with its own style record. Read them; never run anything out of the archive.

Two things the breakpoints tell you for free: `ScreenBreakPoints` at the standard 540 / 1124 means `fxDesignScale` 1 and a Tablet-layout app, and double those means 2 and a Phone-layout app. That settles a row nothing else in the brief usually does.

**Until both exports are in your hands, no mock-up starts.** Say exactly which one is missing and what it blocks, put it in the handover under *For the user to do*, and carry on with everything that doesn't depend on it — the screen map, the screen behaviour, the data questions. Don't fill the Theme table with a guess to keep moving.

Changing an app that already exists, you still need both, and for the same reason: you are matching a live look rather than choosing one. What you do **not** need is to redraw the guidelines pages. Link the ones the app already has, and draw only what the change introduces — a token nothing used until now, and the states of a control the change brings in.

## Making the mock-ups

- Start them with the Artifact tool: run its quickstart for a design and use the Design type, with the project's design system when it is listed.
- One artboard per screen per size the app supports: a phone width below SM, and a wide layout at MD and above (add the middle size only when the design changes there). Draw them at **390 wide** and **1280 wide** unless the project's breakpoints make those the wrong side of a boundary — a width nobody wrote down is a width the build cannot check against. Name each artboard with the screen name and size ("Requests (RQ), phone").
- Share the link in your reply and put it in the handover. Ask the user to comment on the artboards; read the comments before you change anything.

## The guidelines artboards

The canvas opens with the design system drawn, before the first screen. One artboard per `fxTheme` group — **colour, border radius, typography, spacing, and `Other`** (border width, the px-to-pt factor; fold it onto the spacing page when it is two values) — and one for **control states**, so the user can approve the look itself rather than inferring it from screens, and so the build has a picture of the tokens it is about to write.

Each page shows the project's own token names beside their values, and nothing else: these pages are a drawing of the design system, never a place to add to it.

- **Colour**: the brand ramps, the neutrals, the status ramps, the chart hues, and the semantic aliases (screen background, link, caption). Name each swatch with its token name, not its hex alone.
- **Border radius**: the steps, and *which element takes which step* — a button, a card, a component. A token list alone doesn't tell the build that, and it is the part a design system usually does say.
- **Typography**: the family, every size, and what each size is for. Say it where heading and body share a size, because then weight is the only thing telling them apart.
- **Spacing**: the steps, and where each one goes (screen padding, between cards, inside a card, icon to text).
- **States**: for every control kind the design uses — button, and each of its variants, input, drop down, selected row, menu item — what it looks like **at rest, on hover, pressed, and disabled**, with the token behind each one beside it. Read these off the controls the project already has: a team component library button carries its own per-state style record, and a classic control carries `HoverFill`, `PressedFill` and `DisabledFill`. Never choose a state colour yourself. **A state the controls don't define is the most useful thing on the page** — draw the cell as "not defined" and say so, rather than filling the gap with something plausible. Check each pair for contrast while you are there, and report what fails rather than fixing it.

End each page with what you could not settle: a group the design system has no values for, a value two sources disagree on, a step the guidelines name that the app has no token for. That list is the point of the pages — it is what the user can answer and you cannot. Every entry on it is also an open question in the handover.

## Sections, phases and roles

One section per job somebody does, not one canvas of loose screens. A reviewer opens the canvas to check their own part of the app, so the layout answers "where in the process is this, and who sees it" before they read a single screen.

Each section has:
- a **number and a name** above its row, in the order the work actually happens (`1 · Start-up and routing`, `2 · Check in and out`);
- a **strip under the name** that says **when in the process** the section happens and **which role** is looking at it ("During the event · Event supporter view"), covering the artboards it applies to;
- the **artboards** for that section beneath it, each size side by side.

Colour the strips by role, one colour per role across the whole canvas, and say what the colours mean in a note on the canvas. A section whose screens are seen by two roles gets a strip each, over its own artboards, rather than one strip naming both.

Keep a note on the canvas for the screens you have **not** drawn and why — usually an unanswered question that would change them. A reviewer should never have to work out whether a missing screen was forgotten or deliberate.

## What a mock-up may show

Only what a canvas app can build, so the user doesn't approve something the build can't deliver:
- **The components the project already has, named on the artboard.** In a project that uses the team component library, every element is one of its components (`pp-canvas-components` → `references/library-catalog.md`, *Choosing a component*): a labelled field, a date, a search box, a segmented switch, tabs, an accordion, a stepper, a dialog, a page-level alert, the header. Write the component's name beside the element you drew. An element with no component named is a default control, and the mock-up says so and says why — usually that the catalog has nothing for it, or that it sits inside a gallery row, where a component cannot go.
- **A library input is bigger than the box you drew.** Each one shows a label, a mandatory marker, hint text and a line for its error message, whether or not the design asks for them. Draw all four, or the screen is designed shorter than it will build and the first validation message pushes the layout down.
- Modern controls laid out in auto-layout containers: rows and columns, not free placement (`pp-canvas` → *Screens and layout*).
- A repeated row (a list or card in a gallery) follows `${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md` (*Design around it*) and `pp-canvas-components` → `references/using-a-component.md` (*Deciding to build one*): check them before you draw the row.
- Charts, progress bars, rings and gauges are custom visuals; a badge, card or tile is containers and labels. Label which it is, so the build knows (`pp-canvas-visuals`).
- Icons chosen with `${CLAUDE_PLUGIN_ROOT}/reference/icons.md`. Each icon is labelled with its icon name.
- Colours, radius and spacing from the design system's tokens. A colour the design system doesn't have is a question, not a new colour.
- Sample content that matches what the user said the data means, marked as sample (`${CLAUDE_PLUGIN_ROOT}/reference/asking.md`).

## When there is no Claude Design

If this session has no Artifact tool, or the account has no Design type, say so. Describe each screen in the handover instead, under its own heading in a *Screen descriptions* section: its regions top to bottom, the controls in each, the data each shows, and the actions. That is the mock-ups' stand-in; the whiteboard's stand-in is the Mermaid screen map, and the two are missing independently.
