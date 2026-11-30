# 0008 — Flow standards: what is a rule and what is still open

**Status:** agreed. Scope agreed 29 Nov 2026; the open items on names, the catch structure and logging were settled with the team on 30 Nov 2026, following a shipped solution's flows.

**Decision:** `pp-flows` holds:
- **Names:**
  - flows `{{ORG}}_{{APP}}_<Area>_<Name>`, with `<Thing>Jobs` and `Scheduled` areas;
  - shared helpers `{{ORG}}_Util_<Name>`;
  - actions `<Original action name> - <What it does>`, triggers `<Original trigger name> - <Event>`;
  - variables `v` + subject.

  The action, trigger and variable patterns follow Matthew Devaney's Power Automate naming conventions, with a dash as the separator.
- **The frame of every flow:**
  - `Initialize variable`s;
  - `Compose - Flow Values` for trigger inputs and constants;
  - stage scopes (`Scope - Get Information` … `Scope - Do Action`), each with a `Scope - Error - <Stage>` run after Failed or TimedOut.
- **One extractor child flow, `{{ORG}}_Util_ExtractErrorInformation`,** required in every flow. Its contract:
  - input: Error Scopes JSON, plus optional placeholder keys;
  - output: `errorinformation`, a JSON array of `ErrorCode`, `ErrorMessage`, `Source`, `result`.
- **Split by caller:**
  - a flow a canvas app calls returns `error_message` (blank, or the extractor's output), the run succeeds, and the app logs the failure;
  - a flow nobody waits on writes one `{{APP}}_Errors` row per failure, sets its job row to Failed, and terminates as failed. Its Location is `<flow display name>_<UTC time>`, from `Compose - Flow ID`.
- **Unchanged:** the roles flow contract, dates as text, and slow work as a job row.

Microsoft's `power-automate` plugin covers the rest (triggers, actions, connections, validation, diagnosis), and we do not restate it.

**Why:**
- One shape for every flow makes the run history and the log readable across apps.
- One extractor gives every log row the same fields.
- Logging an app-called failure only in the app gives one row per failure, with the screen and the user that only the app knows.
- A background flow has no one to answer, so it must record its own failure and fail its run.

**Superseded:**
- "Every flow logs its failure, and the app logs it too" (double logging) is replaced by the split by caller.
- "`error_message` is one readable sentence" is replaced by the extractor's output: the app shows its own message and logs `error_message` whole.

**Open** (each becomes a rule, with an eval, once confirmed):
- Connection references in solutions: names, owner, and whether flows always use them.
- The job table: columns, status values, trigger, retries, what counts as slow.
- How the extractor flow is built inside (only its contract is the standard).
- Concurrency, pagination and retry policies.
