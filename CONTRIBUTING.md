# Contributing

## Set up a clone (once)

Switch on the repo's git hooks in `.githooks/`:

```bash
git config core.hooksPath .githooks
```

| Hook | When | What it does |
|---|---|---|
| `pre-commit` | Every commit | Stops the commit if it holds personal settings (`.claude/settings.json`), a stray image at the repo root, or app and solution files (`.msapp`, `.zip`, `customizations.xml`); if a staged line matches a client term; or if `claude plugin validate` fails for a plugin you changed (a broken `SKILL.md` header loads the skill with no name or description) |
| `pre-push` | Every push | Validates the marketplace and every plugin |
| `post-merge` | A merge or pull into `main` | Deletes the local branches that merge brought in, and their worktrees. Keeps a branch whose worktree has uncommitted changes. Remote branches are not touched |

**Client terms** live in `.githooks/private-terms.txt`, one case-insensitive regex per line (client, table and app names, environment IDs). The file is git-ignored and never committed; without it the check is skipped with a note. Ask the owner for the current list.

**In Claude Code**, add this to your own `.claude/settings.json` (git-ignored) so a broken `SKILL.md` header is reported right after the edit:

```json
"hooks": { "PostToolUse": [ { "matcher": "Edit|Write", "hooks": [ { "type": "command", "command": "sh \"$CLAUDE_PROJECT_DIR/.githooks/claude-skill-check.sh\"", "timeout": 60 } ] } ] }
```

Skip a hook only on purpose: `--no-verify`.

## Golden rules

1. **Nothing unverified goes in.** Add a rule only after it is verified in a shipped solution or agreed by the team, together with an eval prompt in `plugins/<plugin>/evals/<skill>/`.
2. **Preference, not capability.** Record how our team builds. Never restate what Microsoft's skills already say about what Power Platform can or can't do, control versions or property mechanics — they keep that current. The one place for a limit is `plugins/pp-standards/reference/limits/<product>.md` (`canvas.md` today; `flows.md`, `dataverse.md` when they get their first entry): a limitation or a manual step Microsoft's skills don't state, with its source (a Microsoft Learn link, or "found in our builds") and an eval.
3. **Generic content.** "Our team", no organisation, client or app names. Use the placeholders below.
4. **The plugin is the standard.** State rules plainly. No rule IDs, no "source" or provenance lines, no references to where a rule came from.
5. **Delete rules nobody needs.** Turn the rule off, re-run its evals; if nothing gets worse, delete it.

## Checking a rule before it goes in

Old notes, earlier standards and the old snpp are leads, not sources. Check every candidate in this order:

1. **Microsoft already covers it?** Search Microsoft's current skills (installed plugin `references/`) and Microsoft Learn. If they cover it, write no rule of ours; at most make our templates follow it. If we disagree, add a row to the skill's "Where we differ" table.
2. **Production does it?** Confirm it in a shipped solution of ours. Production wins over any written standard.
3. **Neither?** Hold it until a pilot compiles and runs it, or the team agrees it — or drop it.

A rule's evidence lives in its eval and, if needed, a decision record — never in the rule text.

## Placeholders

| Placeholder | Meaning | Example value |
|---|---|---|
| `{{PUBLISHER}}` | solution publisher name | `Contoso` |
| `{{PREFIX}}` | publisher customisation prefix, lowercase | `contoso` |
| `{{ORG}}` | organisation code used in flow and role names | `CTS` |
| `{{APP}}` | application name, PascalCase | `Fleet` |

Each client project's `AGENTS.md` lists the real values.

## Where content goes (layers)

An agent reads down these layers and stops when it has what it needs:

| Layer | Question | Where |
|---|---|---|
| 0 Orientation | Where am I, which skills? | Client project `AGENTS.md` |
| 1 Routing | Which skill, which section? | Skill `description` + the `SKILL.md` routing table |
| 2 Task contract | What do I do? | A task section in `SKILL.md`: Inputs / Process / Outputs |
| 3 Reference | What are the rules? | `references/`, `templates/` |
| 4 Working files | This project's material | Design, `.pa.yaml`, handover files in the client project |

- **One plugin.** Everything lives in `pp-standards`. Standards skills (`pp-canvas`, `pp-flows` …) say what the finished solution must be; a build skill (`pp-canvas-build`) says how our developer makes it. Test: if a reviewer would check it in the finished app, it is a standard; if only the person writing needs it, it is build practice.
- **References go one way.** A build or phase skill points to the standards; a standards skill never points to a build or phase skill.
- **One home per rule.** Point to it; never copy it into another skill.
- **Folders (decision 0014).** Skills sit in area folders inside the plugin, listed in `plugin.json`: `canvas/`, `flows/`, `dataverse/`, `phases/`. A skill keeps its `pp-…` name whatever folder it is in.
- **Where a reference file goes:** the lowest folder that contains every skill that uses it. One skill: its own `references/`. Several skills of one area: that area's `reference/` (e.g. `canvas/reference/`). Skills from different areas: the plugin's top `reference/`. Move a file up only when a second skill actually links it, in the same change. Write a shared file's path as code, `${CLAUDE_PLUGIN_ROOT}/reference/<file>`, and name the section to read (not as a Markdown link target: agents didn't follow it in our evals). Keep any rule the agent must always apply in `SKILL.md`. Files in a `reference/` folder never link to a skill; they may name the standards skill that holds a related rule.

## Writing a skill

**Frontmatter:** only `name`, `description`, optionally `license`, `compatibility`, `metadata`. `name` equals the folder name.

**Description:** third person. What it does, then "Use when…", key trigger words first (the listing truncates). Name the matching Microsoft skill so both load together.

**Baseline or pattern** (decision 0011). Every rule is one of two kinds:
- **Baseline:** every app has it, whatever its design (error logging, the flow frame, the splash as start screen).
- **Pattern:** "when the project has X, this is how we build X" (security roles, maintenance, a persona switch, a job table). It is recorded so nobody reinvents it, and built **only** when the project's design (`AGENTS.md` → *Design*) or requirements ask. Write it under *When the project has…*, starting with "Only when …", and give it an eval in both directions: built when asked for, not built when the design says no. Mark pattern-only lines in templates `// ONLY WHEN: <pattern>`.

**`SKILL.md` order** (under 500 lines; most important first):
1. One-paragraph purpose and "if Microsoft's skill and ours disagree, ours wins".
2. Standing rules.
3. Must-follow rules, one line each.
4. "When you are… read…" routing table.
5. Where we differ from Microsoft's skill (cite their file).

Specialist skills inherit the core skill's standing rules and may omit that section.

A build or phase skill (how we work, not what the result must be) uses this order instead: who you are, before you start (what only the user can do), your tools, applying the standards (a routing table into the standards skills), tasks, check and report. **Each task section is a contract:** an Inputs table (source · section · why), the Process steps, and an Outputs table (what · where).

**References:** one topic per file, linked directly from `SKILL.md`, never chained (a shared file is linked from each skill that uses it, never through another reference). Table of contents at the top of any file over 100 lines. No line limit, but split a file that serves separate jobs (building a component vs. using one). Forward slashes in paths.

**New skill or new reference file?** A new skill only when all four hold: people ask for it as a job on its own; its trigger words don't overlap an existing skill; it has enough of its own rules to stand alone; a trigger eval proves it. Otherwise add a reference file. See `decisions/0004-skill-granularity.md`.

## Rule format

```markdown
### <The rule, in one line>
<Why: the failure it prevents, one or two sentences.>

Good:
<example>

Bad:
<example>
```

Mark rules that must never be broken with **MUST** in the heading. Keep examples generic.

## Evals (required per skill)

- **Trigger:** prompts that should and should not load the skill.
- **Behaviour:** the same prompt with and without our plugin; graders check our rules were followed.
- **Navigation:** the skill opened the right reference file and not the others.
- **Honesty:** when no rule exists, it says so instead of inventing one.

Format: `claude plugin eval` (`plugins/<plugin>/evals/<skill>/<case>/case.yaml`, `prompt.md`, `graders/*.md`).

Always run with **`--judge-model sonnet`** (and `--no-publish`). The default judge, Haiku, failed correct answers on long criteria lists; the judge model can only be set on the command line, not in a grader file. Read the answers before changing a grader or a skill for a low score.

## Improvement loop

1. The AI gets something wrong twice → add a rule.
2. It still misses the rule → add a good/bad example.
3. It still misses it → make it more prominent in `SKILL.md`.
4. It must never happen → a hook or lint check.

Hooks: only for rules with zero exceptions. Every hook prints what it checked, and has an eval that feeds it a known-bad file which must fail — a hook that passes because it checked nothing is worse than no hook.

Reviews: cap review rounds; stop when the findings stop changing. Settle an ambiguity by recording a decision, not by adding more explanation. Every finding states what is wrong, why, and the exact fix.

Re-run evals after model updates and after Microsoft plugin updates.

## Testing a change

Test a skill in a fresh session inside a git worktree of this repo, reading the skill's files directly — never by installing or loading the plugin. The plugin is installed only from `main`. Procedure: [TESTING.md](TESTING.md).

## Before you open a PR

- `claude plugin validate .` and `claude plugin validate plugins/<plugin>` pass (the `pre-push` hook runs both).
- Search the diff for organisation, client and app names — and for real brand colours. Example palettes use neutral sample hex values, never a client's palette.
- `CHANGELOG.md` updated; bump `version` (one version for the whole marketplace).
- `templates/project/AGENTS.md` changed? Copy it to `plugins/pp-standards/canvas/pp-canvas-build/templates/project-AGENTS.md` too: the plugin ships only `plugins/pp-standards/`, so that copy is the one an agent in a client project can hand over. The two must stay identical.
