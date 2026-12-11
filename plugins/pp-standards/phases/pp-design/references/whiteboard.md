# The whiteboard: users, flow, screen map, data

A claude.ai whiteboard is a shared board of boxes, arrows and sticky notes that the user and the team open, move around and comment on. Use it for the parts of a design that are about structure, not looks.

## Contents
- What goes on the board
- The data area is an ERD
- Making the board
- When there is no whiteboard
- Good and bad

## What goes on the board

Draw these as separate areas of one board, left to right:

| Area | Shows | From |
|---|---|---|
| Users and roles | Each kind of user, what they do in the app, the role that lets them | The requirements; `AGENTS.md` → *Design* → Security roles |
| User flow | The main tasks as steps, start to finish, with the decision points (approve or reject, found or not found) | The requirements |
| Screen map | Every screen as a box with its name and abbreviation, arrows for navigation, the start screen first. Which screens the app has, and which come only with a pattern, are in `pp-canvas` → `references/screens-and-layout.md` (*The standard screen set*) | That section, read against `AGENTS.md` → *Design*; naming from `pp-canvas` → `references/naming.md` |
| Data | An **ERD** — one box per table with its columns, and a line to every table it points at (*The data area is an ERD*) | Existing tables, or the requirements |

Mark anything you assumed with a sticky note in a different colour ("Assumed: one approver per request. Confirm?"), so the user sees what to answer.

## The data area is an ERD

Draw it as an entity-relationship diagram, never as a list of tables. What the user can correct is **what points at what**, and a column of boxes hides exactly that: they can check a column name either way, but only the lines tell them the model is wrong.

- **One box per table**: its name on the first line, its columns under it. A column that points at another table is written `Name → Table`, so each box carries its own lookups and the reader never has to hold two boxes in mind at once.
- **A line from the one to the many.** Say that once on the board instead of labelling every line: a table with four children would otherwise carry four identical labels, which is noise. Label a line only where two tables are joined in more than one way.
- **A table that points at itself** — a site under a site, a task under a task — shows that lookup in its own box. Ask whether it is needed rather than assuming not: a tree changes every total on every screen, because anything counting rows must then decide whether it counts the ones underneath.
- **Where a child could hang off either of two parents**, draw the one the data requires and put the other in the open questions. A second set of lines to the same boxes is unreadable, and which lookups to keep is the data owner's call, not yours.
- **Standard tables nothing points at** (config, error log) stand to one side, named, with no lines.
- Nothing here is agreed until the data owner says so. Write that on the area itself, and make every column whose meaning you guessed an open question rather than a note.

Carry the same diagram into the handover's *Data* section as a Mermaid `erDiagram`, so the two cannot drift apart.

## Making the board

- Start it with the Artifact tool: run its quickstart and choose the whiteboard type when the result lists one. The types differ per account, so check the quickstart result rather than assuming.
- Give the board the app's name ("Fleet app: flow and screens").
- Share the link in your reply and put it in the handover.
- When the user moves or edits things on the board, read it again before you mock up screens: the board is the agreed structure.

## When there is no whiteboard

If this session has no Artifact tool, or the account has no whiteboard type, say so and draw the flow and the screen map as Mermaid flowcharts in the handover instead, and the data as a Mermaid `erDiagram`. Keep the same areas.

## Good and bad

Good: a screen map where every box reads `Requests (RQ)`, arrows are labelled with the action ("Open", "Back", "Approve"), and the splash routes to home, non-authorized or maintenance as the patterns say.

Bad: boxes named "Screen 2", no start screen, and a "Reports" screen nobody asked for.
