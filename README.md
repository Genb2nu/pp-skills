# pp-skills

Our team's AI playbook for building Power Platform solutions with Claude Code and GitHub Copilot.

It teaches AI coding agents **how our team builds** — naming, error handling, components, ALM — and runs **alongside** Microsoft's [power-platform-skills](https://github.com/microsoft/power-platform-skills), which teach **what the platform can do**.

## Install

```
/plugin install pp-standards --marketplace Genb2nu/pp-skills
```

For local testing: `/plugin marketplace add <path to this repo>` then `/plugin install pp-standards@pp-skills`.

## Use it in a client project

Copy `templates/project/` into the project root:

- `AGENTS.md` — bridge map between Microsoft's plugins and ours. Fill in the project commands.
- `CLAUDE.md` — contains only `@AGENTS.md`.
- `.claude/settings.json` — registers both marketplaces and enables the plugins. Team members are prompted to install them when they trust the folder.

## Plugins

| Plugin | Status | Contents |
|---|---|---|
| `pp-standards` | 0.2.0 | Always on. Canvas: `pp-canvas`, `pp-canvas-components`, `pp-canvas-visuals`. Flows: `pp-flows`. Dataverse: `pp-dataverse` (more products to follow) |
| `pp-build` | 0.2.0 | Build phase: `pp-build-canvas` (canvas app from the design: dependencies, setup, screens, verification, handover). Draft: needs a live test |
| `pp-plan`, `pp-design`, `pp-test` | planned | Phase procedures, created when they have real content |

## Bridge to Microsoft's plugins

| Microsoft plugin | Our skills |
|---|---|
| canvas-apps | `pp-canvas` (core), `pp-canvas-components`, `pp-canvas-visuals` |
| power-automate | `pp-flows` |
| dataverse | `pp-dataverse` |
| (none) | `pp-alm`, `pp-review` (planned) |

How skills are sized and split: [decisions/0004-skill-granularity.md](decisions/0004-skill-granularity.md).

## Roadmap

1. Phase 1: canvas standards (core, components, visuals), project template, pilot, evals.
2. `pp-dataverse`, `pp-alm`. First hook drafted in `pp-standards`: canvas control-name check on `.pa.yaml` (needs a live test in a real project).
3. `pp-review` checklist; CI on the exported solution for rules file hooks can't see (flows, Dataverse).
4. Phase plugins: `pp-plan` (specs verification), `pp-design` (control spec, HLD), `pp-test`; `pp-build` has its canvas draft.
5. Harvested lessons from `snpp-legacy`, Copilot manifests, `stable`/`latest` channels.

Contributing: [CONTRIBUTING.md](CONTRIBUTING.md). Why things are the way they are: [decisions/](decisions/).
