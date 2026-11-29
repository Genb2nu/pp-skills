---
name: pp-flows
description: Our team standards for Power Automate cloud flows - flow names, error handling (error_message returned to the app, failures logged to the error log table), the contract between a canvas app and the flows it calls (roles flow), and slow work as job rows. Use whenever creating, editing, reviewing or debugging a cloud flow, a flow's actions or response, or a flow a canvas app calls, alongside Microsoft's power-automate skills.
---

# Cloud flow standards (our team)

Microsoft's power-automate skills decide **what is possible and how to build it**: triggers, actions, connections, validation, run diagnosis. This skill decides **how our team builds it**: names, what a flow returns to the app, how failures are recorded. Apply both. **If Microsoft's skill and ours disagree, ours wins** — the known differences are listed at the end.

If this skill has no rule for a topic, say that our team has no standard for it yet and follow Microsoft's power-automate skills and Microsoft Learn. Never invent a team rule. The topics with no standard yet are listed under *No standard yet*.

For the app side of a flow call (checking `error_message`, logging, the splash) use `pp-canvas`.

When editing an existing flow, keep its existing names and patterns unless asked to change them; apply these standards to everything you add.

## Standing rules

1. **Every failure is recorded** in the app's error log table `{{APP}}_Errors`, by every flow, whether or not an app is waiting for the answer.
2. **A flow the app calls returns its failure, it does not throw it.** The app always gets an answer with an `error_message`.
3. **Slow work is a job, not a wait.** A flow the app waits on does fast work; long-running work is a job row that a flow processes.
4. **The app's contract is fixed.** Input and output names and types a canvas app reads are never changed by one side alone.

## Must-follow rules

### Naming — [references/naming.md](references/naming.md)
- Flow names start with `{{ORG}}_`, then a category, then a PascalCase name: `{{ORG}}_<Category>_<Name>`. Helpers any app can use are `Util`.

### Calls from a canvas app — [references/canvas-contract.md](references/canvas-contract.md)
- **MUST** Every flow a canvas app calls returns an `error_message` text output on every path: blank on success, a readable message on failure.
- The roles flow `{{ORG}}_Util_GetSecurityRolesforUser` keeps the contract the splash relies on: input `systemuserid`; outputs `error_message` and `user_roles` (JSON text).
- Dates arrive from the app as text in the `fxAppDefaults.DateFormat.FlowFormat` format (`yyyy-mm-dd`), never as a locale-formatted date.
- A flow the app waits on does not do slow work (below).

### Error handling — [references/error-handling.md](references/error-handling.md)
- **MUST** A flow the app calls catches its own failures and answers with `error_message` set; the run does not fail.
- **MUST** A failed flow writes a row to `{{APP}}_Errors` with Source Type `Cloud Flow` and Location = the flow's name.
- **MUST** A flow with no caller (scheduled, job-processing) logs its failures the same way; it has no response to carry them.
- `error_message` is readable text for the user and the log; the full error detail goes to the log row's Error Trace.

### Slow work — [references/jobs.md](references/jobs.md)
- Long-running work is a job row the app writes and a separate flow processes; the app does not wait on it.
- Say in your reply that the job table's columns, its statuses and the processing flow's trigger are assumptions to confirm (*No standard yet*).

## When you are… read…

| When you are… | Read |
|---|---|
| Naming a flow | [references/naming.md](references/naming.md) |
| Building a flow a canvas app calls, or the roles flow | [references/canvas-contract.md](references/canvas-contract.md) |
| Handling a failure, writing the catch, logging | [references/error-handling.md](references/error-handling.md) |
| Moving long-running work out of the app | [references/jobs.md](references/jobs.md) |

## No standard yet

Our team has not decided these. Say so, follow Microsoft's power-automate skills and Microsoft Learn, and flag the choice you made in your reply:
- Names of actions, variables and scopes.
- How the catch is structured (scope layout, which run states trigger it, how the failed action's message is read).
- Connection references: names, owners, and how a flow's connections are set up in a solution.
- The job table: columns, statuses, the trigger that starts the processing flow, retries, and what "slow" means in seconds.
- Flow categories other than `Util`.
- How a flow gets the user for the log row, and the log row's Timestamp and Additional Details values.
- Child flows, concurrency and run-after patterns beyond the above.

## Where we differ from Microsoft's power-automate skill

| Microsoft's power-automate skill says | Our rule |
|---|---|
| A flow a canvas app calls uses a Power Apps trigger and a `Response` action of `kind: "PowerApp"`; the example returns `statusCode: 200` with a body of the caller's choosing (`skills/build-flow/SKILL.md` 7c) | We build that way, and the body always carries `error_message`. Failures are answered with a message, not left as a failed run (`references/error-handling.md`) |

No other difference has been verified yet. Microsoft's connection rules (`Embedded` source, never `Invoker`, in `skills/build-flow/SKILL.md` and `references/connection-patterns.md`) apply unchanged.
