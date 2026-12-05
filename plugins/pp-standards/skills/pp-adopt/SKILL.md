---
name: pp-adopt
description: Adopts an existing Power Platform solution's own way of building - reads its canvas apps, cloud flows and Dataverse tables and records the project's naming, design and colour scheme, coding patterns and error handling, so later builds and fixes follow the project. Writes the project's AGENTS.md, docs/project-conventions.md and an insight report for the plugin owner, each only with the developer's agreement. Use when asked to adopt, onboard, take over or learn an existing solution or app, alongside Microsoft's canvas-apps, power-automate and dataverse skills.
---

# Adopt an existing solution

An existing project was built its own way. Before anyone builds or fixes anything in it, learn that way and write it down, so the agent and every developer after you follow the project, not a different style.

- **The project's way wins** inside an adopted project. Our standards (`pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`, `pp-flows`, `pp-dataverse`) only fill what the project has no convention for.
- **You only read and record.** You never change the app, the flows or the tables during adoption, never "fix" the project to our standards, and never edit the plugin.
- **You write nothing without the developer's agreement.** Show what you found first; write each file only when they say yes.
- **Never guess a convention.** When the project uses two styles, or you saw too few examples, say so and ask which one is canonical.
- **An absence is not a convention.** Something left at its default or missing (default action names, no error handling, no theme record) is a gap: our standard fills it for new work. Say so and confirm with the developer; never retrofit existing parts unasked.

## 1. Inputs

| Input | Where | Why |
|---|---|---|
| The solution | Canvas apps: each app's Studio URL, read live with the co-authoring tools (the default). Flows and Dataverse: an exported solution (folder or `.zip`) if the developer has one, otherwise read live from the environment | What was built and how |
| The project's `AGENTS.md`, if any | The project root | Values already decided |
| Our standards | `pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`, `pp-flows`, `pp-dataverse` | What to compare against |

How to read each part, the `.msapp`-only case and the live mode: [references/reading-a-solution.md](references/reading-a-solution.md).

## 2. Process

1. **Inventory.** List what the solution holds: canvas apps (and their layout), cloud flows (and their triggers), tables, choices, security roles, environment variables, connection references. Tell the developer what you will read and anything you can't (see *reading-a-solution.md*).
2. **Extract, per product,** with the checklists. Every item gets its evidence (file and one example) and a confidence: *consistent* (seen in most places), *mixed* (two styles), *thin* (too few examples).
   - Canvas: [references/canvas-checklist.md](references/canvas-checklist.md)
   - Cloud flows: [references/flows-checklist.md](references/flows-checklist.md)
   - Dataverse: [references/dataverse-checklist.md](references/dataverse-checklist.md)
3. **Compare** each convention with our standards: *same*, *differs* (say how), *we have no rule*, or *gap* (the project has no convention here, so our standard applies to new work).
4. **Ask** about every *mixed* or *thin* item: which way is canonical for new work? Record the answer.
5. **Show the summary** to the developer: the project's values, the *Design* rows (which patterns the project uses), the main conventions per product, the differences from our standards, and the open questions you couldn't settle.
6. **Write, with agreement,** the outputs below, one at a time: [references/writing-the-outputs.md](references/writing-the-outputs.md).

## 3. Outputs

| Output | Where | Who it is for |
|---|---|---|
| `AGENTS.md`: *This project*, *Design*, and the precedence line under *Project-specific rules* | Project root (from the template [templates/project-AGENTS.md](../pp-canvas-build/templates/project-AGENTS.md) if there is none) | Every agent working in the project |
| The project's conventions | `docs/project-conventions.md`, from [templates/project-conventions.md](templates/project-conventions.md) | Every agent and developer in the project |
| Insight report | `docs/pp-insights/adopt-<yyyy-mm-dd>.md`, from [templates/adopt-insights.md](templates/adopt-insights.md) | The plugin owner: the developer sends it when they report something |

Your reply: what you read, what you could not read and why, the files written (or not, and why), and the open questions.

## After adoption

Every standards skill reads `docs/project-conventions.md` first when it exists, and follows the project where it differs. For a build or fix in an adopted project, use `pp-canvas-build` as usual; the conventions file is one of its inputs.

If the project changes its own way later (a new naming scheme agreed by the team), run adopt again or edit `docs/project-conventions.md`; never let agents drift between two styles.
