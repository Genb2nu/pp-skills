# 0002 — The name is portable

**Status:** agreed

**Decision:** The brand `pp-skills` (renamed from `snpp`) appears only in the repo name and in the `name` of `.claude-plugin/marketplace.json`. Plugin names, skill names and all content are generic: no company name, no company prefixes; rules say "our team".

**Why:** The playbook should survive a rename or be reusable elsewhere without rewriting content.

**Renaming means:** rename the repo, change `marketplace.json` `name`, and find/replace the old `@<name>` in each client project's `.claude/settings.json`.
