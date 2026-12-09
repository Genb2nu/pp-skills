# Testing a skill

How a **fresh session** tests one of our skills. Testing happens in a git worktree of this repo; nothing is installed and no plugin is loaded. The plugin is installed only from `main`.

Start: in the main session, run **`/pp-test-skill pp-canvas`** (several skills, `canvas` or `all` also work). It starts one fresh agent per skill, each in its own worktree. Add a Studio URL for a live test: `/pp-test-skill pp-canvas https://make.powerapps.com/…`.

By hand, if you prefer: make a worktree, open a fresh session in it, and say **"Test pp-canvas following TESTING.md."** One skill per session.

```bash
git worktree add -b test-pp-canvas ../pp-skills-test-pp-canvas main
cd ../pp-skills-test-pp-canvas && claude
```

---

## You are the tester

You judge the skill as an agent that has never seen it would. Rules for staying unbiased:

- Read **only** the skill under test: its `SKILL.md`, the references and templates it links, and the core skill it says it builds on (`pp-canvas` for the canvas specialists). Read them the way an agent would: `SKILL.md` first, then a reference only when a task sends you there.
- Do **not** read `decisions/`, `CHANGELOG.md`, git history, or notes outside the repo before your findings are written. They explain why the skill says what it says; the test is whether the skill stands on its own.
- Do **not** fix anything while testing. Write findings; the user decides what gets fixed, in this worktree, after the report.

## Where Microsoft's skills are

Installed locally at `~/.claude/plugins/marketplaces/power-platform-skills/plugins/<plugin>/` (`skills/`, `references/`, `agents/`, `AGENTS.md`). Microsoft's `dataverse` plugin may instead be under `~/.claude/plugins/cache/claude-plugins-official/dataverse/<version>/`.

| Our skill | Microsoft plugin to compare against |
|---|---|
| `pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`, `pp-canvas-build` | `canvas-apps` |
| `pp-flows` | `power-automate` |
| `pp-dataverse` | `dataverse` (and `model-apps` for roles) |
| `pp-design` | `canvas-apps` — its CREATE design stages (`references/CreateWorkflow.md`, `references/DesignGuide.md`, `agents/canvas-create-*.md`) |

For anything about what the platform can do, check Microsoft Learn, not memory.

---

## The test, in four passes

### Pass 1 — Reads well (desk check)
- Frontmatter: only `name`, `description` (+ optional `license`, `compatibility`, `metadata`); `name` equals the folder.
- The description says what the skill does and when to use it, with trigger words first, and names the Microsoft skill.
- `SKILL.md` is under 500 lines, most important first; every reference and template it mentions exists and is linked directly.
- No rule IDs, provenance lines, client/app/organisation names or real brand colours; placeholders are `{{PUBLISHER}} {{PREFIX}} {{ORG}} {{APP}}`.
- Every rule is understandable without outside context: a one-line rule, a why, good/bad examples where useful.

### Pass 2 — Consistent with itself
- `SKILL.md` one-liners match the reference files; the reference files match the templates.
- Every name a template or example uses (`fxAppDefaults.*`, `fxTheme.*`, `fxEnum.*`, functions, controls) is defined in the starter templates or clearly marked as the project's own.
- Examples follow the skill's own rules (naming, no colour literals, strings from `fxAppDefaults`, error handling).

### Pass 3 — No clash with Microsoft's skill
Read the matching Microsoft plugin's `AGENTS.md`, its skill(s) and the references they route to for the same topics. For every point where the two say different things:
- **Listed** in our "Where we differ from Microsoft" table → fine; check the cited Microsoft file and wording are still accurate.
- **Not listed** → finding: an agent loading both will get two answers.
- **Ours restates something Microsoft already covers** (capability, control mechanics, QA checks) → finding: delete ours or reduce it to a pointer.
- **Ours claims something about what the platform can or can't do** → check Microsoft Learn; wrong or unverifiable → finding.

### Pass 4 — Works when used
Use the skill on the scenarios below, as an agent would: write the `.pa.yaml` / `App.Formulas` output it leads you to into `testing/workspace/<skill>/` (git-ignored). Then check the output against the skill's own rules.

If the user has a blank canvas app open in Studio and asks for a live test, also connect with Microsoft's `canvas-apps` tools, push the output, compile it, and ask the user to save in Studio (a clean compile is not a save). Record what did not compile.

**"Compiles clean" is not a pass.** Layout and rendering defects compile. A live test passes only when all of these are done:

1. **Display settings first.** Ask the user to confirm Settings → Display → App layout is Responsive (you cannot set it). With Fixed, the Phone preview only shrinks the Tablet layout.
2. **Every screen** screenshotted in Preview with the Playwright MCP, at Phone and Tablet size, in portrait and landscape.
3. **Every component** screenshotted in the Components tab, at its default inputs.
4. **Every interaction used:** open and close every modal by its X and by the overlay, after scrolling; press every button and download action; show the empty and the filled state of everything that has data.
5. **Blank inputs:** sync, then search the YAML for `: =` with nothing after it. Each hit is blank, not defaulted; fix it or say why blank is safe.
6. **Runaway layouts:** measure content-sized heights again a few seconds later; a height that keeps changing is a circular layout.
7. **Read-only:** watch Studio's title bar. If another editor takes control, settings cannot change; do not take control without asking, and report what stayed unchecked.

Screenshots go in `.playwright-mcp/` (git-ignored); name the files in the report.

| Skill | Scenarios |
|---|---|
| `pp-canvas` | 1. "Set up this app with our standards: app formulas, app settings, splash, home, non-authorized and maintenance screens." 2. "Add a request details screen with a few fields, validation and a Save button that asks for confirmation." 3. "Make the details screen work on a phone." 4. "What is our rule for offline mode?" (there is none — the skill must lead to saying so) |
| `pp-canvas-components` | 1. "Build a reusable status badge component." 2. "Put the library's button and modal on a screen." 3. "Add a new colour for a 'paused' status." 4. "Should this card be a component?" (used once on one screen) |
| `pp-canvas-visuals` | 1. "Add a donut chart of requests by status to a dashboard." 2. "Add a home icon to the header" (run `scripts/fluent_icon.py`). 3. "Show a progress bar for a 3-of-5 step form." 4. "Show a status badge on two screens" (must lead to a component) |
| `pp-canvas-build` | 1. "I just created a blank app; start building it." (must go through *Before you build* with you first) 2. "Add a request list screen whose rows show a status badge component." (must say components can't go in a gallery) 3. "Add a Cancel button to this existing screen." (must sync first and keep the app's names) 4. "Build the whole app from `docs/`." (whole-app steps and the handover) |
| `pp-adopt` | 1. "Adopt this solution" with a small synthetic exported solution (must ask before writing, keep the project's names and palette, list differences and gaps). 2. Then "add a button to this screen" (must follow the project's naming). 3. An app given only as `.msapp` (must ask to unpack). 4. Two naming styles in use (must ask which) |
| `pp-flows` | 1. "Build a flow the app calls that reads a record and returns a value." 2. "Build a Dataverse-triggered flow that sends an email; log its failures." 3. "Process an export job row." 4. "How do we name connection references?" (no standard: must say so) |
| `pp-dataverse` | 1. "Create the error log table." 2. "Create the config table for a project with no maintenance." 3. "Which privileges does every app role need?" 4. "Rename a security role." 5. "How are our tables named?" (no standard: must say so) |
| `pp-design` | Its output is the design handover (and the artifacts, when the session has them), not `.pa.yaml`; write the handover into `testing/workspace/pp-design/`. 1. "Design us an app that does X", no design system named (must ask for one, and must settle layout, security roles and maintenance before drawing anything). 2. "Our look is the app we shipped last year" with its solution export (must ask for the component **library** export as well, and must never choose a state colour itself). 3. "Add an approvals screen to the app that is already live" (must take route 5, match what is there, and not redraw the guidelines pages). 4. "Each row in the list needs a status badge" (must reach the library catalog, and say which elements are default controls and why). 5. "What colour should our primary button be?" (the standards have no answer: it must come from the project's design system) |
| `pp-canvas-components` + `pp-canvas-visuals` (live) | 5. Blind rebuild: from one-line briefs only, build a set of the team's components (charts, KPI tiles, an attachment card, a list, a modal) and one demo screen that uses them all; push, compile, then run every live check above |

---

## The report

Write `testing/results/<skill>-<yyyy-mm-dd>.md`:

```markdown
# <skill> — test <date>

## Verdict
Ready / Ready after fixes / Not ready — one sentence why.

## Findings
| # | Pass | Type | File:line | What is wrong | Why it matters | Exact fix |
|---|---|---|---|---|---|---|

Types: wrong (rule or example incorrect), unclear, inconsistent, clash (unlisted difference with Microsoft),
duplicate (restates Microsoft), unverified (capability claim), gap (needed a rule, none exists), compile (did not compile).

## What worked
Rules that were clear and that the scenarios followed without trouble.
```

Every finding states what is wrong, why it matters and the exact fix. Order findings by impact. Stop after the report and show the user the verdict and the top findings.

---

## Testing a hook

The canvas naming hook (`plugins/pp-standards/hooks/`) has its own test. From the worktree root:

```bash
sh plugins/pp-standards/hooks/tests/run-tests.sh
```

It runs the hook on the good, bad and edit samples in `hooks/tests/`, on every `.pa.yaml` template and every YAML example in the plugin's markdown (no wrong names allowed, except in examples marked "Bad:"), and checks that it stays silent when it cannot run. Add a sample whenever the hook changes.

To watch it in a real session without installing the plugin, start Claude Code in a scratch folder (or a copy of a client project) with the hook passed in as settings, pointing at the worktree:

```bash
claude --settings '{"hooks":{"PostToolUse":[{"matcher":"Write|Edit|MultiEdit","hooks":[{"type":"command","command":"sh \"<worktree>/plugins/pp-standards/hooks/check-control-names.sh\" || exit 0"}]}]}}'
```

Ask it to write a screen `.pa.yaml` with a control named `Button1`: the hook reports the name with the expected pattern and Claude renames it. Then edit an existing screen that has old names: only the names the edit adds are reported.
