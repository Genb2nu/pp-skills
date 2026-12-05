---
name: pp-test-skill
description: Test one or more of our pp-standards skills in fresh, isolated worktree agents following TESTING.md, optionally live against a canvas app in Studio. Repo tool for maintaining this plugin; not part of the plugin.
argument-hint: <skill|all|canvas> [more skills…] [studio-url]
disable-model-invocation: true
---

# /pp-test-skill

Arguments: `$ARGUMENTS`

Run the tests for the user. Do not hand them manual steps, and do not test anything yourself in this session — the point is a fresh, unbiased context per skill.

## 1. Read the arguments

- **Skills:** each word that names a skill folder in one of the plugin's area folders, `plugins/pp-standards/{canvas,flows,dataverse,phases}/` (e.g. `pp-canvas`).
  - `all` → every skill folder in those area folders.
  - `canvas` → every skill folder in `plugins/pp-standards/canvas/`.
  - A word that is not a skill folder and not a URL → stop and list the available skills.
- **Studio URL:** any argument starting with `http`. Optional. With a URL the test is **live** (Pass 4 also pushes and compiles in that app); without one it is a **desk** test.
- No arguments → list the available skills and the usage line `/pp-test-skill <skill|all|canvas> [studio-url]`, then stop.

Before starting, tell the user in one line what will run: which skills, desk or live, and against which URL.

## 2. Start one agent per skill

For each skill, start an agent with `subagent_type: general-purpose` and `isolation: "worktree"`.

- **Desk tests** of several skills: start all agents in one message so they run in parallel.
- **Live tests** share one app in Studio: run them one at a time, waiting for each agent to finish before starting the next.

Give each agent exactly this prompt and nothing more — no hints about known problems, no conclusions from this session — so the test stays unbiased:

> Test `<skill>` following `TESTING.md` in this repo. Work on a branch named `test-<skill>-<yyyy-mm-dd>` (today's date). When the report is written, commit it on that branch. Reply with the verdict, the top findings (with file:line and exact fix), the report path and the branch name.

For a live test, append:

> Live test: the user has a canvas app open in Studio at <url>. In Pass 4, connect to it with Microsoft's canvas-apps tools, push your output, compile it, and ask the user to save in Studio before you check it with a fresh sync. If the canvas tools are not available to you, say so in the report and do the desk test only.

## 3. Report back

As each agent finishes, give the user:
- the skill, desk or live, and the **verdict**;
- the top findings, ordered by impact (file:line, what is wrong, exact fix);
- the report path and branch.

Do not fix anything. End by asking which findings to fix. Fixes go on that test branch; re-test with `/pp-test-skill` if the change is large; review, then merge to `main`.
