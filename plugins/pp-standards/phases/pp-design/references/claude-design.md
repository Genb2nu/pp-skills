# Claude Design: screen mock-ups

Claude Design is a claude.ai design canvas of live artboards. Use it to show the user what each screen will look like before anything is built.

## Contents
- Before you start
- Making the mock-ups
- What a mock-up may show
- When there is no Claude Design

## Before you start

- The screen map is approved (the whiteboard).
- You have the project's design system: `AGENTS.md` → *Design* → Design system. If it is a claude.ai Design System artifact, build the mock-ups with it. If there is none, ask; until then use neutral greys and say the look is not decided.
- You know the sizes: the project's breakpoints (`AGENTS.md` → *Design*; the defaults and how they are used are in `pp-canvas` → `references/responsive.md`) and its layout (Phone or Tablet).

## Making the mock-ups

- Start them with the Artifact tool: run its quickstart for a design and use the Design type, with the project's design system when it is listed.
- One artboard per screen per size the app supports: a phone width below SM, and a wide layout at MD and above (add the middle size only when the design changes there). Name each artboard with the screen name and size ("Requests (RQ), phone").
- Share the link in your reply and put it in the handover. Ask the user to comment on the artboards; read the comments before you change anything.

## What a mock-up may show

Only what a canvas app can build, so the user doesn't approve something the build can't deliver:
- Modern controls laid out in auto-layout containers: rows and columns, not free placement (`pp-canvas` → *Screens and layout*).
- A repeated row (a list or card in a gallery) follows `${CLAUDE_PLUGIN_ROOT}/reference/limits/canvas.md` (*Design around it*) and `pp-canvas-components` → `references/using-a-component.md` (*Deciding to build one*): check them before you draw the row.
- Charts, badges, progress rings and gauges are custom visuals; label them so the build knows (`pp-canvas-visuals`).
- Icons chosen with `${CLAUDE_PLUGIN_ROOT}/reference/icons.md`. Each icon is labelled with its icon name.
- Colours, radius and spacing from the design system's tokens. A colour the design system doesn't have is a question, not a new colour.
- Sample content that matches what the user said the data means, marked as sample (`${CLAUDE_PLUGIN_ROOT}/reference/asking.md`).

## When there is no Claude Design

If this session has no Artifact tool, or the account has no Design type, say so. Describe each screen in the handover instead: its regions top to bottom, the controls in each, the data each shows, and the actions.
