# Shared reference

Material that skills from more than one area use: one home, and every skill that needs it points here.

## What lives where

A file lives in the lowest folder that contains every skill that uses it:

| Used by | Lives in |
|---|---|
| One skill | that skill's `references/` |
| Several skills of one area (for example only canvas skills) | that area's `reference/` (for example `canvas/reference/`) |
| Skills from different areas (a product skill and a phase skill, or two products) | this folder |

A file moves up only when a second skill actually links it. Files here never link to a skill: skills point to reference, never the other way round.

## How a skill links here

Skills link with `${CLAUDE_PLUGIN_ROOT}/reference/<file>` and name the section to read, so an agent loads only that part.

## Contents

| File | What it holds |
|---|---|
| `README.md` | This index and the rule above |
