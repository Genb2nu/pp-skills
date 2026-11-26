# Contributing

## Golden rules

1. **Nothing unverified goes in.** Add a rule only after it is verified in a shipped solution or agreed by the team, together with an eval prompt in `evals/`.
2. **Preference, not capability.** Record how our team builds. Never restate what Power Platform can or can't do, control versions, property mechanics or limits — Microsoft's skills keep that current.
3. **Generic content.** "Our team", no organisation, client or app names. Use the placeholders below.
4. **The plugin is the standard.** State rules plainly. No rule IDs, no "source" or provenance lines, no references to where a rule came from.
5. **Delete rules nobody needs.**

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

Re-run evals after model updates and after Microsoft plugin updates.

## Before you open a PR

- `claude plugin validate .` and `claude plugin validate plugins/<plugin>` pass.
- Search the diff for organisation, client and app names — and for real brand colours. Example palettes use neutral sample hex values, never a client's palette.
- `CHANGELOG.md` updated; bump `version` (one version for the whole marketplace).
