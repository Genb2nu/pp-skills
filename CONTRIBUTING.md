# Contributing

## Golden rules

1. **Nothing unverified goes in.** Add a rule only after it is verified in a shipped solution or agreed by the team, together with an eval prompt in `evals/`.
2. **Preference, not capability.** Record how our team builds. Never restate what Power Platform can or can't do, control versions, property mechanics or limits — Microsoft's skills keep that current.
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

## Writing a skill

**Frontmatter:** only `name`, `description`, optionally `license`, `compatibility`, `metadata`. `name` equals the folder name.

**Description:** third person. What it does, then "Use when…", key trigger words first (the listing truncates). Name the matching Microsoft skill so both load together.

**`SKILL.md` order** (under 500 lines; most important first):
1. One-paragraph purpose and "if Microsoft's skill and ours disagree, ours wins".
2. Standing rules.
3. Must-follow rules, one line each.
4. "When you are… read…" routing table.
5. Where we differ from Microsoft's skill (cite their file).

Specialist skills inherit the core skill's standing rules and may omit that section.

**References:** one topic per file, linked directly from `SKILL.md`, never chained. Table of contents at the top of any file over 100 lines. Forward slashes in paths.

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

Format: `claude plugin eval` (`evals/<case>/case.yaml`, `prompt.md`, `graders/*.md`).

## Improvement loop

1. The AI gets something wrong twice → add a rule.
2. It still misses the rule → add a good/bad example.
3. It still misses it → make it more prominent in `SKILL.md`.
4. It must never happen → a hook or lint check.

Hooks: only for rules with zero exceptions. Every hook prints what it checked, and has an eval that feeds it a known-bad file which must fail — a hook that passes because it checked nothing is worse than no hook.

Reviews: cap review rounds; stop when the findings stop changing. Settle an ambiguity by recording a decision, not by adding more explanation. Every finding states what is wrong, why, and the exact fix.

Re-run evals after model updates and after Microsoft plugin updates.

## Testing a change

Test standards from a directory in a fresh session — never by installing. The plugin is installed only from `main`.

1. Make a worktree for the change: `git worktree add -b <branch> ../snpp-<branch> main`.
2. Make a test project folder outside the repo (copy `templates/project/`, fill in the placeholders, add a pilot brief and a findings log).
3. Start a fresh session there with the plugin loaded from the worktree:
   `claude --plugin-dir "<path to worktree>/plugins/pp-standards"`
   Make sure an installed copy of `pp-standards` is not also enabled in that project.
4. Fix rules in the worktree; run `/reload-plugins` in the test session to pick them up.
5. Several test sessions may share one worktree, or use one worktree each when their changes must not affect each other. One session per test project folder.
6. When the test passes, review the branch and merge it to `main`. Only `main` is installed.

## Before you open a PR

- `claude plugin validate .` and `claude plugin validate plugins/<plugin>` pass.
- Search the diff for organisation, client and app names — and for real brand colours. Example palettes use neutral sample hex values, never a client's palette.
- `CHANGELOG.md` updated; bump `version` (one version for the whole marketplace).
