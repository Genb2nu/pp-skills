# Shared reference

Material that skills from more than one area use: one home, and every skill that needs it points here.

## What lives where

A file lives in the lowest folder that contains every skill that uses it:

| Used by | Lives in |
|---|---|
| One skill | that skill's `references/` |
| Several skills of one area (for example only canvas skills) | that area's `reference/` (for example `canvas/reference/`) |
| Skills from different areas (a product skill and a phase skill, or two products) | this folder |

A file moves up only when a second skill actually links it. Files here never link to a skill or load a skill's file: skills point here, never the other way round. A file may name the standards skill that holds a related rule (for example "`pp-canvas-components`, *Consuming a component*"), so the reader knows where that rule lives.

## How a skill links here

Skills write the path as code, `${CLAUDE_PLUGIN_ROOT}/reference/<file>`, and name the section to read, so an agent loads only that part. Not as a Markdown link target: `[x](${CLAUDE_PLUGIN_ROOT}/…)` was not followed in our evals. A rule the agent must always apply (say what you can't do, ask first) stays in `SKILL.md` itself; the shared file holds the detail.

## Contents

| File | What it holds |
|---|---|
| `README.md` | This index and the rule above |
| `limits/canvas.md` | Canvas limits we've hit that Microsoft's skills don't state: what only the user can do, and what to design around. Each entry has its source |
| `limits/flows.md` | Flow limits we've hit that Microsoft's skills and tools don't state: creating flows in a solution (SDK and PAC), testing a flow a Dataverse row starts, testing a flow a canvas app calls, checking connections, the extractor being off, reading a user's roles (team roles) |
| `limits/dataverse.md` | Dataverse limits we've hit with Microsoft's dataverse tools: never the Dataverse MCP server (Copilot Credits), signing in, creating tables with the Python SDK, adding tables to the solution with PAC, creating security roles, exporting the solution |
| `icons.md` | Which icon set to use, how to find an icon by meaning, what to ask when the icon is only a picture, what to do when none fits |
