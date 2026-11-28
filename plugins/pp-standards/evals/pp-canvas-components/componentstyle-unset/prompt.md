---
max_turns: 15
allowed_tools: [Read, Glob, Grep, Skill]
---

Our app component `cmp_DataTile` reads every `ComponentStyle` field through `Coalesce(cmp_DataTile.ComponentStyle.<Field>, <theme token>)`. On a screen I placed three instances and want the default look. I wrote `ComponentStyle: =Blank()` on each, and now `compile_canvas` fails with an "unexpected error" that names no control. What should the instances say for `ComponentStyle`, and what else should I check? Answer briefly.
