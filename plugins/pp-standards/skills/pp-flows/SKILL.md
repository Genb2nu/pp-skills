---
name: pp-flows
description: Our team standards for Power Automate cloud flows - flow, action, trigger and variable names, the flow frame (Compose - Flow Values, stage scopes, error scopes), reading errors through the extractor child flow, error_message returned to a canvas app, background flows logging to the error log table and terminating, the roles flow contract, and slow work as job rows. Use whenever creating, editing, reviewing or debugging a cloud flow, its actions or response, or a flow a canvas app calls, alongside Microsoft's power-automate skills.
---

# Cloud flow standards (our team)

Microsoft's power-automate skills decide **what is possible and how to build it**: triggers, actions, connections, validation, run diagnosis. This skill decides **how our team builds it**: names, the shape of every flow, what a flow returns to the app, how failures are recorded. Apply both. **If Microsoft's skill and ours disagree, ours wins** — the known differences are listed at the end.

If this skill has no rule for a topic, say that our team has no standard for it yet and follow Microsoft's power-automate skills and Microsoft Learn. Never invent a team rule. The topics with no standard yet are listed under *No standard yet*.

For the app side of a flow call (checking `error_message`, logging, the splash) use `pp-canvas`.

When editing an existing flow, keep its existing names and patterns unless asked to change them; apply these standards to everything you add. If the project has `docs/project-conventions.md` (an adopted project), read it first: where it differs from this skill, the project's way wins, also for what you add; this skill fills only what it doesn't cover.

## Standing rules

1. **Every failure is recorded once** in the app's error log table `{{APP}}_Errors`: by the app for a flow it calls, by the flow itself when nobody waits on it.
2. **A flow the app calls returns its failure, it does not throw it.** The app always gets an answer with an `error_message`.
3. **Every flow has the same frame**, and reads its errors through one extractor child flow.
4. **Slow work is a job, not a wait.** A flow the app waits on does fast work; long-running work is a job row that a flow processes.
5. **The app's contract is fixed.** Input and output names and types a canvas app reads are never changed by one side alone.

## Must-follow rules

### Naming — [references/naming.md](references/naming.md)
- Flows `{{ORG}}_{{APP}}_<Area>_<Name>`: Area is the table or feature, `<Thing>Jobs` for job-processing flows, `Scheduled` for Recurrence flows. Shared helpers `{{ORG}}_Util_<Name>`. PascalCase after the codes.
- Actions `<Original action name> - <What it does>` (`Get a row - Request`, `Compose - Flow Values`); triggers `<Original trigger name> - <Event>`.
- Variables `v` + PascalCase subject (`vErrorMessages`, `vCount`); no `var`, `str`, `arr` prefixes.

### Frame and errors — [references/error-handling.md](references/error-handling.md)
- **MUST** Every flow: `Initialize variable - …` (one per data output too) (`vErrorMessages`, an array, in a flow nobody waits on; `vErrorMessage`, text, in a flow the app calls), `Compose - Flow Values` (trigger inputs and constants), then stage scopes `Scope - Get Information` → … → `Scope - Do Action`.
- **MUST** Each stage scope has `Scope - Error - <Stage>`, run after Failed or TimedOut, which calls `{{ORG}}_Util_ExtractErrorInformation` with `@string(result('Scope_-_<Stage>'))` and keeps its `errorinformation`; if that call fails, it appends (or, in a flow the app calls, sets) the scope's result unparsed.
- **MUST** The extractor is required: never parse errors inline. Missing in the environment: say so and ask; build it from its reference — [references/extractor-flow.md](references/extractor-flow.md).
- **MUST** A flow the app calls (Power Apps trigger): `Compose - Placeholder` joins the paths; `Respond to a Power App or flow` runs after every error scope (any status) and the placeholder and returns `error_message` (blank, or the extractor's `errorinformation`); the run succeeds; the flow writes **no** log row (the app logs it).
- **MUST** A flow nobody waits on (Dataverse or Recurrence trigger): `Compose - Flow ID` first; on errors, a job flow sets its job row to Failed, then one `{{APP}}_Errors` row per entry (Source Type = the `Cloud Flow` option value, Location = `Compose - Flow ID`), then `Terminate - Failed`.

### Calls from a canvas app — [references/canvas-contract.md](references/canvas-contract.md)
- **MUST** Every flow a canvas app calls returns an `error_message` text output on every path.
- The roles flow `{{ORG}}_Util_GetSecurityRolesforUser` keeps the contract the splash relies on: the user's `systemuserid` in (text); `error_message` and `user_roles` (JSON text) out.
- Dates arrive from the app as text in the `fxAppDefaults.DateFormat.FlowFormat` format (`yyyy-mm-dd`), never as a locale-formatted date.

### Slow work — [references/jobs.md](references/jobs.md)
- Long-running work is a job row the app writes and a `<Thing>Jobs` flow processes; the app does not wait on it. The job flow marks its row In Progress, Completed or Failed.
- Say in your reply that the job table's columns, its status values and the processing flow's trigger are assumptions to confirm (*No standard yet*).

## When you are… read…

| When you are… | Read |
|---|---|
| Naming a flow, an action, a trigger or a variable | [references/naming.md](references/naming.md) |
| Building any flow; adding a stage; handling a failure; writing the log row | [references/error-handling.md](references/error-handling.md) |
| Calling the extractor with extra fields, or building it in a new environment | [references/extractor-flow.md](references/extractor-flow.md) and [templates/Util_ExtractErrorInformation.definition.json](templates/Util_ExtractErrorInformation.definition.json) |
| Building a flow a canvas app calls, or the roles flow | [references/canvas-contract.md](references/canvas-contract.md) |
| Moving long-running work out of the app | [references/jobs.md](references/jobs.md) |

## No standard yet

Our team has not decided these. Say so, follow Microsoft's power-automate skills and Microsoft Learn, and flag the choice you made in your reply:
- Connection references: names, owners, and how a flow's connections are set up in a solution.
- The job table: columns, status values, the trigger that starts the processing flow, retries, and what "slow" means in seconds.
- Concurrency, pagination and retry policies.

## Where we differ from Microsoft's power-automate skill

| Microsoft's power-automate skill says | Our rule |
|---|---|
| A flow a canvas app calls uses a Power Apps trigger and a `Response` action of `kind: "PowerApp"`; the example returns `statusCode: 200` with a body of the caller's choosing (`skills/build-flow/SKILL.md` 7c) | We build that way, and the body always carries `error_message`. Failures are answered with the extractor's error information, not left as a failed run (`references/error-handling.md`) |
| A child flow uses a manual trigger (`kind: "Button"`, `skills/build-flow/SKILL.md` 7c) | The extractor child flow keeps its Power Apps (V2) trigger, which works with `Run a Child Flow` (found in our builds; Microsoft Learn *Create child flows* now says a child flow must use *Manually trigger a flow*, while the 2019 release notes also listed the Power Apps trigger). If a new environment rejects it, use a manual trigger with the same two text inputs and say so (`references/extractor-flow.md`) |

No other difference has been verified yet. Microsoft's connection rules (`Embedded` source, never `Invoker`, in `skills/build-flow/SKILL.md` and `references/connection-patterns.md`) apply unchanged.
