# Contributing

## Golden rules

1. **Nothing unverified goes in.** Add a rule or lesson only after it is verified, together with an eval prompt in `evals/`.
2. **Preference, not capability.** Record our team's judgment. Never state what Power Platform can or can't do — Microsoft's skills keep that current.
3. **Generic content.** "Our team", no company name, no company prefixes in prose.
4. **Delete rules nobody needs.**

## Rule record format

Every rule lives in a `references/*.md` file as a record. `SKILL.md` lists only the ID and one-line rule.

```markdown
### CVS-NAM-001  <rule in one line>
- Why: <reason>
- Good: `<example>` / Bad: `<example>`
- Source: <team standard doc, section, date>
- Checkable by: hook | solution-checker | review
```

ID prefixes: `CVS` canvas, `FLW` flows, `DVS` Dataverse, `ALM` ALM. Second part is the topic (`NAM` naming, `ERR` error handling, …).

## Improvement loop

1. The AI gets something wrong twice → add a rule.
2. It still misses the rule → add a good/bad example.
3. It still misses it → move detail into a reference file and link it from `SKILL.md`.
4. It must never happen → a hook (`PostToolUse`, exit 2 with a fix message) or a CI check.

Re-run evals after model updates and after Microsoft plugin updates.

## Before you open a PR

- `claude plugin validate .` and `claude plugin validate plugins/<plugin>` pass.
- `SKILL.md` ≤ ~100 lines; `name` equals the folder name; frontmatter uses only `name`, `description`, `license`, `compatibility`, `metadata`.
- Every reference file is linked directly from `SKILL.md`.
- `CHANGELOG.md` updated; bump `version` (one version for the whole marketplace).
