# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A Claude Code plugin marketplace that teaches AI agents how **our team** builds Power Platform solutions (naming, error handling, components, ALM). It is installed *next to* Microsoft's `power-platform-skills` marketplace, never forked from it:

- **Microsoft = capability** (what is possible, real controls, MCP tools). Kept current by Microsoft.
- **This repo = preference** (how our team does it). Never write what Power Platform can or can't do — link to Microsoft docs instead.

Design brief and decisions: `decisions/`. Roadmap: `README.md`.

## Layout

- `.claude-plugin/marketplace.json` — the **only** place the brand name `snpp` appears. Plugin names, skill names and content stay generic ("our team", no company name or prefixes).
- `plugins/pp-standards/` — always-on standards, one skill per product (`pp-canvas`, later `pp-flows`, `pp-dataverse`, `pp-alm`, `pp-review`). Every SDLC phase uses it.
- `plugins/pp-plan|pp-design|pp-build|pp-test/` — phase procedures only, never product rules. Phases hand over **files** in the client project (requirements → HLD/control spec → solution → test results). Create a phase plugin only when it has real content.
- `templates/project/` — copied into each client project (`AGENTS.md` with the bridge map, `CLAUDE.md` = `@AGENTS.md`, `.claude/settings.json`).
- `templates/plugin/` — blank skeleton for a new plugin.
- `decisions/` — why each rule exists. For people; not loaded by AI.
- `evals/` — test prompts per skill.

## Commands

```bash
claude plugin validate .                         # marketplace manifest
claude plugin validate plugins/pp-standards      # plugin + skills
claude plugin eval plugins/pp-standards          # run eval suite (see evals/)
```

Testing a skill: fresh session in a worktree, reading the skill directly — see `TESTING.md`. Never install to test; only `main` is installed.

### When the user says "test <skill>" (or "test all canvas skills")

Run the tests for them; do not hand them manual steps.

1. For each skill, start one agent with `subagent_type: general-purpose` and `isolation: "worktree"` — a fresh context in its own worktree. Several skills → several agents in one message, in parallel.
2. Give each agent only this, so it stays unbiased (no hints about known problems, no conclusions of ours):
   > Test `<skill>` following `TESTING.md` in this repo. Branch name for your worktree's work: `test-<skill>-<yyyy-mm-dd>`. When the report is written, commit it on that branch. Reply with the verdict, the top findings and the report path.
   Add, only if the user gave one: `Live test: the user has a blank canvas app open in Studio at <url>; connect with Microsoft's canvas-apps tools for Pass 4.` Live tests share one app, so run those one at a time; desk tests run in parallel. If an agent cannot reach the canvas tools, it says so and does the desk test only.
3. When an agent finishes, relay its verdict and top findings to the user and give the report path. Do not fix anything yet.
4. Fixes: when the user picks findings, apply them on that test branch, re-test with a new agent if the change is large, then review and merge to `main`.

## Writing skills

Full rules: `CONTRIBUTING.md` and `decisions/0004-skill-granularity.md`. The essentials:

| Layer | Limit | Contents |
|---|---|---|
| Project `AGENTS.md` | ~100 lines | Standing rules, bridge map, placeholder values, project commands |
| `SKILL.md` | under 500 lines, most important first | Purpose, standing rules, must-follow one-liners, routing table, Microsoft differences |
| `references/*.md` | no line limit; one topic per file; TOC if >100 lines | Rules with why + good/bad examples |
| Hooks | Few | Only rules with zero exceptions |

- One core skill per product; a specialist skill only when it is a separate job with its own trigger words (four-condition test in decision 0004).
- Frontmatter: only `name`, `description`, optionally `license`, `compatibility`, `metadata`. `name` equals the folder name.
- Descriptions: third person, key trigger words first, name the matching Microsoft skill.
- Link every reference file directly from `SKILL.md`; never chain reference → reference.
- **The plugin is the standard:** no rule IDs, no source/provenance lines, no client or app names. Use `{{PUBLISHER}}`, `{{PREFIX}}`, `{{ORG}}`, `{{APP}}` placeholders. Citing Microsoft's skills is fine.
- **Nothing unverified goes in.** Every rule comes with an eval prompt.
- Do not copy structure or files from the old snpp repo (`snpp-legacy`); harvest only verified lessons.

---

## Behavioral Guidelines

Behavioral guidelines to reduce common LLM coding mistakes (from [andrej-karpathy-skills](https://github.com/multica-ai/andrej-karpathy-skills), MIT). Merge with project-specific instructions as needed.

**Tradeoff:** These guidelines bias toward caution over speed. For trivial tasks, use judgment.

### 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them - don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

### 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask yourself: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

### 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it - don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that YOUR changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: Every changed line should trace directly to the user's request.

### 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:
- "Add validation" → "Write tests for invalid inputs, then make them pass"
- "Fix the bug" → "Write a test that reproduces it, then make it pass"
- "Refactor X" → "Ensure tests pass before and after"

For multi-step tasks, state a brief plan:
```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
3. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") require constant clarification.

---

**These guidelines are working if:** fewer unnecessary changes in diffs, fewer rewrites due to overcomplication, and clarifying questions come before implementation rather than after mistakes.
