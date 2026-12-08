# The whiteboard: users, flow, screen map, data

A claude.ai whiteboard is a shared board of boxes, arrows and sticky notes that the user and the team open, move around and comment on. Use it for the parts of a design that are about structure, not looks.

## Contents
- What goes on the board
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
| Data | The tables each screen reads or writes, and how they relate | Existing tables, or the requirements |

Mark anything you assumed with a sticky note in a different colour ("Assumed: one approver per request. Confirm?"), so the user sees what to answer.

## Making the board

- Start it with the Artifact tool: run its quickstart and choose the whiteboard type when the result lists one. The types differ per account, so check the quickstart result rather than assuming.
- Give the board the app's name ("Fleet app: flow and screens").
- Share the link in your reply and put it in the handover.
- When the user moves or edits things on the board, read it again before you mock up screens: the board is the agreed structure.

## When there is no whiteboard

If this session has no Artifact tool, or the account has no whiteboard type, say so and draw the flow and the screen map as Mermaid flowcharts in the handover instead. Keep the same areas.

## Good and bad

Good: a screen map where every box reads `Requests (RQ)`, arrows are labelled with the action ("Open", "Back", "Approve"), and the splash routes to home, non-authorized or maintenance as the patterns say.

Bad: boxes named "Screen 2", no start screen, and a "Reports" screen nobody asked for.
