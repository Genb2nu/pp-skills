# Blank plugin skeleton

Copy this folder to `plugins/<new-plugin>/` when a new phase plugin has **real content** (no empty skills).

1. Rename the folder and set `name` in `.claude-plugin/plugin.json`.
2. Rename `skills/example-skill/` and set `name` in its `SKILL.md` to match the folder.
3. Replace every TODO. Keep `SKILL.md` under ~100 lines.
4. Add the plugin to `.claude-plugin/marketplace.json`.
5. Add eval prompts under `evals/<skill>/`.
6. Run `claude plugin validate plugins/<new-plugin>`.

This folder is not listed in the marketplace.
