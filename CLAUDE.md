# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

A Claude Code plugin marketplace that teaches AI agents how **our team** builds Power Platform solutions (naming, error handling, components, ALM). It is installed *next to* Microsoft's `power-platform-skills` marketplace, never forked from it:

- **Microsoft = capability** (what is possible, real controls, MCP tools). Kept current by Microsoft.
- **This repo = preference** (how our team does it). Never restate what Microsoft's skills say Power Platform can or can't do. A limitation or manual step they don't state goes only in the plugin's shared `reference/limits/<product>.md` (canvas today), with its source link (or "found in our builds") and an eval.

Design brief and decisions: `decisions/`. Roadmap: `README.md`.

## Layout

- `.claude-plugin/marketplace.json` — the **only** place the brand name `pp-skills` appears. Plugin names, skill names and content stay generic ("our team", no company name or prefixes).
- `plugins/pp-standards/` — **the only plugin** (decision 0010). Standards skills per product (`pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`, `pp-flows`, `pp-dataverse`, later `pp-alm`, `pp-review`) say what the finished solution must be; build skills (`pp-canvas-build`) say how our developer makes it; `pp-adopt` records an existing project's own way (decision 0012), and inside an adopted project that way wins. `pp-design` is the design phase (whiteboard, Claude Design, design handover). Later phase skills (`pp-plan`, `pp-test`) go here too, as short procedures that point to the standards. Phases hand over **files** in the client project (requirements → HLD/control spec → solution → test results).
- Inside the plugin, skills sit in area folders listed in `plugin.json` (`canvas/`, `flows/`, `dataverse/`, `phases/`) and keep their `pp-…` names. A reference file lives in the lowest folder that contains every skill using it: the skill's `references/`, an area's `reference/`, or the plugin's top `reference/` (linked as `${CLAUDE_PLUGIN_ROOT}/reference/…`); it moves up only when a second skill links it (decision 0014).
- References go one way: build and phase skills point to the standards, never the reverse. Each task section in a build or phase skill is an Inputs / Process / Outputs contract (`CONTRIBUTING.md`, *Where content goes*).
- `templates/project/` — copied into each client project (`AGENTS.md` with the bridge map, `CLAUDE.md` = `@AGENTS.md`, `.claude/settings.json`).
- `templates/plugin/` — blank skeleton for a new plugin.
- `decisions/` — why each rule exists. For people; not loaded by AI.
- `plugins/<plugin>/evals/<skill>/` — test prompts per skill (where `claude plugin eval` looks).

## Commands

```bash
claude plugin validate .                         # marketplace manifest
claude plugin validate plugins/pp-standards      # plugin + skills
claude plugin eval plugins/pp-standards --judge-model sonnet --no-publish   # run eval suite (plugins/pp-standards/evals/)
claude plugin eval plugins/pp-standards --case <name> --judge-model sonnet --no-publish   # one case (--case takes one name)
```

Testing a skill: fresh session in a worktree, reading the skill directly — see `TESTING.md`. Never install to test; only `main` is installed.

Run tests with the repo command **`/pp-test-skill <skill|all|canvas> [studio-url]`** (`.claude/skills/pp-test-skill/`, a tool for this repo, not part of the plugin). It starts one fresh agent per skill in its own worktree. If the user asks in words ("test pp-canvas"), tell them to use the command.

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
- **Standards say how we build, never one project's look.** Palette, radius, header, navigation and library yes/no come from each project's design (decision 0007).

## Working beside other sessions

Several sessions may work in this folder at once. A `git checkout` here switches the branch for all of them, so never branch or check out in the shared folder:

- Start each task in its own worktree from `main`: `git worktree add -b task/<id> ../snpp-wt-<id> main`, then edit files there by absolute path.
- Before any git command in the shared folder, run `git branch --show-current` and `git worktree list`. Merge into `main` only from a checkout that is on `main` and clean.
- The client-terms hook reads `.githooks/private-terms.txt`, which is never committed, so a new worktree doesn't have it. Copy it in from the shared folder before the first commit.
- When the branch is merged, remove the worktree: `git worktree remove ../snpp-wt-<id>`.

## Working from a cloud session

- Always work on a new branch and finish with a pull request. Never merge it and never push to `main`; the owner reviews and merges.
- Never commit test output or app files that contain client data (table, flow, app or client names). Client app samples live outside the repo and are not available in the cloud.
- Live Studio tests, `compile_canvas` and screenshot checks need the owner's PC. Write the draft and its eval cases, and say in the PR what still needs a live test.

## Task tracker

The team's task board is https://claude.ai/artifact/FFYnvYrZV2MgfHekCTueKU (milestones, who is on what, the task list). When asked to open the tracker or show the tasks, give this link: tasks are claimed on the page, and its *Start in Claude Code* button opens a session with the brief filled in. A session started from it works on branch `task/<id>` and opens a PR titled `[task/<id>] …`.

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
